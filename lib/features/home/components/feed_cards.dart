import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../../../shared/relative_time.dart';
import '../../circles/api/circle_repository.dart' show CircleMilestone;
import '../../bible/models/edition.dart';
import '../../bible/models/progress.dart';
import '../../bible/models/recent_reading.dart';
import '../../prayers/api/prayer_repository.dart' show ThankYouNotice;
import '../../prayers/components/request_body.dart';
import '../../prayers/models/prayer_request.dart';

/// Leading icon badge, bold title and "N ago" for every feed card below, matching the prototype's
/// consistent card chrome (an icon circle, a header line, a time line, an optional trailing link).
class FeedCardHeader extends StatelessWidget {
  const FeedCardHeader({
    super.key,
    this.icon,
    this.glyph,
    required this.title,
    required this.time,
    this.dark = false,
    this.trailing,
  }) : assert(
         (icon == null) != (glyph == null),
         'A card header carries either an icon or its own glyph, never both.',
       );

  final IconData? icon;

  /// A card's own drawing in place of [icon], inside the same 32px badge. It must keep to the
  /// [iconSize] square the glyph would have filled, so the badge and the row beside it do not move.
  final Widget? glyph;

  final String title;
  final String time;

  /// A dark (espresso) badge for personal notices, a soft light one for system/community cards.
  final bool dark;
  final Widget? trailing;

  /// The circular badge, and the square its contents fill. A [glyph] keeps to both.
  static const badgeSize = 32.0;
  static const iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dark ? AppColors.espresso : AppColors.soft,
          ),
          child:
              glyph ??
              Icon(
                icon,
                size: iconSize,
                color: dark ? AppColors.card : AppColors.good,
              ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                time,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// A single colored circle avatar from initials alone (not every name on a feed card is a
/// [Person] from the example registry: prayer-request authors are their own identities).
class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials, required this.color});

  final String initials;
  final Color color;
  static const double size = 36;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size / 2.6,
          fontWeight: FontWeight.w700,
          color: AppColors.card,
        ),
      ),
    );
  }
}

String _initialsOf(String name) => name
    .split(' ')
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w[0].toUpperCase())
    .join();

/// Someone voicing a verse in the community: "{name} read a verse", their city, the verse's text
/// and reference, and its playable recording. Home feed's Voices tab (and part of All).
class VerseReadFeedCard extends StatelessWidget {
  const VerseReadFeedCard({super.key, required this.item});

