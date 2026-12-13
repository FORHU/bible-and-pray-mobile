import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/recent_reading.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/home/components/feed_cards.dart';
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

void main() {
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

    testWidgets(
      'every tab includes "caught up" and, for staff, the admin queue',
      (tester) async {
        await startApp(tester);
        for (final key in [
          'home-feed-tab-forYou',
          'home-feed-tab-prayerRequests',
          'home-feed-tab-voices',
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
