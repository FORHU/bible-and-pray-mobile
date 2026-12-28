import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers.dart';

/// A chapter or book opened from Home or Points opens over that screen, so the back button, the
/// iOS edge swipe and Android's back gesture all return there. Inside the Bible tab, back still
/// steps from chapter to book to the book list.
void main() {
  Future<String> openJourneyChapter(WidgetTester tester) async {
    await startApp(tester);
    final book = services.bible.nextBookToRead!.id;
    await tapText(tester, 'Read a verse');
    expect(topLocation(tester), '/bible/$book/1');
    return book;
  }

  void expectHome(WidgetTester tester) {
    expect(topLocation(tester), '/home');
    expect(find.text('Today’s journey'), findsOneWidget);
  }

  group('a chapter opened from Home', () {
    testWidgets('iOS: a swipe from the left edge returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await swipeBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android back returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('the back button returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await tapKey(tester, 'chapter-back');
      expectHome(tester);
    });

    testWidgets('paging to the next chapter still goes back to Home', (tester) async {
      final book = await openJourneyChapter(tester);
      await tapKey(tester, 'next-chapter');
      expect(topLocation(tester), '/bible/$book/2');
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  // The verse of the day's own card. It opens a chapter the same way the journey tiles do, and
  // nothing covered it before: the compact card routes both the text and the trailing button
  // through one openVerse(), and a `go` there would replace Home instead of opening over it,
  // leaving back with nowhere to return to.
  group('the verse of the day opened from Home', () {
    Future<void> openFromText(WidgetTester tester) async {
      await startApp(tester);
      await tapKey(tester, 'votd-open-text');
      expect(topLocation(tester), '/bible/psalms/23');
    }

    testWidgets('iOS: a swipe from the left edge returns to Home', (tester) async {
      await openFromText(tester);
      await swipeBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android back returns to Home', (tester) async {
      await openFromText(tester);
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('the back button returns to Home', (tester) async {
      await openFromText(tester);
      await tapKey(tester, 'chapter-back');
      expectHome(tester);
    });

    testWidgets('the trailing button plays the verse rather than leaving Home', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'votd-play');

      expect(topLocation(tester), '/home');
      expect(services.player.current, isNotNull);
      services.player.stop();
    });
  });

  // A verse still waiting for a voice has a chevron there instead of a play button, and that
  // chevron is the card's other way into the chapter.
  group('a verse of the day with no voice yet', () {
    Future<void> openFromButton(WidgetTester tester) async {
      await startApp(tester, using: _servicesWithUnvoicedVerseOfTheDay());
      await tapKey(tester, 'votd-open-button');
      expect(topLocation(tester), '/bible/psalms/23');
    }

    testWidgets('its trailing button opens the chapter, and the back button returns to Home', (
      tester,
    ) async {
      await openFromButton(tester);
      await tapKey(tester, 'chapter-back');
      expectHome(tester);
    });

    testWidgets('iOS: a swipe from the left edge returns to Home', (tester) async {
      await openFromButton(tester);
      await swipeBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android back returns to Home', (tester) async {
      await openFromButton(tester);
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  group('a book opened from Points', () {
    Future<void> openRuthFromPoints(WidgetTester tester) async {
      await startApp(tester);
      await services.library.download('ruth', 'en-asv');
      await goToRoute(tester, '/points');
      await tester.ensureVisible(find.text('Your offline books'));
      await tapKey(tester, 'offline-ruth');
      expect(topLocation(tester), '/bible/ruth');
    }

    void expectPoints(WidgetTester tester) {
      expect(topLocation(tester), '/points');
      expect(find.text('Your offline books'), findsOneWidget);
    }

    testWidgets('Android back returns to Points', (tester) async {
      await openRuthFromPoints(tester);
      await systemBack(tester);
      expectPoints(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('iOS: a swipe from the left edge returns to Points', (tester) async {
      await openRuthFromPoints(tester);
      await swipeBack(tester);
      expectPoints(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a chapter opened from that book backs out to the book, then to Points', (tester) async {
      await openRuthFromPoints(tester);
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/ruth/1');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/ruth');
      await tapKey(tester, 'book-back');
      expectPoints(tester);
    });
  });

  group('inside the Bible tab', () {
    testWidgets('back steps from chapter to book to the book list', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'book-genesis');
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/genesis/1');
      await tapKey(tester, 'next-chapter');
      expect(topLocation(tester), '/bible/genesis/2');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/genesis');
      await tapKey(tester, 'book-back');
      expect(topLocation(tester), '/bible');
    });

    testWidgets('going back from a downloaded translation keeps that translation', (tester) async {
      await startApp(tester);
      await services.library.download('ruth', 'de-tkw');
      await goToRoute(tester, '/bible/ruth?version=de-tkw');
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/ruth/1?version=de-tkw');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/ruth?version=de-tkw');
    });
  });
}

/// Serves a verse of the day that nobody has voiced yet, so the card shows its chevron instead
/// of a play button.
class _BibleWithUnvoicedVerseOfTheDay extends MockBibleRepository {
  _BibleWithUnvoicedVerseOfTheDay() : super(latency: Duration.zero);

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String version) async {
    final votd = await super.fetchVerseOfTheDay(version);
    return VerseOfTheDay(verse: votd.verse);
  }
}

Services _servicesWithUnvoicedVerseOfTheDay() => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: _BibleWithUnvoicedVerseOfTheDay(),
  libraryRepository: MockLibraryRepository(
    latency: Duration.zero,
    bible: MockBibleRepository(latency: Duration.zero),
  ),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

/// The location of the screen on top, pushed or not.
String topLocation(WidgetTester tester) {
  final router = GoRouter.of(tester.element(find.byKey(const Key('nav-home'))));
  final config = router.routerDelegate.currentConfiguration;
  final top = config.last;
  return (top is ImperativeRouteMatch ? top.matches.uri : config.uri).toString();
}

/// The iOS back swipe: a drag that starts at the very left edge of the screen.
Future<void> swipeBack(WidgetTester tester) async {
  await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
  await settle(tester);
}

/// Android's system back (the gesture or the button).
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}