  final RecentReading item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reading = item.reading;
    final person = reading.readerId == null
        ? null
        : personById(reading.readerId!);
    final name = person?.name ?? reading.readerName;
    return Panel(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InitialsAvatar(
              initials: _initialsOf(name),
              color: person?.color ?? AppColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.feedReadAVerse(name),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    [
                      if (person?.city != null) person!.city,
                      relativeTime(l10n, item.occurredAt),
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Text(
          '“${item.verse.text}”',
          style: AppText.scripture.copyWith(fontSize: 16, height: 1.4),
        ),
        Text(
          '${item.verse.reference} · English · NIV',
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        ListenableBuilder(
          listenable: services.player,
          builder: (context, _) {
            final key = 'feed-reading-${reading.id}';
            final playing = services.player.isPlaying(key);
            return VoiceRow(
              title: item.verse.reference,
              subtitle: formatClock(reading.seconds),
              textWidth: 92,
              compact: true,
              playLabel: l10n.feedTapToHear,
              stopLabel: l10n.feedTapToHear,
              showStop: playing,
              onStop: services.player.stop,
              onPlay: () => services.player.play(
                PlaybackItem(
                  key: key,
                  label: item.verse.reference,
                  subtitle: name,
                  text: item.verse.text,
                  voice: reading.id.hashCode,
                  url: reading.audioUrl,
                  requiresAuthentication: reading.requiresAuthentication,
                ),
              ),
              wave: WaveMini(
                seed: reading.id.hashCode,
                bars: 14,
                active: playing,
              ),
            );
          },
        ),
        Text(
          l10n.feedTapToHear,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// A slimmer version of the Wall's [RequestCard] for the Home feed: what they asked, how many
/// prayed today and hours left, and Pray — opening the same request sheet as everywhere else.
class PrayerRequestFeedCard extends StatelessWidget {
  const PrayerRequestFeedCard({
    super.key,
    required this.request,
    required this.onOpen,
  });

  final PrayerRequest request;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final anonymous =
        request.author == 'Anonymous' || request.author == 'A prayer partner';
    return Panel(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            anonymous
                ? Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.soft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.heart,
                      size: 16,
                      color: AppColors.muted,
                    ),
                  )
                : _InitialsAvatar(
                    initials: _initialsOf(request.author),
                    color: AppColors.warm,
                  ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.feedAskedForPrayer(request.author),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    [
                      request.place,
                      l10n.requestDayPill(request.round),
                      relativeTime(l10n, request.createdAt ?? DateTime.now()),
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Text(request.title, style: AppText.h3.copyWith(fontSize: 16)),
        RequestBody(request: request, textLabel: l10n.feedPrayerRequestLabel),
        Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.feedPrayedCount(request.prayedCount)} · ${l10n.hoursLeftChip(request.hoursLeft)}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: prayers.hasPrayed(request.id)
              ? StatusTag(l10n.requestYouPrayedTag, positive: true)
              : AppButton(
                  label: l10n.requestPrayButton,
                  icon: LucideIcons.mic,
                  small: true,
                  onPressed: request.isFull ? null : onOpen,
                ),
        ),
      ],
    );
  }
}

/// "{N} new voice prayers for '{title}'", with the responders' faces, for one of your own open
/// requests. Opens My requests. Home feed's For you tab (and part of All).
class ForYouNoticeFeedCard extends StatelessWidget {
  const ForYouNoticeFeedCard({
    super.key,
    required this.request,
    required this.occurredAt,
    required this.onOpen,
  });

  final MyRequest request;
  final DateTime occurredAt;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final faces = [
      for (final voice in request.voices.take(request.newCount))
        if (voice.isExamplePerson) personById(voice.personId),
    ].whereType<Person>().toList();
    return Panel(
      children: [
        FeedCardHeader(
          icon: LucideIcons.heart,
          dark: true,
          title: l10n.homeFeedTabForYou,
          time: relativeTime(l10n, occurredAt),
        ),
        Text(
          l10n.feedNewVoicesForRequest(request.newCount, request.title),
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        if (faces.isNotEmpty) FaceStack(people: faces),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.votdListen,
            icon: Icons.play_arrow_rounded,
            small: true,
            onPressed: onOpen,
          ),
        ),
      ],
    );
  }
}

/// A thank-you message and love gift from someone you prayed for. Home feed's For you tab (and
/// part of All).
class ThankYouFeedCard extends StatelessWidget {
  const ThankYouFeedCard({super.key, required this.notice});

  final ThankYouNotice notice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        FeedCardHeader(
          icon: LucideIcons.heart,
          dark: true,
          title: l10n.feedThankYouHeader,
          time: relativeTime(l10n, notice.occurredAt),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '“${notice.message}”',
            style: AppText.scripture.copyWith(fontSize: 15, height: 1.4),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: CapChip(l10n.feedLoveGiftPoints(notice.points)),
        ),
      ],
    );
  }
}

/// Languages racing by Bibles finished, as a feed card. Same standings as the old always-on panel.
class LanguageRaceFeedCard extends StatelessWidget {
  const LanguageRaceFeedCard({
    super.key,
    required this.editions,
    required this.myLanguage,
    required this.occurredAt,
  });

  final List<Edition> editions;
  final String myLanguage;
  final DateTime occurredAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        FeedCardHeader(
          icon: LucideIcons.star,
          title: l10n.languageRaceTitle,
          time: relativeTime(l10n, occurredAt),
        ),
        Text(
          l10n.languageRaceBiblesFinished,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        Column(
          children: [
            for (var i = 0; i < editions.length; i++)
              _RankedRow(
                rank: i + 1,
                label: editions[i].language,
                isMine: editions[i].language == myLanguage,
                detail: l10n.languageRaceRound(
                  formatCount(editions[i].round),
                  editions[i].percentVoiced,
                ),
                progress: editions[i].percentVoiced / 100,
                value: '${formatCount(editions[i].finished)}×',
                last: i == editions.length - 1,
              ),
          ],
        ),
      ],
    );
  }
}

/// Churches competing to voice the most verses this month, as a feed card.
class ChurchRaceFeedCard extends StatelessWidget {
  const ChurchRaceFeedCard({
    super.key,
    required this.race,
    required this.occurredAt,
  });

