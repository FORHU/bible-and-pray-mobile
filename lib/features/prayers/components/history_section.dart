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
import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import '../sheets/love_gift_sheet.dart';
import '../sheets/pray_again_sheet.dart';
import 'prayer_voice_row.dart';
import 'request_card.dart';

/// Your past requests: the text, God answered or still praying, and everyone who prayed.
class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) =>
      Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!services.prayers.supportsHistory) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeepNote(l10n.historyApiUnavailableNote),
          const SizedBox(height: 24),
          const _HistoryUnavailable(),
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
        KeepNote(l10n.historyActiveKeepNote),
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
                  ? l10n.loadingEllipsis
                  : l10n.historyLoadMoreButton,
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.historyUnavailableTitle, style: AppText.h3),
          const SizedBox(height: 6),
          Text(
            l10n.historyUnavailableBody,
            style: AppText.muted,
          ),
        ],
      ),
    );
  }
}

class _HistoryEmpty extends StatelessWidget {
  const _HistoryEmpty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(LucideIcons.heart, size: 26, color: AppColors.warm),
          const SizedBox(height: 8),
          Text(l10n.historyEmptyTitle, style: AppText.h3),
          const SizedBox(height: 4),
          Text(
            l10n.historyEmptyBody,
            textAlign: TextAlign.center,
            style: AppText.muted,
          ),
        ],
      ),
    );
  }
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
        TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).bibleActionRetry)),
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

  Future<void> _markAnswered(BuildContext context) async {
    if (_answering) return;
    setState(() => _answering = true);
    final l10n = AppLocalizations.of(context);
    try {
      await services.prayers.markAnswered(widget.entry.id);
      services.toasts.show(l10n.historyMarkedAnsweredToast);
    } catch (_) {
      services.toasts.show(l10n.requestUpdateFailedToast);
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final h = widget.entry;
    final latest = h.latestRound;
    final status = h.answered
        ? l10n.godAnsweredLabel
        : latest?.status == PrayerRoundStatus.cancelled
        ? l10n.historyRequestCancelledStatus
        : latest?.status == PrayerRoundStatus.expired
        ? l10n.historyRoundEndedStatus
        : l10n.historyStillPrayingStatus;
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
                if (h.category != null) prayerCategoryLabel(l10n, h.category!),
                h.kind == RequestKind.text
                    ? l10n.writtenRequestLabel
                    : l10n.voiceRequestLabel,
              ].join(' · '),
              style: AppText.small,
            ),
          if (h.text != null)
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
                      TextSpan(text: l10n.historyPeoplePrayedSuffix),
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
              Text(l10n.historyRoundLabel(h.round), style: AppText.small),
              Text(l10n.historySinceLabel(h.since), style: AppText.small),
              Text(
                h.postedToday
                    ? l10n.historyOnWallNow
                    : l10n.historyLastPosted(h.lastPosted),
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
                  label: h.gifted ? l10n.giftSentLabel : l10n.loveGiftLabel,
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
                  label: l10n.prayAgainButton,
                  icon: LucideIcons.refreshCw,
                  small: true,
                  onPressed: () => showPrayAgainSheet(context, h.id),
                )
              else if (h.postedToday)
                AppButton(
                  label: l10n.historyPostedTodayButton,
                  icon: LucideIcons.refreshCw,
                  small: true,
                  onPressed: null,
                ),
              if (!h.answered)
                AppButton(
                  key: Key('mark-answered-history-${h.id}'),
                  label: _answering ? l10n.markingLabel : l10n.godAnsweredLabel,
                  small: true,
                  variant: AppButtonVariant.white,
                  trailing: _answering
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  onPressed: _answering ? null : () => _markAnswered(context),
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
    final l10n = AppLocalizations.of(context);
    final status = switch (round.status) {
      PrayerRoundStatus.active => l10n.historyRoundOpenStatus,
      PrayerRoundStatus.answered => l10n.godAnsweredLabel,
      PrayerRoundStatus.expired => l10n.historyRoundExpiredStatus,
      PrayerRoundStatus.cancelled => l10n.historyRoundCancelledStatus,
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
          l10n.historyRoundLabel(round.roundNumber),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(l10n.historyRoundSubtitle(status, round.prayerCount)),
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
                  l10n.morePrayersLinkLabel(round.prayerCount - prayers.length),
                  style: AppText.small,
                ),
              ),
            ),
          if (prayers.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.noRecordingsForRound,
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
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
                  voice.name ?? prayerPartnerFallbackName(services.locale.language.code),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  l10n.historyPrayerLocationStatus(
                    voice.city ?? l10n.locationNotShared,
                    expired ? l10n.recordingExpiredLabel : l10n.recordingUnavailableLabel,
                  ),
                  style: AppText.small,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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
          name: prayer.displayName ?? prayerPartnerFallbackName(services.locale.language.code),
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
    name: prayerPartnerFallbackName(services.locale.language.code),
    city: '',
    church: '',
    color: AppColors.warm,
  );
}
