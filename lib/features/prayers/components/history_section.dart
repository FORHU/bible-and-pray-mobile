import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import '../sheets/love_gift_sheet.dart';
import '../sheets/pray_again_sheet.dart';
import 'prayer_voice_row.dart';

/// Your past requests: the text, God answered or still praying, and everyone who prayed.
class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) =>
      Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    if (!services.prayers.supportsHistory) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeepNote(
            'The Prayer API currently provides active requests only. '
            'Previous requests and expired rounds are not available here yet.',
          ),
          SizedBox(height: 24),
          _HistoryUnavailable(),
        ],
      );
    }

    final prayers = services.prayers;
    final entries = prayers.history;
    final history = [
      ...entries.where((entry) => entry.id == prayers.answeredRequestId),
      ...entries.where((entry) => entry.id != prayers.answeredRequestId),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        const KeepNote(
          'Voice prayers are deleted after 24 hours. What stays here is the text, its status, and the names of '
          'everyone who prayed, across every round.',
        ),
        if (prayers.historyLoading && history.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
          )
        else if (prayers.historyError != null && history.isEmpty)
          _HistoryLoadError(
            message: prayers.historyError!,
            onRetry: prayers.refreshHistory,
          )
        else if (history.isEmpty)
          const _HistoryEmpty()
        else ...[
          if (prayers.historyLoading)
            const LinearProgressIndicator(minHeight: 2),
          if (prayers.historyError != null)
            _HistoryLoadError(
              message: prayers.historyError!,
              onRetry: prayers.historyErrorIsMore
                  ? prayers.loadMoreHistory
                  : prayers.refreshHistory,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              for (final h in history)
                _HistoryCard(key: ValueKey(h.id), entry: h),
            ], 10),
          ),
          if (prayers.hasMoreHistory || prayers.loadingMoreHistory)
            AppButton(
              label: prayers.loadingMoreHistory
                  ? 'Loading…'
                  : 'Load more history',
              variant: AppButtonVariant.white,
              expand: true,
              onPressed: prayers.loadingMoreHistory
                  ? null
                  : prayers.loadMoreHistory,
            ),
        ],
      ], 24),
    );
  }
}

class _HistoryUnavailable extends StatelessWidget {
  const _HistoryUnavailable();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('History is not available yet', style: AppText.h3),
        SizedBox(height: 6),
        Text(
          'Your previous requests and their prayer rounds will appear here when the API supports History.',
          style: AppText.muted,
        ),
      ],
    ),
  );
}

class _HistoryEmpty extends StatelessWidget {
  const _HistoryEmpty();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
    ),
    child: const Column(
      children: [
        Icon(LucideIcons.heart, size: 26, color: AppColors.warm),
        SizedBox(height: 8),
        Text('No past requests yet', style: AppText.h3),
        SizedBox(height: 4),
        Text(
          'Requests you create will appear here after their first round ends.',
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
      ],
    ),
  );
}

