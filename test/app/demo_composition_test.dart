import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/bible/api/api_bible_repository.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/home/api/api_home_repository.dart';
import 'package:biblenprayer/features/home/api/mock_home_repository.dart';
import 'package:biblenprayer/features/prayers/api/api_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

/// The hybrid browser demo: real accounts and Bible, example Prayer data. The backend has no
/// /v1/prayers routes, so in plain live mode every Prayer call answers 404 and the Prayer store
/// fails, which also takes Home down with it (see test/flows/home_flow_test.dart).
void main() {
  late ApiClient client;

  setUp(() {
    client = ApiClient(http.Client(), baseUrl: 'http://localhost:3001/api');
  });

  group('the Prayer repository the mode selects', () {
    test('live mode uses the API', () {
      expect(selectPrayerRepository(demo: false, client: client), isA<ApiPrayerRepository>());
    });

    test('hybrid demo mode uses the example data', () {
      expect(selectPrayerRepository(demo: true, client: client), isA<MockPrayerRepository>());
    });
  });

  test('the demo switch is off unless --dart-define turns it on', () {
    // Tests run without the define, so the app keeps shipping behaviour by default.
    expect(kHybridDemo, isFalse);
  });

  // These build the API-backed app, whose DevicePlaybackEngine opens an audioplayers channel. That
  // channel has no implementation under `flutter test`, and only a widget test's binding absorbs
  // the resulting plugin error, which is why these are testWidgets and not plain tests. The same
  // reason Services.live() is exercised from testWidgets in test/flows/welcome_flow_test.dart.
  group('Services.demo', () {
    testWidgets('is not mock mode, so the example and staff sign-in shortcut stays hidden', (
      tester,
    ) async {
      // welcome_view.dart gates signInAsExample() on isMockMode. If demo mode set it, tapping a
      // social button would sign in as the example reader instead of using the real backend.
      expect(Services.demo().isMockMode, isFalse);
      expect(Services.live().isMockMode, isFalse);
      expect(Services.mock().isMockMode, isTrue);
    });

    testWidgets('swaps Prayer for example data and leaves live mode alone', (tester) async {
      // simulatesMissingRequestAudio is true only on the mock Prayer repository.
      expect(Services.demo().prayers.simulatesMissingRequestAudio, isTrue);
      expect(Services.live().prayers.simulatesMissingRequestAudio, isFalse);
    });

    testWidgets('keeps the example Prayer history and its actions available', (tester) async {
      final demo = Services.demo();
      expect(demo.prayers.supportsHistory, isTrue);
      expect(demo.prayers.supportsHistoryActions, isTrue);
    });

    testWidgets('keeps Home\'s counts on the real API, so the totals are the platform\'s own', (
      tester,
    ) async {
      // "Happening today" shows whole-platform aggregates. Example figures there would read as
      // real ones, so only Services.mock() may use them.
      expect(Services.live().homeStats.repository, isA<ApiHomeRepository>());
      expect(Services.demo().homeStats.repository, isA<ApiHomeRepository>());
      expect(Services.mock().homeStats.repository, isA<MockHomeRepository>());
    });

    testWidgets('keeps the Bible on the real API, so scripture is not example data', (
      tester,
    ) async {
      // The one substitution is Prayer. The Bible still reads from ApiConfig.baseUrl, which is the
      // whole point of the hybrid demo: real chapters from PostgreSQL, not MockBibleData.
      expect(Services.demo().bible.repository, isA<ApiBibleRepository>());
      expect(Services.live().bible.repository, isA<ApiBibleRepository>());
      expect(Services.mock().bible.repository, isA<MockBibleRepository>());
    });
  });
}
