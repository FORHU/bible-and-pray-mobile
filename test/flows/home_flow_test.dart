import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/progress.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// A Prayer Wall that answers the way the live backend does today: there are no /v1/prayers routes,
/// so every call is a 404. This is what made the hybrid demo show nothing but an error on Home.
class _PrayerWallMissing extends MockPrayerRepository {
  _PrayerWallMissing() : super(latency: Duration.zero);

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async =>
      throw const NotFound('Not found.');
}

/// A Bible whose church race is unavailable, as ApiBibleRepository.fetchChurchRace now reports.
class _BibleWithoutChurchRace extends MockBibleRepository {
  _BibleWithoutChurchRace() : super(latency: Duration.zero);

  @override
  Future<List<ChurchStanding>> fetchChurchRace() async => const [];
}

/// The example app with one repository swapped. Not Services.mock, which takes no Prayer or Bible
/// override, and deliberately not isMockMode: these tests are about the live/demo composition.
Services homeServices({PrayerRepository? prayers, MockBibleRepository? bible}) {
  return Services(
    authRepository: MockAuthRepository(latency: Duration.zero),
    tokenStore: MemoryTokenStore(),
    bibleRepository: bible ?? MockBibleRepository(latency: Duration.zero),
    libraryRepository: MockLibraryRepository(
      latency: Duration.zero,
      bible: MockBibleRepository(latency: Duration.zero),
    ),
    offlineLibrary: MemoryOfflineLibrary(),
    prayerRepository: prayers ?? MockPrayerRepository(latency: Duration.zero),
    circleRepository: MockCircleRepository(latency: Duration.zero),
    pointsRepository: MockPointsRepository(latency: Duration.zero),
    playback: SimulatedPlaybackEngine(),
    newRecorder: SimulatedRecorder.new,
  );
}

void main() {
  group('Home when a store it needs cannot load', () {
    testWidgets('a 404 from the Prayer Wall replaces the whole screen', (
      tester,
    ) async {
      await startApp(
        tester,
        using: homeServices(prayers: _PrayerWallMissing()),
      );

      // Home asks for the prayers store (see JourneySection), so StoreGate is right to report the
      // failure rather than draw a half-empty dashboard. This is the error the Chrome demo hit.
      expect(find.text('Could not load this screen'), findsOneWidget);
      expect(find.text('Read a verse'), findsNothing);
    });

    testWidgets('a Prayer Wall that answers lets Home render', (tester) async {
      await startApp(tester, using: homeServices());

      expect(find.text('Could not load this screen'), findsNothing);
      expect(find.text('Read a verse'), findsOneWidget);
    });
  });

  group('the church race on Home', () {
    testWidgets(
      'leaves itself out when there is none to show, without failing Home',
      (tester) async {
        await startApp(
          tester,
          using: homeServices(bible: _BibleWithoutChurchRace()),
        );

        // An empty race is "unavailable", not an error: the card goes, the rest of Home stays.
        expect(find.text('Church race'), findsNothing);
        expect(find.text('Could not load this screen'), findsNothing);
        expect(find.text('Read a verse'), findsOneWidget);
        expect(find.text('Language race'), findsOneWidget);
      },
    );

    testWidgets('still appears in mock mode, with its example standings', (
      tester,
    ) async {
      await startApp(tester, using: Services.mock(latency: Duration.zero));

      expect(find.text('Church race'), findsOneWidget);
      expect(find.text('Onnuri Church, Seoul'), findsOneWidget);
    });
  });
}
