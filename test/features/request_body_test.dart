import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/api_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/components/request_body.dart';
import 'package:biblenprayer/features/prayers/components/prayer_voice_row.dart';
import 'package:biblenprayer/shared/components/voice.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUp(() {
    services = Services.mock(latency: Duration.zero);
  });

  testWidgets(
    'live voice request without audio shows unavailable state and no player',
    (tester) async {
      services = _livePrayerServices();
      const request = PrayerRequest(
        id: 'expired-request',
        title: 'Please pray for healing',
        author: 'Anonymous',
        place: 'Davao',
        hoursLeft: 0,
        prayedCount: 12,
        transcript: 'Please pray for healing.',
        voices: [],
        requestSeconds: 18,
        kind: RequestKind.voice,
        requestAudioUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: RequestBody(request: request)),
        ),
      );

      expect(
        find.text('Request recording unavailable or expired'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Play their request'), findsNothing);
      expect(find.byType(VoiceRow), findsNothing);
    },
  );

  testWidgets(
    'a request with both written text and a voice recording shows both, independently',
    (tester) async {
      const request = PrayerRequest(
        id: 'combined-request',
        title: 'Please pray for healing',
        author: 'Anonymous',
        place: 'Davao',
        hoursLeft: 10,
        prayedCount: 3,
        transcript: 'She has surgery on Monday.',
        text: 'She has surgery on Monday.',
        voices: [],
        requestSeconds: 18,
        kind: RequestKind.voice,
        requestAudioUrl: 'https://cdn.example.test/request-audio.wav',
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: RequestBody(request: request)),
        ),
      );

      expect(find.text('She has surgery on Monday.'), findsOneWidget);
      expect(find.byType(VoiceRow), findsOneWidget);
    },
  );

  testWidgets(
    'a voice-only request shows no written text block',
    (tester) async {
      const request = PrayerRequest(
        id: 'voice-only-request',
        title: 'Please pray for healing',
        author: 'Anonymous',
        place: 'Davao',
        hoursLeft: 10,
        prayedCount: 3,
        transcript: 'Please pray for healing',
        voices: [],
        requestSeconds: 18,
        kind: RequestKind.voice,
        requestAudioUrl: 'https://cdn.example.test/request-audio.wav',
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: RequestBody(request: request)),
        ),
      );

      expect(find.byType(VoiceRow), findsOneWidget);
      expect(find.textContaining('Written request'), findsNothing);
    },
  );

  testWidgets(
    'mock voice request without audio keeps its demonstration player',
    (tester) async {
      const request = PrayerRequest(
        id: 'mock-request',
        title: 'Example prayer request',
        author: 'Anonymous',
        place: 'Davao',
        hoursLeft: 18,
        prayedCount: 2,
        transcript: 'Please pray.',
        voices: [],
        requestSeconds: 18,
        kind: RequestKind.voice,
        requestAudioUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: RequestBody(request: request)),
        ),
      );

      expect(find.bySemanticsLabel('Play their request'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Play their request'));
      await tester.pump();
      expect(services.player.current?.item.label, 'Example prayer request');
      services.player.stop();
    },
  );

  testWidgets(
    'live Prayer response without audio is unavailable and cannot start playback',
    (tester) async {
      final engine = _RecordingPlaybackEngine();
      services = _livePrayerServices(playback: engine);
      var heard = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PrayerVoiceRow(
              voice: const VoicePrayer(
                personId: 'unknown',
                name: 'Hannah',
                seconds: 12,
                transcript: 'A prayer for healing.',
              ),
              playKey: 'response-no-audio',
              requestTitle: 'Healing',
              waveSeed: 1,
              onStarted: () => heard = true,
            ),
          ),
        ),
      );

      expect(
        find.text('Prayer recording unavailable or expired'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Play prayer from Hannah'), findsNothing);
      expect(engine.items, isEmpty);
      expect(heard, isFalse);
    },
  );

  testWidgets('live Prayer response with audio keeps authenticated playback', (
    tester,
  ) async {
    final engine = _RecordingPlaybackEngine();
    services = _livePrayerServices(playback: engine);
    var heard = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PrayerVoiceRow(
            voice: const VoicePrayer(
              personId: 'unknown',
              name: 'Hannah',
              seconds: 12,
              transcript: 'A prayer for healing.',
              audioUrl:
                  'https://audio.example/api/v1/prayers/responses/1/audio',
            ),
            playKey: 'response-with-audio',
            requestTitle: 'Healing',
            waveSeed: 1,
            onStarted: () => heard = true,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();

    expect(engine.items, hasLength(1));
    expect(engine.items.single.requiresAuthentication, isTrue);
    expect(
      engine.items.single.url,
      'https://audio.example/api/v1/prayers/responses/1/audio',
    );
    expect(heard, isTrue);
  });

  testWidgets('an API responder ID cannot inherit a bundled sample name', (
    tester,
  ) async {
    services = _livePrayerServices();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PrayerVoiceRow(
            voice: const VoicePrayer(
              personId: 'p0',
              seconds: 12,
              transcript: 'A prayer for healing.',
            ),
            playKey: 'unknown-api-person',
            requestTitle: 'Healing',
            waveSeed: 1,
          ),
        ),
      ),
    );

    expect(find.text('Prayer from Prayer partner'), findsOneWidget);
    expect(find.text('Prayer from Maria Santos'), findsNothing);
  });

  testWidgets('mock Prayer response without audio keeps simulated playback', (
    tester,
  ) async {
    var heard = false;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PrayerVoiceRow(
            voice: const VoicePrayer(
              personId: 'unknown',
              name: 'Hannah',
              seconds: 12,
              transcript: 'A prayer for healing.',
            ),
            playKey: 'mock-response-no-audio',
            requestTitle: 'Healing',
            waveSeed: 1,
            onStarted: () => heard = true,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();

    expect(services.player.current?.item.url, isNull);
    expect(heard, isTrue);
    services.player.stop();
  });

  testWidgets(
    'failed Prayer response playback does not invoke the heard callback',
    (tester) async {
      services = _livePrayerServices(
        playback: _RecordingPlaybackEngine(fail: true),
      );
      var heard = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PrayerVoiceRow(
              voice: const VoicePrayer(
                personId: 'unknown',
                name: 'Hannah',
                seconds: 12,
                transcript: 'A prayer for healing.',
                audioUrl:
                    'https://audio.example/api/v1/prayers/responses/1/audio',
              ),
              playKey: 'response-fails',
              requestTitle: 'Healing',
              waveSeed: 1,
              onStarted: () => heard = true,
            ),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
      await tester.pump();

      expect(heard, isFalse);
      expect(services.player.hasError('response-fails'), isTrue);
    },
  );
}

Services _livePrayerServices({PlaybackEngine? playback}) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: ApiPrayerRepository(
    ApiClient(
      MockClient((_) async => http.Response('{}', 500)),
      baseUrl: 'https://api.example',
    ),
  ),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: playback ?? SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

class _RecordingPlaybackEngine implements PlaybackEngine {
  _RecordingPlaybackEngine({this.fail = false});

  final bool fail;
  final List<PlaybackItem> items = [];

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) async {
    items.add(item);
    if (fail) throw StateError('Playback failed');
    onStarted?.call();
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void stop() {}
}
