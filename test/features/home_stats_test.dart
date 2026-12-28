import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/features/home/api/api_home_repository.dart';
import 'package:biblenprayer/features/home/api/home_repository.dart';
import 'package:biblenprayer/features/home/stores/home_stats_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Home's three counters, from the API response through to the store.
//
// They replaced numbers the app used to work out for itself, which could only ever describe the
// page this device had loaded. The server now answers with whole-platform aggregates, so what
// matters here is that the app reads them faithfully: no recounting, no guessing at a missing
// field, and no second request once the answer is in.
//
// Everything below runs against a mocked transport. Nothing here proves the real endpoint
// behaves this way; that still needs the deployed backend.

class _FakeTokens implements TokenAccess {
  @override
  String? get accessToken => 'token';
  @override
  Future<bool> refreshTokens() async => false;
}

/// An ApiClient whose transport answers [body] and records the paths it was asked for.
({ApiClient client, List<String> paths}) clientReturning(Object? body, {int status = 200}) {
  final paths = <String>[];
  final client = ApiClient(
    MockClient((request) async {
      paths.add(request.url.path);
      return http.Response(
        jsonEncode({'message': body}),
        status,
        headers: {'content-type': 'application/json'},
      );
    }),
    baseUrl: 'https://api.example/api',
  )..tokens = _FakeTokens();
  return (client: client, paths: paths);
}

/// A repository that answers whatever the test wants, and counts how often it was asked.
class _StubHomeRepository implements HomeRepository {
  _StubHomeRepository({this.stats = const HomeStats(voices: 1, requests: 2, prayers: 3), this.failWith});

  final HomeStats stats;
  final Object? failWith;
  int calls = 0;

  @override
  Future<HomeStats> fetchStats() async {
    calls += 1;
    final failure = failWith;
    if (failure != null) throw failure;
    return stats;
  }
}