class _HistoryLoadError extends StatelessWidget {
  const _HistoryLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warmSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: AppColors.noteText, fontSize: 13),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class _HistoryCard extends StatefulWidget {
  const _HistoryCard({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  bool _answering = false;

  Future<void> _markAnswered() async {
    if (_answering) return;
    setState(() => _answering = true);
    try {
      await services.prayers.markAnswered(widget.entry.id);
      services.toasts.show('Praise God! You can now send a love gift.');
    } catch (_) {
      services.toasts.show('Could not update this request. Try again.');
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.entry;
    final latest = h.latestRound;
    final status = h.answered
        ? 'God answered'
        : latest?.status == PrayerRoundStatus.expired
        ? 'Round ended'
        : 'Still praying';
    final people = [
      for (final id in h.prayerIds.take(4)) _historyPerson(id, h),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(h.title, style: AppText.h3)),
              const SizedBox(width: 12),
              StatusPill(status, positive: h.answered),
            ],
          ),
          if (h.category != null || h.kind == RequestKind.text)
            Text(
              [
                if (h.category != null) h.category!,
                h.kind == RequestKind.text
                    ? 'Written request'
                    : 'Voice request',
              ].join(' · '),
              style: AppText.small,
            ),
          if (h.kind == RequestKind.text && h.text != null)
            Text(
              h.text!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppText.muted,
            ),
          Row(
            children: [
              if (people.isNotEmpty) ...[
                FaceStack(people: people),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatCount(h.people),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const TextSpan(text: ' people prayed'),
                    ],
                  ),
                  style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text('Round ${h.round}', style: AppText.small),
              Text('Since ${h.since}', style: AppText.small),
              Text(
                h.postedToday
                    ? 'On the wall now'
                    : 'Last posted ${h.lastPosted}',
                style: AppText.small,
              ),
            ],
          ),
          if (h.rounds.isNotEmpty)
            Column(
              children: [
                for (final round in h.rounds)
                  _HistoryRoundTile(request: h, round: round),
              ],
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (h.answered)
                AppButton(
                  label: h.gifted ? 'Gift sent' : 'Love gift',
                  icon: LucideIcons.gift,
                  small: true,
                  variant: h.gifted
                      ? AppButtonVariant.white
                      : AppButtonVariant.dark,
                  onPressed: h.gifted
                      ? null
                      : () => showLoveGiftSheet(context, h.id),
                ),
              if (h.canPrayAgain)
                AppButton(
                  key: Key('pray-again-${h.id}'),
                  label: 'Pray again',
                  icon: LucideIcons.refreshCw,
                  small: true,
                  onPressed: () => showPrayAgainSheet(context, h.id),
                )
              else if (h.postedToday)
                const AppButton(
                  label: 'Posted today',
                  icon: LucideIcons.refreshCw,
                  small: true,
                  onPressed: null,
                ),
              if (!h.answered)
                AppButton(
                  key: Key('mark-answered-history-${h.id}'),
                  label: _answering ? 'Marking' : 'God answered',
                  small: true,
                  variant: AppButtonVariant.white,
                  trailing: _answering
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onPressed: _answering ? null : _markAnswered,
                ),
            ],
          ),
        ], 10),
      ),
    );
  }
}

class _HistoryRoundTile extends StatelessWidget {
  const _HistoryRoundTile({required this.request, required this.round});

  final HistoryEntry request;
  final HistoryRound round;

  @override
  Widget build(BuildContext context) {
    final status = switch (round.status) {
      PrayerRoundStatus.active => 'Open',
      PrayerRoundStatus.answered => 'God answered',
      PrayerRoundStatus.expired => 'Expired',
    };
    final prayers = round.prayers;
    return Material(
      color: AppColors.card,
      child: ExpansionTile(
        key: Key('history-round-${request.id}-${round.roundNumber}'),
        initiallyExpanded:
            request.id == services.prayers.answeredRequestId &&
            round.roundNumber == request.round,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        title: Text(
          'Round ${round.roundNumber}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('$status · ${formatCount(round.prayerCount)} prayers'),
        children: [
          for (var i = 0; i < prayers.length; i++)
            if ((prayers[i].audioExpiresAt?.isAfter(DateTime.now()) ??
                    round.canPlayAudio) &&
                prayers[i].audioUrl != null)
              PrayerVoiceRow(
                voice: prayers[i],
                playKey: 'history-${request.id}-${round.id}-$i',
                requestTitle: request.title,
                waveSeed: round.roundNumber * 11 + i,
                bars: 16,
                textWidth: 122,
              )
            else
              _HistoryPrayerName(
                voice: prayers[i],
                expired: !round.canPlayAudio,
              ),
          if (round.prayerCount > prayers.length)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '+ ${formatCount(round.prayerCount - prayers.length)} more prayers',
                  style: AppText.small,
                ),
              ),
            ),
          if (prayers.isEmpty)
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No prayer recordings are available for this round.',
                style: AppText.small,
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryPrayerName extends StatelessWidget {
  const _HistoryPrayerName({required this.voice, required this.expired});

  final VoicePrayer voice;
  final bool expired;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        const Icon(LucideIcons.userRound, size: 17, color: AppColors.muted),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                voice.name ?? 'Prayer partner',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${voice.city ?? 'Location not shared'} · ${expired ? 'Recording expired' : 'Recording unavailable'}',
                style: AppText.small,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Person _historyPerson(String id, HistoryEntry entry) {
  for (final round in entry.rounds) {
    for (final prayer in round.prayers) {
      if (prayer.personId == id) {
        if (prayer.isExamplePerson) {
          for (final person in mockPeople) {
            if (person.id == id) return person;
          }
        }
        return Person(
          id: id,
          name: prayer.displayName ?? 'Prayer partner',
          city: prayer.city ?? '',
          church: '',
          color: AppColors.warm,
        );
      }
    }
  }
  if (entry.isExample) {
    for (final person in mockPeople) {
      if (person.id == id) return person;
    }
  }
  return Person(
    id: id,
    name: 'Prayer partner',
    city: '',
    church: '',
    color: AppColors.warm,
  );
}
