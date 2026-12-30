import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/home/components/verse_of_the_day_card.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flows/helpers.dart';

// The verse of the day on a Samsung Galaxy Z Fold7's folded cover screen.
//
// This began as the reproduction for content being clipped off the bottom of the card: the card
// was a `PhotoCard(height: 250)` whose verse had no `maxLines`, so a long verse simply ran off
// the bottom edge and took its reference line with it. `PhotoCard` clips with a `ClipRRect`,
// which also hides the overflow stripes that would otherwise have marked it.
//
// The compact bar that replaced that card settles it a different way: the card has no pinned
// height, and both lines are capped at one line with an ellipsis. So these no longer measure
// "does the verse fit inside 250px" but the property that actually matters now -- a long verse
// is ellipsized rather than clipped, overflowing, or pushing the reference line out of the card.
//
// The long-verse fixture is kept: it is what made the original defect visible, and it is still
// the only thing in the suite that exercises a verse too long for one line. The mock verse of
// the day (Psalm 23:1) is short enough to fit at any size these tests use.

/// Isaiah 9:6 in the American Standard Version, the edition the mocks serve. A real, single verse
/// of 196 characters, and a very ordinary choice for a verse of the day.
const _longVerse =
    'For unto us a child is born, unto us a son is given; and the government shall be upon his '
    'shoulder: and his name shall be called Wonderful, Counsellor, Mighty God, Everlasting '
    'Father, Prince of Peace.';

/// Serves [_longVerse] as the verse of the day, keeping the reading (and so the "Read by" line)
/// that the real card shows once a verse has a voice.
class _BibleWithLongVerseOfTheDay extends MockBibleRepository {
  _BibleWithLongVerseOfTheDay() : super(latency: Duration.zero);

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String version) async {
    final votd = await super.fetchVerseOfTheDay(version);
    return VerseOfTheDay(
      verse: const Verse(
        book: 'Isaiah',
        bookId: 'isaiah',
        chapter: 9,
        number: 6,
        text: _longVerse,
      ),
      reading: votd.reading,
    );
  }
}

Services _servicesWithLongVerseOfTheDay() => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: _BibleWithLongVerseOfTheDay(),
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

/// The folded cover screen: 1080 x 2520 physical pixels at a ratio of 3 is 360 x 840 logical,
/// about 8% narrower than the 390 x 844 the rest of the suite uses and no shorter.
const _coverScreen = Size(1080, 2520);

/// What the rest of the suite runs at, for comparison.
const _testPhoneScreen = Size(1170, 2532);

/// A status bar and a gesture navigation bar. [FakeViewPadding] is in physical pixels, as
/// `ViewPadding` always is, so these are 32dp and 24dp at a ratio of 3.
const _systemInsets = FakeViewPadding(top: 96, bottom: 72);

/// Starts the app, then moves it onto [screen] with real system insets. `startApp` registers the
/// teardown that puts every view override back.
Future<void> _startOn(WidgetTester tester, Size screen, {double textScale = 1}) async {
  await startApp(tester, using: _servicesWithLongVerseOfTheDay());
  tester.view
    ..physicalSize = screen
    ..devicePixelRatio = 3
    ..viewPadding = _systemInsets
    ..padding = _systemInsets;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await settle(tester);
}

Finder _inCard(Finder matching) =>
    find.descendant(of: find.byType(VerseOfTheDayCard), matching: matching);

/// Asserts the long verse is shortened to one line inside the card rather than clipped by it,
/// and that the reference line above it is still wholly inside the card.
void _expectVerseEllipsizedInsideCard(WidgetTester tester) {
  final card = tester.getRect(find.byType(VerseOfTheDayCard));
  final verse = tester.getRect(_inCard(find.text(_longVerse)));
  final reference = tester.getRect(_inCard(find.textContaining('Read by')));

  final paragraph = tester.renderObject<RenderParagraph>(_inCard(find.text(_longVerse)));
  expect(
    paragraph.didExceedMaxLines,
    isTrue,
    reason: 'This fixture is meant to be longer than one line; it no longer tests anything.',
  );

  for (final (name, box) in [('verse', verse), ('reference', reference)]) {
    expect(
      box.bottom,
      lessThanOrEqualTo(card.bottom),
      reason:
          'The $name runs ${(box.bottom - card.bottom).toStringAsFixed(1)}px past the bottom of '
          'its ${card.height.toStringAsFixed(0)}px card.',
    );
    expect(
      box.right,
      lessThanOrEqualTo(card.right + 0.01),
      reason: 'The $name runs past the right edge of its card instead of being shortened.',
    );
  }

  // One line each, so the bar keeps its height whatever the verse says.
  expect(verse.height, lessThan(40), reason: 'The verse grew to more than one line.');
}

void main() {
  testWidgets('a long verse of the day is shortened to fit on the folded cover screen', (
    tester,
  ) async {
    await _startOn(tester, _coverScreen);

    expect(find.byType(VerseOfTheDayCard), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'The card overflowed while laying out.');
    _expectVerseEllipsizedInsideCard(tester);
  });

  testWidgets('a long verse of the day is shortened to fit at a 1.3 text scale', (tester) async {
    await _startOn(tester, _coverScreen, textScale: 1.3);

    expect(find.byType(VerseOfTheDayCard), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'The card overflowed while laying out.');
    _expectVerseEllipsizedInsideCard(tester);
  });

  testWidgets('a long verse of the day is shortened to fit at the size the suite already uses', (
    tester,
  ) async {
    await _startOn(tester, _testPhoneScreen);

    expect(find.byType(VerseOfTheDayCard), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'The card overflowed while laying out.');
    _expectVerseEllipsizedInsideCard(tester);
  });
}
