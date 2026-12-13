import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../models/prayer_request.dart';
import '../sheets/request_sheet.dart';
import 'prayer_voice_row.dart';
import 'request_body.dart';

/// Maps a prayer category to its localized display label. Categories are stored and submitted to
/// the API in English (see [kPrayerCategories]); only the on-screen label is translated. A
/// category the backend returned outside that fixed list is shown unchanged, since its meaning
/// is not known.
String prayerCategoryLabel(AppLocalizations l10n, String category) => switch (category) {
  'Health' => l10n.prayerCategoryHealth,
  'Family' => l10n.prayerCategoryFamily,
  'Work' => l10n.prayerCategoryWork,
  'Exams' => l10n.prayerCategoryExams,
  'Faith' => l10n.prayerCategoryFaith,
  'Other' => l10n.prayerCategoryOther,
  _ => category,
};

/// A request on the wall: what they asked, the hours left, who prayed (out of 100, the first few
/// playable right here), and Pray.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request});

  static const shownVoices = 3;

  final PrayerRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final prayed = prayers.hasPrayed(request.id);
    final full = request.isFull;
    final n = prayers.prayedCount(request);
    final shown = request.voices.take(shownVoices).toList();
    // The same rule request_body.dart's voice row uses: a named requester reads "X's prayer"
    // everywhere, not "Your request" here and a name a few lines above on the same card.
    final ownerLabel = requesterLabelFor(l10n, services.locale.language.code, request);
    void open() => showRequestSheet(context, request.id);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InkWell(
                  onTap: open,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.title, style: AppText.h3.copyWith(fontSize: 17)),
                      const SizedBox(height: 6),
                      // Wrap, not Row: a long category label pushes the day pill to its own line
                      // instead of overflowing, with neither ever clipped or shrunk.
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            (request.category != null ? prayerCategoryLabel(l10n, request.category!) : l10n.prayerCategoryDefault).toUpperCase(),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: .5, color: AppColors.warmText),
                          ),
                          _DayPill(l10n, request.round),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text('${request.author} · ${request.place}', style: AppText.small),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: request.saved ? l10n.requestRemoveFromSaved : l10n.requestSaveRequest,
                onPressed: () async {
                  try {
                    await prayers.setSaved(request.id, !request.saved);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.requestSavedUpdateFailed)));
                    }
                  }
                },
                icon: Icon(request.saved ? LucideIcons.star : LucideIcons.star, color: request.saved ? AppColors.star : AppColors.muted, size: 20),
              ),
              const SizedBox(width: 4),
              CountdownRing(hoursLeft: request.hoursLeft, totalHours: PrayerRequest.openHours),
            ],
          ),
          RequestBody(request: request, big: true),
          Row(
            children: [
              Expanded(
                child: Text(l10n.requestWhoPrayedToday, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              CapChip('$n / ${PrayerRequest.maxPrayers}', full: full),
            ],
          ),
          if (shown.isEmpty)
            Text(l10n.requestNoOnePrayedYet, style: AppText.small)
          else
            Container(
              margin: const EdgeInsets.only(left: 16),
              padding: const EdgeInsets.only(left: 12),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.line, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  for (var k = 0; k < shown.length; k++)
                    PrayerVoiceRow(
                      voice: shown[k],
                      playKey: 'rp-${request.id}-$k',
                      requestTitle: request.title,
                      waveSeed: k + request.title.length,
                      bars: 12,
                      textWidth: 104,
                      compact: true,
                      responseTint: true,
                    ),
                ], 6),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: n > shown.length
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: open,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: LinkLabel(l10n.morePrayersLinkLabel(n - shown.length), chevron: true),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Flexible(
                child: request.isMine
                    ? Align(alignment: Alignment.bottomRight, child: StatusTag(ownerLabel))
                    : prayed
                    ? StatusTag(l10n.requestYouPrayedTag, positive: true)
                    : full
                    ? AppButton(label: l10n.requestFullListen, variant: AppButtonVariant.white, small: true, onPressed: open)
                    : Align(
                        alignment: Alignment.bottomRight,
                        child: AppButton(label: l10n.requestPrayButton, icon: LucideIcons.mic, small: true, onPressed: open),
                      ),
              ),
            ],
          ),
        ], 12),
      ),
    );
  }
}

/// "Day N": a solid espresso pill beside the category label.
class _DayPill extends StatelessWidget {
  const _DayPill(this.l10n, this.day);

  final AppLocalizations l10n;
  final int day;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColors.espresso, borderRadius: BorderRadius.circular(999)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          l10n.requestDayPill(day),
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.card),
        ),
      ),
    );
  }
}
