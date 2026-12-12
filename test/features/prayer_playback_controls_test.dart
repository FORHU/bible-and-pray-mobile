import 'dart:async';

import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/components/prayer_voice_row.dart';
import 'package:biblenprayer/features/prayers/components/request_body.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/l10n/gen/app_localizations_en.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late _ControlledPlaybackEngine engine;

  setUp(() {
    engine = _ControlledPlaybackEngine();
    services = Services(
      authRepository: MockAuthRepository(),
      tokenStore: MemoryTokenStore(),
      bibleRepository: MockBibleRepository(latency: Duration.zero),
      libraryRepository: MockLibraryRepository(latency: Duration.zero),
      offlineLibrary: MemoryOfflineLibrary(),
      prayerRepository: MockPrayerRepository(latency: Duration.zero),
      circleRepository: MockCircleRepository(latency: Duration.zero),
      pointsRepository: MockPointsRepository(latency: Duration.zero),
      playback: engine,
      newRecorder: SimulatedRecorder.new,
    );
  });

  testWidgets('Prayer response control toggles Play and Stop immediately', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_responseRow('response-1', 'Hannah')));

    expect(find.bySemanticsLabel('Play prayer from Hannah'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();

    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Stop prayer from Hannah'));
    await tester.pump();

    expect(engine.stopCount, greaterThan(1));
    expect(find.bySemanticsLabel('Play prayer from Hannah'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsNothing);
  });

  testWidgets('natural completion returns a Prayer response control to Play', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_responseRow('response-1', 'Hannah')));

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsOneWidget);

    engine.finishCurrent();
    await tester.pump();
    await tester.pump();

    expect(find.bySemanticsLabel('Play prayer from Hannah'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsNothing);
    expect(services.player.current, isNull);
  });

  testWidgets('starting another Prayer recording updates both controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            _responseRow('response-1', 'Hannah'),
            _responseRow('response-2', 'Joshua'),
          ],
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Play prayer from Joshua'));
    await tester.pump();

    expect(find.bySemanticsLabel('Play prayer from Hannah'), findsOneWidget);
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsNothing);
    expect(find.bySemanticsLabel('Stop prayer from Joshua'), findsOneWidget);
  });

  testWidgets('the original request recording also toggles and stops', (
    tester,
  ) async {
    const request = PrayerRequest(
      id: 'request-1',
      title: 'Please pray for healing',
      author: 'Hannah',
      place: 'Davao',
      hoursLeft: 12,
      prayedCount: 1,
      transcript: 'Please pray for healing.',
      voices: [],
      requestSeconds: 8,
      kind: RequestKind.voice,
      requestAudioUrl: 'https://audio.example/request.wav',
    );
    await tester.pumpWidget(_app(const RequestBody(request: request)));

    await tester.tap(find.bySemanticsLabel('Play their request'));
    await tester.pump();
    expect(find.bySemanticsLabel('Stop their request'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Stop their request'));
    await tester.pump();

    expect(find.bySemanticsLabel('Play their request'), findsOneWidget);
    expect(services.player.current, isNull);
  });

  testWidgets('a request with a real author name shows a possessive prayer title', (
    tester,
  ) async {
    const request = PrayerRequest(
      id: 'request-2',
      title: 'Please pray for healing',
      author: 'Hannah',
      place: 'Davao',
      hoursLeft: 12,
      prayedCount: 1,
      transcript: 'Please pray for healing.',
      voices: [],
      requestSeconds: 8,
      kind: RequestKind.voice,
      requestAudioUrl: 'https://audio.example/request-2.wav',
    );
    await tester.pumpWidget(_app(const RequestBody(request: request)));

    expect(find.text("Hannah's prayer"), findsOneWidget);
    expect(find.text('Your request'), findsNothing);
    expect(find.text('Their request'), findsNothing);
  });

  testWidgets('your own request with a real name also shows the possessive title, not "Your request"', (
    tester,
  ) async {
    const request = PrayerRequest(
      id: 'request-3',
      title: 'Please pray for healing',
      author: 'Robert',
      place: 'Davao',
      hoursLeft: 12,
      prayedCount: 1,
      transcript: 'Please pray for healing.',
      voices: [],
      requestSeconds: 8,
      kind: RequestKind.voice,
      requestAudioUrl: 'https://audio.example/request-3.wav',
      isMine: true,
    );
    await tester.pumpWidget(_app(const RequestBody(request: request)));

    expect(find.text("Robert's prayer"), findsOneWidget);
    expect(find.text('Your request'), findsNothing);
  });

  testWidgets('an anonymous request keeps the generic label, not "Anonymous\'s prayer"', (
    tester,
  ) async {
    const request = PrayerRequest(
      id: 'request-4',
      title: 'Please pray for healing',
      author: 'Anonymous',
      place: 'Davao',
      hoursLeft: 12,
      prayedCount: 1,
      transcript: 'Please pray for healing.',
      voices: [],
      requestSeconds: 8,
      kind: RequestKind.voice,
      requestAudioUrl: 'https://audio.example/request-4.wav',
    );
    await tester.pumpWidget(_app(const RequestBody(request: request)));

    expect(find.text('Their request'), findsOneWidget);
    expect(find.text("Anonymous's prayer"), findsNothing);
  });

  testWidgets('a request with no name on file keeps the generic label, not "A prayer partner\'s prayer"', (
    tester,
  ) async {
    const request = PrayerRequest(
      id: 'request-5',
      title: 'Please pray for healing',
      author: 'A prayer partner',
      place: 'Davao',
      hoursLeft: 12,
      prayedCount: 1,
      transcript: 'Please pray for healing.',
      voices: [],
      requestSeconds: 8,
      kind: RequestKind.voice,
      requestAudioUrl: 'https://audio.example/request-5.wav',
    );
    await tester.pumpWidget(_app(const RequestBody(request: request)));

    expect(find.text('Their request'), findsOneWidget);
    expect(find.text("A prayer partner's prayer"), findsNothing);
  });

  test('requesterPrayerLabel uses a genuine possessive form in every supported language', () {
    expect(requesterPrayerLabel('en', 'Maria'), "Maria's prayer");
    expect(requesterPrayerLabel('es', 'Maria'), 'La oración de Maria');
    expect(requesterPrayerLabel('tl', 'Maria'), 'Panalangin ni Maria');
    expect(requesterPrayerLabel('ja', 'Maria'), 'Mariaさんの祈り');
    expect(requesterPrayerLabel('ko', 'Maria'), 'Maria의 기도');
  });

  test('requesterLabelFor falls back to the generic label only when no real name is known', () {
    final l10n = AppLocalizationsEn();
    const named = PrayerRequest(
      id: 'r',
      title: 't',
      author: 'Maria',
      place: '',
      hoursLeft: 1,
      prayedCount: 0,
      transcript: 't',
      voices: [],
      requestSeconds: 0,
    );
    const anonymous = PrayerRequest(
      id: 'r',
      title: 't',
      author: 'Anonymous',
      place: '',
      hoursLeft: 1,
      prayedCount: 0,
      transcript: 't',
      voices: [],
      requestSeconds: 0,
    );
    const noNameOnFile = PrayerRequest(
      id: 'r',
      title: 't',
      author: 'A prayer partner',
      place: '',
      hoursLeft: 1,
      prayedCount: 0,
      transcript: 't',
      voices: [],
      requestSeconds: 0,
      isMine: true,
    );
    expect(requesterLabelFor(l10n, 'en', named), "Maria's prayer");
    expect(requesterLabelFor(l10n, 'en', anonymous), 'Their request');
    expect(requesterLabelFor(l10n, 'en', noNameOnFile), 'Your request');
  });

  testWidgets('playback errors and disposed rows do not leave a stale Stop', (
    tester,
  ) async {
    engine.failNext = true;
    await tester.pumpWidget(_app(_responseRow('response-1', 'Hannah')));

    await tester.tap(find.bySemanticsLabel('Play prayer from Hannah'));
    await tester.pump();

    expect(services.player.isPlaying('response-1'), isFalse);
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsNothing);
    expect(find.bySemanticsLabel('Retry prayer from Hannah'), findsOneWidget);

    engine.failNext = false;
    await tester.tap(find.bySemanticsLabel('Retry prayer from Hannah'));
    await tester.pump();
    expect(find.bySemanticsLabel('Stop prayer from Hannah'), findsOneWidget);

    await tester.pumpWidget(_app(const SizedBox.shrink()));
    engine.finishCurrent();
    await tester.pump();

    expect(services.player.current, isNull);
  });
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

Widget _responseRow(String key, String name) => PrayerVoiceRow(
  voice: VoicePrayer(
    personId: key,
    name: name,
    seconds: 8,
    transcript: 'A prayer for healing.',
    audioUrl: 'https://audio.example/$key.wav',
  ),
  playKey: key,
  requestTitle: 'Healing',
  waveSeed: key.length,
);

class _ControlledPlaybackEngine implements PlaybackEngine {
  final played = <PlaybackItem>[];
  Completer<void>? _current;
  int stopCount = 0;
  bool failNext = false;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    played.add(item);
    onStarted?.call();
    if (failNext) {
      failNext = false;
      return Future<void>.error(StateError('Playback failed'));
    }
    final completion = _current = Completer<void>();
    return completion.future;
  }

  void finishCurrent() {
    final completion = _current;
    _current = null;
    if (completion != null && !completion.isCompleted) completion.complete();
  }

  @override
  void stop() {
    stopCount++;
    finishCurrent();
  }

  @override
  void pause() {}

  @override
  void resume() {}
}
