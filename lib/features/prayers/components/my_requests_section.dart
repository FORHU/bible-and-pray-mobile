import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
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
            kicker: 'Across your requests',
            title: 'Play $newCount new ${newCount == 1 ? 'prayer' : 'prayers'}',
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
          'You can have up to ${PrayerStore.maxOpenRequests} requests open at once'
          '${atLimit ? '. You are at the limit, so a new request can be posted when one ends' : ''}. '
          '${prayers.supportsHistoryActions ? 'When a request’s 24 hours end, its voices are deleted and it moves to History with the names of everyone who prayed.' : 'When a request’s 24 hours end, its recordings are deleted and its status and prayer names are retained.'}',
        ),
      ], 24),
    );
  }
}

class _MyRequestCard extends StatelessWidget {
  const _MyRequestCard({required this.request});

  final MyRequest request;

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    final hasNew = request.newCount > 0;
    void open() => prayers.openMyRequest(request.id);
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
            label: 'Open ${request.title}',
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
                                    '${request.kind == RequestKind.text ? 'Text' : 'Voice'} · '
                                    '${request.anonymous ? 'Anonymous' : 'Your name'}',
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
                      FaceStack(
                        people: [
                          for (final v in request.voices.take(4)) _personFor(v),
                        ],
                      ),
                      if (request.voices.isNotEmpty) const SizedBox(width: 10),
                      CapChip(
                        '${request.prayedCount} / ${PrayerRequest.maxPrayers} prayed',
                        full: request.isFull,
                      ),
                      if (hasNew) ...[
                        const SizedBox(width: 8),
                        CountBadge('${request.newCount} new'),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              AppButton(
                label: hasNew ? 'Play new' : 'Play all',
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
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: LinkLabel('Open', chevron: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Person _personFor(VoicePrayer voice) {
  final displayName = voice.displayName;
  if (displayName != null) {
    return Person(
      id: voice.personId,
      name: displayName,
      city: voice.city ?? '',
      church: '',
      color: AppColors.warm,
    );
  }
  if (voice.isExamplePerson) {
    for (final person in mockPeople) {
      if (person.id == voice.personId) return person;
    }
  }
  return Person(
    id: voice.personId,
    name: 'Prayer partner',
    city: voice.city ?? '',
    church: '',
    color: AppColors.warm,
  );
}
