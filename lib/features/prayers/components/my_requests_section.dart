import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../models/prayer_request.dart';
import '../stores/prayer_store.dart';
import 'prayer_voice_row.dart';

/// The voices of [request] to play: only the new ones, or all that are loaded.
List<PlaybackItem> myPrayerQueue(MyRequest request, {required bool onlyNew}) {
  return [
    for (final indexedVoice in request.voices.asMap().entries)
      if (!onlyNew || services.prayers.isNewVoice(request.id, indexedVoice.key))
        prayerPlayback(
          indexedVoice.value,
          key: 'mine-${request.id}-${indexedVoice.key}',
          requestTitle: request.title,
          onStarted: () =>
              services.prayers.heardPrayer(request.id, indexedVoice.key),
        ),
  ];
}

/// For me: your open requests (up to three), new prayers first, each with a play button.
class MyRequestsSection extends StatelessWidget {
  const MyRequestsSection({super.key});

  @override
  Widget build(BuildContext context) =>
      Watch([services.prayers, services.player], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final mine = prayers.myRequests;
    final newCount = prayers.newPrayerCount;
    final atLimit = mine.length >= PrayerStore.maxOpenRequests;

    void playNew() {
      final queue = [for (final m in mine) ...myPrayerQueue(m, onlyNew: true)];
      services.player.playQueue(queue);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        if (newCount > 0)
          ActionCard(
            kicker: l10n.myRequestsAcrossKicker,
            title: l10n.myRequestsPlayNewTitle(newCount),
            icon: Icons.play_arrow_rounded,
            onTap: playNew,
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (final m in mine) _MyRequestCard(request: m),
          ], 10),
        ),
        KeepNote(
          '${l10n.myRequestsLimitNote(PrayerStore.maxOpenRequests)}'
          '${atLimit ? l10n.myRequestsAtLimitSuffix : ''}. '
          '${prayers.supportsHistoryActions ? l10n.myRequestsHistoryDeletedNote : l10n.myRequestsHistoryRetainedNote}',
        ),
      ], 24),
    );
  }
}

class _MyRequestCard extends StatelessWidget {
  const _MyRequestCard({required this.request});

  static const shownVoices = 3;

  final MyRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final hasNew = request.newCount > 0;
    final shown = request.voices.take(shownVoices).toList();
    void open() {
      prayers.openMyRequest(request.id);
      context.push('/prayers/request/${request.id}');
    }
    void play() {
      final queue = myPrayerQueue(request, onlyNew: hasNew);
      services.player.playQueue(queue);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: l10n.myRequestOpenSemantics(request.title),
            child: InkWell(
              onTap: open,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(request.title, style: AppText.h3),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  request.kind == RequestKind.text
                                      ? LucideIcons.pencil
                                      : LucideIcons.mic,
                                  size: 11,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '${request.kind == RequestKind.text ? l10n.requestKindText : l10n.requestKindVoice} · '
                                    '${request.anonymous ? l10n.requestAnonymousLabel : l10n.requestYourNameLabel}',
                                    style: AppText.small,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      CountdownRing(
                        hoursLeft: request.hoursLeft,
                        totalHours: PrayerRequest.openHours,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l10n.requestWhoPrayedToday, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      CapChip(
                        l10n.myRequestsPrayedCountChip(request.prayedCount, PrayerRequest.maxPrayers),
                        full: request.isFull,
                      ),
                      if (hasNew) ...[
                        const SizedBox(width: 8),
                        CountBadge(l10n.myRequestsNewBadge(request.newCount)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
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
                      playKey: 'mine-${request.id}-$k',
                      requestTitle: request.title,
                      waveSeed: k + request.title.length,
                      bars: 12,
                      textWidth: 104,
                      compact: true,
                      responseTint: true,
                      onStarted: () => services.prayers.heardPrayer(request.id, k),
                    ),
                ], 6),
              ),
            ),
          if (request.voices.length > shown.length)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: open,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: LinkLabel(l10n.morePrayersLinkLabel(request.voices.length - shown.length), chevron: true),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              AppButton(
                label: hasNew ? l10n.myRequestsPlayNew : l10n.myRequestsPlayAll,
                icon: Icons.play_arrow_rounded,
                small: true,
                onPressed: request.prayedCount > 0 && request.voices.isNotEmpty
                    ? play
                    : null,
              ),
              const Spacer(),
              InkWell(
                onTap: open,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: LinkLabel(l10n.genericOpen, chevron: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
