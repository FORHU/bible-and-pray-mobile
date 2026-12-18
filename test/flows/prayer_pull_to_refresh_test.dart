import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/api/prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('pulling the Prayer Wall down shows a request posted meanwhile', (tester) async {
    final repository = _WallWithLateRequest();
    await startApp(tester, using: _services(repository));
    await tapKey(tester, 'nav-prayers');
    expect(find.text('Brand new request'), findsNothing);
    expect(find.byType(RefreshIndicator), findsOneWidget);

    repository.posted = true;
    await tester.fling(find.byType(RefreshIndicator), const Offset(0, 400), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    expect(find.text('Brand new request'), findsOneWidget);
  });
}

Services _services(MockPrayerRepository prayers) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: prayers,
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

/// The example wall, plus one request someone else posts once [posted] is set.
class _WallWithLateRequest extends MockPrayerRepository {
  _WallWithLateRequest() : super(latency: Duration.zero);

  bool posted = false;

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final page = await super.fetchWall(filters);
    if (!posted || filters.page != 1) return page;
    return PrayerWallPage(
      items: [
        PrayerRequest(
          id: 'brand-new',
          title: 'Brand new request',
          author: 'Requester',
          place: 'Davao',
          hoursLeft: 24,
          prayedCount: 0,
          transcript: 'Please pray.',
          voices: const [],
          requestSeconds: 0,
          kind: RequestKind.text,
          createdAt: DateTime.now().add(const Duration(days: 1)),
        ),
        ...page.items,
      ],
      categories: page.categories,
      total: page.total + 1,
      page: page.page,
      pageSize: page.pageSize,
    );
  }
}
