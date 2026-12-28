import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../../library/components/offline_tab_notice.dart';
import '../../prayers/models/prayer_request.dart';
import '../../prayers/sheets/request_sheet.dart';
import '../components/feed_cards.dart';
import '../components/home_feed_tabs.dart';
import '../components/journey_section.dart';
import '../components/verse_of_the_day_card.dart';

/// "Happening today" and the verse of the day, then a tabbed feed of posts (All / For you /
/// Prayer requests / Voices / Milestones): prayer requests, voiced verses, new-prayer and
/// thank-you notices, and the church race and level-ups, mixed by recency. The day's journey
/// and the language race close the tabs that show them.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  HomeFeedTab _tab = HomeFeedTab.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StoreGate(
      stores: [services.bible, services.prayers, services.points],
      alsoListenTo: [services.session, services.circles],
      offline: (context, retry) => OfflineTabNotice(onRetry: retry),
      builder: (context) => TabScreen(
        children: [
          TopBar(title: l10n.appName),
          const _HappeningTodayHeader(),
          const VerseOfTheDayCard(),
          FullBleed(
            child: HomeFeedTabs(
              tab: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
          ),
          ..._FeedEntries(tab: _tab).build(context),
          Center(
            child: Text(
              l10n.homeFeedCaughtUp,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          const _AdminButton(),
          FinePrint(l10n.homeExampleDataNote),
          if (_tab == HomeFeedTab.all || _tab == HomeFeedTab.forYou)
            const FullBleed(child: JourneySection()),
          if ((_tab == HomeFeedTab.all || _tab == HomeFeedTab.milestones) &&
              services.bible.editions.isNotEmpty)
            LanguageRaceFeedCard(
              editions: services.bible.editions,
              myLanguage: services.bible.language,
              occurredAt: DateTime.now().subtract(const Duration(hours: 2)),
            ),
        ],
      ),
    );
  }
}

enum _Kind { verseRead, prayerRequest, forYou, thankYou, system }

class _Entry {
  const _Entry({required this.kind, required this.at, required this.build});

  final _Kind kind;
  final DateTime at;
  final Widget Function() build;
}

/// Gathers one feed card per recent event across the Bible, Prayer and Circles stores, sorts them
/// by recency, and keeps only the kinds [tab] shows.
class _FeedEntries {
  _FeedEntries({required this.tab});

  final HomeFeedTab tab;

  List<Widget> build(BuildContext context) {
    final bible = services.bible;
    final prayers = services.prayers;
    final circles = services.circles;
    final now = DateTime.now();

    final entries = <_Entry>[
      for (final item in bible.recentReadings)
        _Entry(
          kind: _Kind.verseRead,
          at: item.occurredAt,
          build: () => VerseReadFeedCard(item: item),
        ),
      for (final request in prayers.requests)
        _Entry(
          kind: _Kind.prayerRequest,
          at: request.createdAt ?? now,
          build: () => PrayerRequestFeedCard(
            request: request,
            onOpen: () => showRequestSheet(context, request.id),
          ),
        ),
      for (final mine in prayers.myRequests)
        if (mine.newCount > 0)
          _Entry(
            kind: _Kind.forYou,
            at: _newestVoiceAt(mine) ?? now,
            build: () => ForYouNoticeFeedCard(
              request: mine,
              occurredAt: _newestVoiceAt(mine) ?? now,
              onOpen: () {
                services.prayers.openMyRequest(mine.id);
                context.push('/prayers/request/${mine.id}');
              },
            ),
          ),
      for (final notice in prayers.recentThankYous)
        _Entry(
          kind: _Kind.thankYou,
          at: notice.occurredAt,
          build: () => ThankYouFeedCard(notice: notice),
        ),
      if (bible.churchRace.isNotEmpty)
        _Entry(
          kind: _Kind.system,
          at: now.subtract(const Duration(hours: 5)),
          build: () => ChurchRaceFeedCard(
            race: bible.churchRace,
            occurredAt: now.subtract(const Duration(hours: 5)),
          ),
        ),
      _Entry(
        kind: _Kind.system,
        at: now.subtract(const Duration(days: 2)),
        build: () => LevelUpFeedCard(
          level: bible.level,
          booksVoiced: bible.booksVoiced,
          booksToNext: bible.booksToNextLevel,
          occurredAt: now.subtract(const Duration(days: 2)),
        ),
      ),
      for (final notice in circles.recentMilestones)
        _Entry(
          kind: _Kind.system,
          at: notice.occurredAt,
          build: () => CircleMilestoneFeedCard(
            notice: notice,
            onOpen: () => context.push('/circles/${notice.circleId}'),
          ),
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));

    return [
      for (final e in entries)
        if (_matchesTab(e.kind)) e.build(),
    ];
  }

  bool _matchesTab(_Kind kind) => switch (tab) {
    HomeFeedTab.all => true,
    HomeFeedTab.forYou => kind == _Kind.forYou || kind == _Kind.thankYou,
    HomeFeedTab.prayerRequests => kind == _Kind.prayerRequest,
    HomeFeedTab.voices => kind == _Kind.verseRead,
    HomeFeedTab.milestones => kind == _Kind.system,
  };

  DateTime? _newestVoiceAt(MyRequest request) {
    DateTime? latest;
    for (final voice in request.voices.take(request.newCount)) {
      final at = voice.createdAt;
      if (at != null && (latest == null || at.isAfter(latest))) latest = at;
    }
    return latest;
  }
}

/// "Happening today" with a line of real counts beneath it: every voice recorded across the
/// Bible, the prayer requests opened today in Manila, and every prayer given. The server works
/// all three out as aggregates, so they are whole-platform totals and not a tally of whatever
/// this device happens to have loaded.
///
/// A count that cannot be fetched never takes Home down with it: the line says so on its own and
/// offers a retry, while the feed below carries on. That is why the store is listened to rather
/// than gated on in [StoreGate].
class _HappeningTodayHeader extends StatelessWidget {
  const _HappeningTodayHeader();

  @override
  Widget build(BuildContext context) => Watch([services.homeStats], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = services.homeStats;
    const muted = TextStyle(fontSize: 12.5, color: AppColors.muted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.happeningTodayTitle, style: AppText.h2),
        const SizedBox(height: 3),
        if (store.error != null)
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.happeningTodayUnavailable,
                  key: const Key('happening-today-error'),
                  style: muted,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const Key('happening-today-retry'),
                onTap: () => store.load(force: true),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: LinkLabel(l10n.loadFailedRetry),
                ),
              ),
            ],
          )
        else if (!store.hasCounts)
          // Before the first answer: the line keeps its place rather than appearing late and
          // pushing the feed down.
          Text(
            l10n.happeningTodayLoading,
            key: const Key('happening-today-loading'),
            style: muted,
          )
        else
          Text(
            l10n.happeningTodayStats(
              store.stats.voices,
              store.stats.requests,
              store.stats.prayers,
            ),
            key: const Key('happening-today-stats'),
            style: muted,
          ),
      ],
    );
  }
}

class _AdminButton extends StatelessWidget {
  const _AdminButton();

  @override
  Widget build(BuildContext context) {
    return Watch(
      [services.bible, services.session],
      // Moderators and admins only.
      builder: (context) => !services.session.isStaff
          ? const SizedBox.shrink()
          : AppButton(
              label: AppLocalizations.of(context).homeAdminReportQueue,
              icon: LucideIcons.shield,
              variant: AppButtonVariant.white,
              expand: true,
              trailing: CountBadge('${services.bible.openReports}'),
              onPressed: () => context.push('/admin'),
            ),
    );
  }
}