  final List<ChurchStanding> race;
  final DateTime occurredAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        FeedCardHeader(
          icon: LucideIcons.star,
          title: l10n.churchRaceTitle,
          time: relativeTime(l10n, occurredAt),
        ),
        Text(
          l10n.churchRaceThisMonth,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        Column(
          children: [
            for (var i = 0; i < race.length; i++)
              _RankedRow(
                rank: i + 1,
                label: race[i].label,
                isMine: race[i].isMine,
                value: formatCount(race[i].verses),
                last: i == race.length - 1,
              ),
          ],
        ),
      ],
    );
  }
}

class _RankedRow extends StatelessWidget {
  const _RankedRow({
    required this.rank,
    required this.label,
    required this.isMine,
    required this.value,
    required this.last,
    this.detail,
    this.progress,
  });

  final int rank;
  final String label;
  final bool isMine;
  final String? detail;
  final double? progress;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$rank',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isMine) ...[const SizedBox(width: 4), const YouChip()],
                  ],
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                      fontFeatures: AppText.tabular,
                    ),
                  ),
                if (progress != null) ...[
                  const SizedBox(height: 6),
                  ProgressBar(value: progress!),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// The level card's badge: five bars that climb as the reader does, in place of a fixed chart
/// glyph. Bar `n` stands tall once level `n` is reached, so Listener shows one and Psalmist shows
/// all five.
///
/// It draws inside the [FeedCardHeader.iconSize] square the old `Icon` filled, so the badge, the
/// title beside it and the card around them keep the dimensions they already had. Bars not yet
/// reached keep a stub rather than disappearing: the five slots stay a chart at every level, and
/// nothing reflows as one rises.
class LevelBarsIcon extends StatelessWidget {
  const LevelBarsIcon({super.key, required this.level});

  /// The level the reader is on, counted from 1. Taken from the card's own [Level]; this widget
  /// decides nothing about thresholds or progression.
  final int level;

  /// The square the glyph fills, matching the icon it replaces.
  static const side = FeedCardHeader.iconSize;

  static const bars = 5;

  /// Five 2px bars with four 1.5px gaps fill the 16px square exactly, which is what
  /// [MainAxisAlignment.spaceBetween] lays out below.
  static const _barWidth = 2.0;

  /// A bar still ahead of the reader.
  static const _stub = 3.0;

  /// The shortest raised bar. Taller than [_stub], so one reached bar reads as raised and not
  /// merely as a coloured stub.
  static const _base = 5.0;

  /// A rise of one step: the bar you are on is the tallest drawn.
  static double heightOf(int bar) => _base + (side - _base) * (bar - 1) / (bars - 1);

  static const _reached = AppColors.good;
  static final _ahead = AppColors.good.withValues(alpha: .22);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('level-bars-icon'),
      width: side,
      height: side,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var bar = 1; bar <= bars; bar++)
            AnimatedContainer(
              key: Key('level-bar-$bar'),
              // The next bar rises when the reader reaches it, rather than appearing at once.
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              width: _barWidth,
              height: bar <= level ? heightOf(bar) : _stub,
              decoration: BoxDecoration(
                color: bar <= level ? _reached : _ahead,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
        ],
      ),
    );
  }
}

/// "You reached a new level": the level name, the five-step ladder, and books voiced, as a feed
/// card. Same data as the old always-on Level panel.
class LevelUpFeedCard extends StatelessWidget {
  const LevelUpFeedCard({
    super.key,
    required this.level,
    required this.booksVoiced,
    required this.booksToNext,
    required this.occurredAt,
  });

  final Level level;
  final int booksVoiced;
  final int? booksToNext;
  final DateTime occurredAt;

