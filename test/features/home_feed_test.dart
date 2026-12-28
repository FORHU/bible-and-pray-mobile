import 'package:biblenprayer/app/services.dart';
import 'dart:async';

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/recent_reading.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/home/api/home_repository.dart';
import 'package:biblenprayer/features/home/components/feed_cards.dart';
import 'package:biblenprayer/features/home/components/verse_of_the_day_card.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/shared/components/layout.dart';
import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flows/helpers.dart';

/// No new backend support yet for the Home feed's community-voice, thank-you or circle-milestone
/// cards (see `ApiBibleRepository`/`ApiPrayerRepository`/`ApiCircleRepository`): each answers with
/// an empty list, exactly as those live repositories do.
class _BibleWithoutNewFeedData extends MockBibleRepository {
  _BibleWithoutNewFeedData() : super(latency: Duration.zero);

  @override
  Future<List<RecentReading>> fetchRecentReadings() async => const [];
}

class _PrayerWithoutNewFeedData extends MockPrayerRepository {
  _PrayerWithoutNewFeedData() : super(latency: Duration.zero);

  @override
  Future<List<ThankYouNotice>> fetchRecentThankYous() async => const [];
}

class _CircleWithoutMilestones extends MockCircleRepository {
  _CircleWithoutMilestones() : super(latency: Duration.zero);

  @override
  Future<List<CircleMilestone>> fetchRecentMilestones() async => const [];
}

Services _servicesWithoutNewFeedData() => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: _BibleWithoutNewFeedData(),
  libraryRepository: MockLibraryRepository(
    latency: Duration.zero,
    bible: MockBibleRepository(latency: Duration.zero),
  ),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: _PrayerWithoutNewFeedData(),
  circleRepository: _CircleWithoutMilestones(),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

/// Home's counters come from the API now, so the suite supplies them rather than letting the
/// screen add anything up for itself.
Services _servicesWithHomeRepository(HomeRepository home) => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(
    latency: Duration.zero,
    bible: MockBibleRepository(latency: Duration.zero),
  ),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  homeRepository: home,
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

Services _servicesWithHomeStats(HomeStats stats) =>
    _servicesWithHomeRepository(_CountingHomeRepository(stats: stats));

/// Answers [stats], and remembers how many times it was asked.
class _CountingHomeRepository implements HomeRepository {
  _CountingHomeRepository({this.stats = const HomeStats(voices: 1, requests: 1, prayers: 1)});

  HomeStats stats;
  int calls = 0;

  @override
  Future<HomeStats> fetchStats() async {
    calls += 1;
    return stats;
  }
}

/// Never answers, so the header stays in its loading state.
class _PendingHomeRepository implements HomeRepository {
  final _answer = Completer<HomeStats>();

  @override
  Future<HomeStats> fetchStats() => _answer.future;
}

/// Fails the first time, then answers [stats] once the retry sets one.
class _FailingHomeRepository implements HomeRepository {
  HomeStats? stats;
  int calls = 0;

  @override
  Future<HomeStats> fetchStats() async {
    calls += 1;
    final answer = stats;
    if (answer == null) throw const NetworkError('offline');
    return answer;
  }
}

