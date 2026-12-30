import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/api_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

// Cancelling one of your own requests, the way it happens against the real server.
//
// PrayerStore only refreshes History after an edit when it is talking to the API
// (`refreshOnTabChange: prayerRepository is ApiPrayerRepository`). Cancelling then reports
// itself in two steps: the store announces the request is gone, and only afterwards awaits the
// History refresh. The announcement lands while the "Cancel request?" sheet is still open.
//
// A sheet is a route above the request screen on the same navigator, so a pop made then takes
// the sheet, not the screen. The screen used to pop on that announcement regardless, so the
// sheet closed itself next (a second route) and the screen's following update popped a third:
// the Prayers screen underneath. Nothing was left on screen -- the reported black screen.
//
// Every other prayer test runs on MockPrayerRepository, where `refreshOnTabChange` is false and
// cancelling returns before a frame is drawn, which is why none of them could see this.

/// Mock data served through the live repository's type, so [PrayerStore] turns on
/// `refreshOnTabChange` exactly as it does against the API. The latency gives the store's
/// announcement and its History refresh separate frames, as a real connection does.
class _LiveLikePrayerRepository extends MockPrayerRepository implements ApiPrayerRepository {
  _LiveLikePrayerRepository() : super(latency: const Duration(milliseconds: 150));
}

Services _liveLikeServices() => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: _LiveLikePrayerRepository(),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

/// Fails with what is actually on screen, since the symptom is that nothing is.
void _expectAppStillOnScreen(WidgetTester tester) {
  final onScreen = tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data)
      .whereType<String>()
      .where((line) => line.trim().isNotEmpty)
      .toList();

  expect(
    find.byKey(const Key('nav-home')),
    findsOneWidget,
    reason:
        'The bottom bar is gone, so more routes were popped than were opened. '
        'On screen: $onScreen',
  );
  expect(onScreen, isNotEmpty, reason: 'The screen is blank.');
}

void main() {
  testWidgets('cancelling against the live API leaves Prayers on screen, not a blank one', (
    tester,
  ) async {
    await startApp(tester, using: _liveLikeServices());
    expect(services.prayers.refreshOnTabChange, isTrue, reason: 'This must exercise live mode.');

    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Healing for my 6-year-old daughter');
    expect(find.text('Your request'), findsOneWidget);

    await tapKey(tester, 'cancel-request-m1');
    await tapKey(tester, 'confirm-cancel-request');
    // Long enough for the History refresh the store awaits after announcing the cancellation.
    await settle(tester, const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    _expectAppStillOnScreen(tester);
    // Back on Prayers, which cancelling moves to History, and off the request screen.
    expect(find.text('Your request'), findsNothing);
    expect(find.text('Prayer history'), findsOneWidget);
    expect(services.prayers.myRequests.map((r) => r.id), isNot(contains('m1')));
  });

  testWidgets('cancelling from Home against the live API returns to Home, not a blank screen', (
    tester,
  ) async {
    await startApp(tester, using: _liveLikeServices());
    await goToRoute(tester, '/prayers/request/m1');
    expect(find.text('Your request'), findsOneWidget);

    await tapKey(tester, 'cancel-request-m1');
    await tapKey(tester, 'confirm-cancel-request');
    await settle(tester, const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    _expectAppStillOnScreen(tester);
    expect(find.text('Your request'), findsNothing);
  });
}