  static String _localizedName(AppLocalizations l10n, int number) =>
      switch (number) {
        1 => l10n.levelName1,
        2 => l10n.levelName2,
        3 => l10n.levelName3,
        4 => l10n.levelName4,
        5 => l10n.levelName5,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        FeedCardHeader(
          glyph: LevelBarsIcon(level: level.number),
          title: l10n.feedLevelUpHeader,
          time: relativeTime(l10n, occurredAt),
        ),
        Column(
          children: [
            Text(l10n.levelNumber(level.number), style: AppText.kicker),
            Text(
              _localizedName(l10n, level.number),
              style: AppText.h2.copyWith(fontSize: 26),
            ),
          ],
        ),
        _LevelSteps(current: level.number, booksVoiced: booksVoiced),
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            children: [
              Expanded(
                child: _LevelStat(
                  label: l10n.levelBooksVoiced,
                  value: l10n.levelBooksOfTotal(booksVoiced, Level.books),
                ),
              ),
              Expanded(
                child: _LevelStat(
                  label: l10n.levelToNext,
                  value: booksToNext == null
                      ? l10n.levelTopLevel
                      : l10n.levelBooksCount(booksToNext!),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LevelSteps extends StatelessWidget {
  const _LevelSteps({required this.current, required this.booksVoiced});

  /// Room above each circle for the current-level dot (a 6px dot, 6px clear of the circle).
  static const _dotLane = 12.0;

  final int current;

  /// Books voiced, for how far along the segment out of [current] the reader has come. Read
  /// against [Level]'s own thresholds; nothing here decides when a level is earned.
  final int booksVoiced;

  /// How much of the segment leaving level [from] is behind the reader, 0 to 1. Segments below
  /// the current level are done, segments above it have not started, and the one being walked
  /// fills by the books voiced since this level against the books the next one asks for.
  double _progress(int from) {
    if (from < current) return 1;
    if (from > current) return 0;
    final here = Level.all[current - 1];
    if (current >= Level.all.length) return 1;
    final next = Level.all[current];
    final span = next.threshold - here.threshold;
    if (span <= 0) return 1;
    return ((booksVoiced - here.threshold) / span).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final l in Level.all) ...[
          if (l.number > 1)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 28),
                // The connectors line up with the circles, not with the dot above them.
                child: Padding(
                  padding: const EdgeInsets.only(top: _dotLane),
                  child: _LevelConnector(
                    segment: l.number - 1,
                    progress: _progress(l.number - 1),
                  ),
                ),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A dot marks the level you are on. Every step reserves the same lane for it,
              // so the row does not shift as you move up.
              SizedBox(
                height: _dotLane,
                child: l.number == current
                    ? Center(
                        child: Container(
                          key: const Key('level-current-dot'),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.espresso,
                          ),
                        ),
                      )
                    : null,
              ),
              Container(
                key: Key('level-step-${l.number}'),
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: l.number == current ? AppColors.espresso : AppColors.card,
                  border: Border.all(
                    color: l.number == current
                        ? AppColors.espresso
                        : AppColors.line,
                  ),
                ),
                child: Text(
                  '${l.number}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: l.number == current
                        ? AppColors.card
                        : (l.number < current ? AppColors.ink : AppColors.muted),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// One hairline between two level circles, filling from the left as the reader crosses it.
///
/// It keeps the 1px line the ladder always drew: the fill is painted over the track rather than
/// added to it, so no circle, gap or card dimension moves. The track stays [AppColors.line]; what
/// is done reads in the same green as the card's badge.
class _LevelConnector extends StatelessWidget {
  const _LevelConnector({required this.segment, required this.progress});

  /// The level this segment leaves, 1 to 4.
  final int segment;

  /// How much of it is behind the reader, 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: Key('level-connector-$segment'),
      height: 1,
      child: TweenAnimationBuilder<double>(
        // No begin, so the first build lands on the value; later ones animate, which is a level
        // being reached: the segment runs out to full as the next circle lights up.
        tween: Tween<double>(end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (context, filled, _) => Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.line),
            FractionallySizedBox(
              key: Key('level-connector-fill-$segment'),
              alignment: Alignment.centerLeft,
              widthFactor: filled,
              child: const ColoredBox(color: AppColors.good),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelStat extends StatelessWidget {
  const _LevelStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            fontFeatures: AppText.tabular,
          ),
        ),
      ],
    );
  }
}

/// "{Circle} your circle": a round finishing and the next one starting. Home feed's All tab only.
class CircleMilestoneFeedCard extends StatelessWidget {
  const CircleMilestoneFeedCard({
    super.key,
    required this.notice,
    required this.onOpen,
  });

  final CircleMilestone notice;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        FeedCardHeader(
          icon: LucideIcons.users,
          title: l10n.feedCircleYourCircle(notice.circleName),
          time: relativeTime(l10n, notice.occurredAt),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              LucideIcons.checkCircle2,
              size: 18,
              color: AppColors.good,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(notice.message, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.feedOpenCircle,
            variant: AppButtonVariant.white,
            small: true,
            onPressed: onOpen,
          ),
        ),
      ],
    );
  }
}
