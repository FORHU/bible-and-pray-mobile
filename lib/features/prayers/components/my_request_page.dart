import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../models/prayer_request.dart';
import '../sheets/cancel_request_sheet.dart';
import '../sheets/love_gift_sheet.dart';
import 'my_requests_section.dart';
import '../views/my_request_view.dart';
import 'prayer_voice_row.dart';
import 'request_body.dart';

/// One of your requests on its own page: everyone who prayed, Play all, and God answered (then a
/// love gift).
class MyRequestPage extends StatefulWidget {
  const MyRequestPage({super.key, required this.request});

  final MyRequest request;

  @override
  State<MyRequestPage> createState() => _MyRequestPageState();
}

class _MyRequestPageState extends State<MyRequestPage> {
  bool _answering = false;

  Future<void> _markAnswered(BuildContext context, String requestId) async {
    if (_answering) return;
    setState(() => _answering = true);
    final l10n = AppLocalizations.of(context);
    try {
      await services.prayers.markAnswered(requestId);
      services.toasts.show(l10n.myRequestMarkedAnsweredToast);
    } catch (_) {
      services.toasts.show(l10n.requestUpdateFailedToast);
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final m = widget.request;
    final voices = m.voices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        Row(
          children: [
            CircleIconButton(
              icon: LucideIcons.chevronLeft,
              iconSize: 20,
              semanticLabel: l10n.myRequestBackSemantics,
              onPressed: () => MyRequestView.close(context),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.yourRequestLabel,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            CapChip(l10n.hoursLeftChip(m.hoursLeft)),
          ],
        ),
        PhotoCard(
          scene: m.artwork,
          seed: 11,
          height: 190,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PillRow(
                left: Pill(
                  m.anonymous ? l10n.postedAnonymously : l10n.postedWithName,
                ),
                right: Pill(
                  m.answered
                      ? l10n.godAnsweredLabel
                      : l10n.prayersCountChip(m.prayedCount, PrayerRequest.maxPrayers),
                  light: true,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    m.title,
                    style: AppText.h2.copyWith(color: AppColors.card),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${m.prayedCount}',
                        style: AppText.bigNumber.copyWith(
                          color: AppColors.card,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.peoplePrayedForYou,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.card.withValues(alpha: .85),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        if (m.kind == RequestKind.voice && m.originalRequest != null)
          RequestBody(request: m.originalRequest!, big: true, textLabel: l10n.yourWrittenRequestLabel)
        else if (m.text != null)
          WrittenRequest(
            text: m.text!,
            big: true,
            label: l10n.yourWrittenRequestLabel,
          ),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.myRequestsPlayAll,
                icon: Icons.play_arrow_rounded,
                expand: true,
                onPressed: voices.isEmpty
                    ? null
                    : () {
                        final queue = myPrayerQueue(m, onlyNew: false);
                        services.player.playQueue(queue);
                      },
              ),
            ),
            if (prayers.supportsHistoryActions) ...[
              const SizedBox(width: 10),
              Expanded(
                child: m.answered
                    ? AppButton(
                        label: m.gifted ? l10n.giftSentLabel : l10n.loveGiftLabel,
                        icon: LucideIcons.gift,
                        variant: AppButtonVariant.white,
                        expand: true,
                        onPressed: m.gifted
                            ? null
                            : () => showLoveGiftSheet(context, m.id),
                      )
                    : AppButton(
                        key: Key('mark-answered-mine-${m.id}'),
                        label: _answering ? l10n.markingLabel : l10n.godAnsweredLabel,
                        variant: AppButtonVariant.white,
                        expand: true,
                        trailing: _answering
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : null,
                        onPressed: _answering
                            ? null
                            : () => _markAnswered(context, m.id),
                      ),
              ),
            ],
          ],
        ),
        if (prayers.supportsHistoryActions && !m.answered)
          AppButton(
            key: Key('cancel-request-${m.id}'),
            label: l10n.myRequestCancelButton,
            variant: AppButtonVariant.plain,
            expand: true,
            onPressed: () => showCancelRequestSheet(context, m.id),
          ),
        KeepNote(
          prayers.supportsHistoryActions
              ? l10n.historyDeletedKeepNote(m.hoursLeft)
              : l10n.historyRetainedKeepNote(m.hoursLeft),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            if (voices.isEmpty)
              FinePrint(l10n.noPrayersYetFinePrint),
            for (var i = 0; i < voices.length; i++)
              PrayerVoiceRow(
                voice: voices[i],
                playKey: 'mine-${m.id}-$i',
                requestTitle: m.title,
                waveSeed: i + 3,
                bars: 18,
                textWidth: 116,
                trailing: [
                  if (prayers.isNewVoice(m.id, i)) CountBadge(l10n.voiceNewBadge),
                ],
                onStarted: () => prayers.heardPrayer(m.id, i),
              ),
            if (m.prayedCount > voices.length)
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  onTap: () => showAllPrayerVoicesSheet(
                    context,
                    title: m.title,
                    requestId: m.id,
                    roundId: m.roundId ?? m.originalRequest?.roundId ?? '',
                    voices: voices,
                    total: m.prayedCount,
                    keyPrefix: 'mine-${m.id}-all',
                  ),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: LinkLabel(
                      l10n.morePrayersLinkLabel(m.prayedCount - voices.length),
                      chevron: true,
                    ),
                  ),
                ),
              ),
          ], 8),
        ),
      ], 24),
    );
  }
}