void main() {
  // "Happening today" heads Home, above the verse of the day, with a line of counts the API
  // reports: total live voices, prayer requests made today in Manila, and total prayers.
  group('the Happening today header', () {
    testWidgets('heads Home with the server\'s counts, above the verse of the day', (tester) async {
      await startApp(tester, using: _servicesWithHomeStats(const HomeStats(voices: 128, requests: 37, prayers: 1204)));

      expect(find.text('Happening today'), findsOneWidget);
      expect(
        find.text('128 voices \u00b7 37 prayer requests \u00b7 1204 prayers'),
        findsOneWidget,
        reason: 'the three totals exactly as the API gave them, not recounted on the device',
      );

      expect(
        tester.getTopLeft(find.text('Happening today')).dy,
        lessThan(tester.getTopLeft(find.byType(VerseOfTheDayCard)).dy),
        reason: 'the header must sit above the verse of the day, not below it.',
      );
    });

    testWidgets('says it is still counting while the request is in flight', (tester) async {
      await startApp(tester, using: _servicesWithHomeRepository(_PendingHomeRepository()));

      expect(find.byKey(const Key('happening-today-loading')), findsOneWidget);
      expect(find.byKey(const Key('happening-today-stats')), findsNothing);
      expect(find.byKey(const Key('happening-today-error')), findsNothing);
      // Home itself is not held up by the counters.
      expect(find.byType(VerseOfTheDayCard), findsOneWidget);
    });

    testWidgets('shows zeros rather than nothing when the server has counted nothing yet', (tester) async {
      await startApp(tester, using: _servicesWithHomeStats(HomeStats.empty));

      expect(find.text('0 voices \u00b7 0 prayer requests \u00b7 0 prayers'), findsOneWidget);
    });

    testWidgets('says so and offers a retry when the counts cannot be fetched', (tester) async {
      final repository = _FailingHomeRepository();
      await startApp(tester, using: _servicesWithHomeRepository(repository));

      expect(find.byKey(const Key('happening-today-error')), findsOneWidget);
      expect(find.byKey(const Key('happening-today-stats')), findsNothing);
      // The rest of Home carries on: a missing count is not a broken screen.
      expect(find.byType(VerseOfTheDayCard), findsOneWidget);
      expect(find.byKey(const Key('home-feed-tab-all')), findsOneWidget);

      final before = repository.calls;
      repository.stats = const HomeStats(voices: 5, requests: 4, prayers: 3);
      await tapKey(tester, 'happening-today-retry');

      expect(repository.calls, greaterThan(before), reason: 'the retry asks the server again');
      expect(find.text('5 voices \u00b7 4 prayer requests \u00b7 3 prayers'), findsOneWidget);
      expect(find.byKey(const Key('happening-today-error')), findsNothing);
    });

    testWidgets('asks the server once, however much you move around the app', (tester) async {
      final repository = _CountingHomeRepository();
      await startApp(tester, using: _servicesWithHomeRepository(repository));

      for (final tab in ['nav-bible', 'nav-prayers', 'nav-circles', 'nav-home']) {
        await tapKey(tester, tab);
      }

      expect(repository.calls, 1, reason: 'navigating must not re-fetch the counters');
    });

    testWidgets('stays on every feed tab', (tester) async {
      await startApp(tester);
      for (final key in [
        'home-feed-tab-forYou',
        'home-feed-tab-prayerRequests',
        'home-feed-tab-voices',
        'home-feed-tab-milestones',
        'home-feed-tab-all',
      ]) {
        await tapKey(tester, key);
        expect(find.text('Happening today'), findsOneWidget, reason: 'missing on $key');
      }
    });
  });

  group('the Home feed tabs', () {
    testWidgets(
      'All shows prayer requests, voiced verses and system cards together',
      (tester) async {
        await startApp(tester);

        expect(
          find.text('Job interview on Friday'),
          findsOneWidget,
          reason: 'a Wall prayer request',
        );
        expect(
          find.text('Pastor Ben read a verse'),
          findsOneWidget,
          reason: 'a community voiced verse',
        );
        expect(find.text('Language race'), findsOneWidget);
        expect(find.text('Church race'), findsOneWidget);
        expect(find.text('You reached a new level'), findsOneWidget);
        expect(find.text("Today’s journey"), findsOneWidget);
      },
    );

    testWidgets('Language race is the last scrollable section on All', (tester) async {
      await startApp(tester);
      final race = find.byType(LanguageRaceFeedCard);
      final screen = find.ancestor(of: race, matching: find.byType(TabScreen));
      expect(tester.widget<TabScreen>(screen).children.last, same(tester.widget(race)));
      expect(find.text('Language race').hitTestable(), findsNothing);

      final position = Scrollable.of(tester.element(race)).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Language race').hitTestable(), findsOneWidget);
    });

    testWidgets('Prayer requests shows only prayer-request cards', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'home-feed-tab-prayerRequests');

      expect(find.text('Job interview on Friday'), findsOneWidget);
      expect(find.text('Pastor Ben read a verse'), findsNothing);
      expect(find.text('Language race'), findsNothing);
      expect(find.text("Today’s journey"), findsNothing);
    });

    testWidgets('Voices shows only voiced-verse cards', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'home-feed-tab-voices');

      expect(find.text('Pastor Ben read a verse'), findsOneWidget);
      expect(find.text('Job interview on Friday'), findsNothing);
      expect(find.text('Language race'), findsNothing);
      expect(find.text("Today’s journey"), findsNothing);
    });

    testWidgets('For you shows the journey plus only personal notices', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'home-feed-tab-forYou');

      expect(find.text("Today’s journey"), findsOneWidget);
      expect(find.textContaining('Thank you all for praying'), findsOneWidget);
      expect(find.text('Job interview on Friday'), findsNothing);
      expect(find.text('Pastor Ben read a verse'), findsNothing);
      expect(find.text('Language race'), findsNothing);
    });

    // The prototype's feed has five filters; Milestones was the one missing here, so the church
    // race, level-ups, circle milestones and the language race could only be seen mixed into All.
    testWidgets('Milestones shows only the races and level-ups', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'home-feed-tab-milestones');

      expect(find.text('Church race'), findsOneWidget);
      expect(find.text('Job interview on Friday'), findsNothing);
      expect(find.text('Pastor Ben read a verse'), findsNothing);
      expect(find.textContaining('Thank you all for praying'), findsNothing);
      expect(find.text("Today’s journey"), findsNothing);

      // The language race closes this tab, as it closes All.
      final race = find.text('Language race');
      final position = Scrollable.of(tester.element(race)).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Language race').hitTestable(), findsOneWidget);
    });

    testWidgets(
      'every tab includes "caught up" and, for staff, the admin queue',
      (tester) async {
        await startApp(tester);
        for (final key in [
          'home-feed-tab-forYou',
          'home-feed-tab-prayerRequests',
          'home-feed-tab-voices',
          'home-feed-tab-milestones',
          'home-feed-tab-all',
        ]) {
          await tapKey(tester, key);
          expect(find.text("You’re all caught up"), findsOneWidget);
          expect(find.text('Admin: report queue'), findsOneWidget);
        }
      },
    );
  });

  group('the Home feed in live mode, with no backend support yet for new card types', () {
    testWidgets(
      'leaves out voiced verses, thank-yous and circle milestones without failing Home',
      (tester) async {
        await startApp(tester, using: _servicesWithoutNewFeedData());

        expect(find.text('Could not load this screen'), findsNothing);
        expect(find.text("Today’s journey"), findsOneWidget);
        expect(find.textContaining('read a verse'), findsNothing);
        expect(find.text("You’re all caught up"), findsOneWidget);
      },
    );
  });

  group('the Home feed across interface languages', () {
    for (final language in AppLocale.values) {
      testWidgets(
        'renders every tab without overflow in ${language.code}, narrow width',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(360, 800));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          await startApp(tester);
          await services.locale.setLanguage(language);
          await settle(tester);
          expect(
            tester.takeException(),
            isNull,
            reason: 'the All tab must not overflow in ${language.code}',
          );

          for (final key in [
            'home-feed-tab-forYou',
            'home-feed-tab-prayerRequests',
            'home-feed-tab-voices',
          ]) {
            await tapKey(tester, key);
            expect(
              tester.takeException(),
              isNull,
              reason: '$key must not overflow in ${language.code}',
            );
          }
        },
      );
    }
  });
}