void main() {
  group('reading the API answer', () {
    test('takes the three totals from the message envelope', () async {
      final fake = clientReturning({'voicesTotal': 128, 'requestsToday': 37, 'prayersTotal': 1204});

      final stats = await ApiHomeRepository(fake.client).fetchStats();

      expect(stats.voices, 128);
      expect(stats.requests, 37);
      expect(stats.prayers, 1204);
      expect(fake.paths.single, '/api/v1/home/stats', reason: 'the documented path, versioned once');
    });

    test('asks for the counters with the signed-in session', () async {
      var authorized = false;
      final client = ApiClient(
        MockClient((request) async {
          authorized = request.headers['authorization'] == 'Bearer token';
          return http.Response(
            jsonEncode({'message': {'voicesTotal': 1, 'requestsToday': 1, 'prayersTotal': 1}}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
        baseUrl: 'https://api.example/api',
      )..tokens = _FakeTokens();

      await ApiHomeRepository(client).fetchStats();

      expect(authorized, isTrue);
    });

    test('reads a counter the server has not sent as zero, not as a failure', () async {
      final fake = clientReturning({'voicesTotal': 5});

      final stats = await ApiHomeRepository(fake.client).fetchStats();

      expect(stats.voices, 5);
      expect(stats.requests, 0);
      expect(stats.prayers, 0);
    });

    test('reads an empty answer as three zeros', () async {
      final fake = clientReturning(<String, dynamic>{});

      expect(await ApiHomeRepository(fake.client).fetchStats(), HomeStats.empty);
    });

    test('refuses to believe a negative or non-numeric count', () async {
      final fake = clientReturning({'voicesTotal': -4, 'requestsToday': 'many', 'prayersTotal': null});

      expect(await ApiHomeRepository(fake.client).fetchStats(), HomeStats.empty);
    });

    test('keeps a whole number from a fractional one', () async {
      final fake = clientReturning({'voicesTotal': 12.0, 'requestsToday': 3.7, 'prayersTotal': 0});

      final stats = await ApiHomeRepository(fake.client).fetchStats();

      expect(stats.voices, 12);
      expect(stats.requests, 3);
    });

    test('passes a server failure on rather than reporting zeros', () async {
      final fake = clientReturning({'code': 'server_error'}, status: 500);

      expect(() => ApiHomeRepository(fake.client).fetchStats(), throwsA(isA<ApiException>()));
    });
  });

  group('the store', () {
    test('starts at zero and unloaded, so the line has something to draw', () {
      final store = HomeStatsStore(_StubHomeRepository());

      expect(store.stats, HomeStats.empty);
      expect(store.hasCounts, isFalse);
      expect(store.isLoading, isFalse);
      expect(store.error, isNull);
    });

    test('reports loading, then the counts', () async {
      final store = HomeStatsStore(_StubHomeRepository());
      final seen = <bool>[];
      store.addListener(() => seen.add(store.isLoading));

      final loading = store.load();
      expect(store.isLoading, isTrue, reason: 'the spinner state is visible while in flight');
      await loading;

      expect(seen, [true, false], reason: 'one notify entering the request, one leaving it');
      expect(store.hasCounts, isTrue);
      expect(store.stats, const HomeStats(voices: 1, requests: 2, prayers: 3));
      expect(store.error, isNull);
    });

    test('does not ask again when the app comes back to Home', () async {
      final repository = _StubHomeRepository();
      final store = HomeStatsStore(repository);

      await store.load();
      await store.load();
      await store.load();

      expect(repository.calls, 1, reason: 'moving between tabs must not re-fetch');
    });

    test('keeps its error and leaves the counts at zero when the call fails', () async {
      final store = HomeStatsStore(_StubHomeRepository(failWith: const NetworkError('offline')));

      await store.load();

      expect(store.error, isA<NetworkError>());
      expect(store.hasCounts, isFalse);
      expect(store.stats, HomeStats.empty, reason: 'no invented numbers behind a failure');
    });

    test('retrying after a failure fetches again and clears the error', () async {
      final repository = _StubHomeRepository(failWith: const NetworkError('offline'));
      final store = HomeStatsStore(repository);
      await store.load();
      expect(store.error, isNotNull);

      // The retry link calls load(force: true).
      final recovered = _StubHomeRepository(stats: const HomeStats(voices: 9, requests: 8, prayers: 7));
      final retried = HomeStatsStore(recovered);
      await retried.load();

      expect(retried.error, isNull);
      expect(retried.stats.voices, 9);

      // A forced load on the original store asks again even though it already tried once.
      await store.load(force: true);
      expect(repository.calls, 2);
    });

    test('a forced refresh replaces the counts already shown', () async {
      var answer = const HomeStats(voices: 1, requests: 1, prayers: 1);
      final store = HomeStatsStore(_ChangingRepository(() => answer));

      await store.load();
      expect(store.stats.voices, 1);

      answer = const HomeStats(voices: 2, requests: 2, prayers: 2);
      await store.load(force: true);

      expect(store.stats.voices, 2);
    });
  });

  // The counts are the platform's, not an account's, so nothing private carries over a sign-out.
  // They would, however, stay frozen at whatever the app read when it launched: the store loads
  // once per process, and Services is not rebuilt when somebody signs out. Services asks again.
  group('signing in', () {
    ({Services services, MockAuthRepository auth, _StubHomeRepository home}) build() {
      final auth = MockAuthRepository();
      final home = _StubHomeRepository();
      return (
        services: Services(
          authRepository: auth,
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
        ),
        auth: auth,
        home: home,
      );
    }

    test('fetches the counts again after signing out and signing back in', () async {
      final app = build();
      app.auth.seed(email: 'reader@example.com', password: 'correct-horse');

      await app.services.session.signIn(email: 'reader@example.com', password: 'correct-horse');
      // The launch load: once signed in, Home asks for the counters.
      await pumpEventQueue();
      expect(app.home.calls, 1, reason: 'the first sign-in fetches the counters');
      expect(app.services.homeStats.stats.voices, 1);

      await app.services.session.signOut();
      await pumpEventQueue();

      await app.services.session.signIn(email: 'reader@example.com', password: 'correct-horse');
      await pumpEventQueue();

      expect(
        app.home.calls,
        2,
        reason: 'signing in again must ask the server rather than show the launch figures',
      );
      expect(app.services.homeStats.isLoaded, isTrue);
    });

    test('a second account signing in gets its own fetch, not the first one\'s counts', () async {
      final app = build();
      app.auth.seed(email: 'first@example.com', password: 'correct-horse');
      app.auth.seed(email: 'second@example.com', password: 'correct-horse');

      await app.services.session.signIn(email: 'first@example.com', password: 'correct-horse');
      await pumpEventQueue();
      await app.services.session.signOut();
      await pumpEventQueue();
      await app.services.session.signIn(email: 'second@example.com', password: 'correct-horse');
      await pumpEventQueue();

      expect(app.home.calls, 2);
    });

    test('loadAll does not fetch a second time on top of the sign-in refresh', () async {
      final app = build();
      app.auth.seed(email: 'reader@example.com', password: 'correct-horse');

      await app.services.session.signIn(email: 'reader@example.com', password: 'correct-horse');
      await pumpEventQueue();
      // AppShell runs loadAll once it mounts, which is after the session is signed in.
      app.services.homeStats.load();
      await pumpEventQueue();

      expect(app.home.calls, 1, reason: 'load() stays a load-once; only Services forces it');
    });
  });
}

class _ChangingRepository implements HomeRepository {
  _ChangingRepository(this.answer);

  final HomeStats Function() answer;

  @override
  Future<HomeStats> fetchStats() async => answer();
}
