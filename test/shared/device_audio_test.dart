import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/device_audio.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('microphone level', () {
    test('silence is flat, a loud voice is full height', () {
      expect(levelFromDbfs(-160), 0);
      expect(levelFromDbfs(-50), 0);
      expect(levelFromDbfs(-25), closeTo(.5, .001));
      expect(levelFromDbfs(0), 1);
      expect(levelFromDbfs(6), 1);
    });
  });

  group('what to play', () {
    const base = PlaybackItem(
      key: 'k',
      label: 'Genesis 1:1',
      subtitle: '',
      text: 'In the beginning',
    );

    test('a streamed voice-over plays from its URL', () {
      const item = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        url: 'https://api.example/api/v1/voice-overs/1/audio',
      );
      expect(audioSourceOf(item, web: false), (
        AudioSourceKind.url,
        'https://api.example/api/v1/voice-overs/1/audio',
      ));
    });

    test('your take plays from its file on a phone and from its blob URL on the web', () {
      const phone = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        localPath: '/data/tmp/verse.wav',
      );
      const web = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        localPath: 'blob:http://localhost/123',
      );
      expect(audioSourceOf(phone, web: false), (
        AudioSourceKind.file,
        '/data/tmp/verse.wav',
      ));
      expect(audioSourceOf(web, web: true), (
        AudioSourceKind.url,
        'blob:http://localhost/123',
      ));
    });

    test('example recordings without audio are simulated', () {
      expect(audioSourceOf(base, web: false), isNull);
    });
  });

  group('URL audio source', () {
    test('public audio remains streamed directly from its URL', () async {
      var requested = false;
      final api = ApiClient(
        MockClient((_) async {
          requested = true;
          return http.Response('', 500);
        }),
        baseUrl: 'https://audio.example/api',
      );

      final source = await audioSourceForUrl(
        'https://audio.example/public/test.wav',
        apiClient: api,
      );

      expect(source, isA<UrlSource>());
      expect(
        (source as UrlSource).url,
        'https://audio.example/public/test.wav',
      );
      expect(requested, isFalse);
    });

    test(
      'fetches authenticated audio bytes with the current bearer token',
      () async {
        late http.Request sent;
        final tokens = _TestTokens(accessToken: 'current-token');
        final api = ApiClient(
          MockClient((request) async {
            sent = request;
            return http.Response.bytes(
              [1, 2, 3],
              200,
              headers: {'content-type': 'audio/wav'},
            );
          }),
          baseUrl: 'https://audio.example/api',
        )..tokens = tokens;

        final source = await audioSourceForUrl(
          'https://audio.example/api/v1/prayers/responses/1/audio',
          requiresAuthentication: true,
          apiClient: api,
        );

        expect(sent.method, 'GET');
        expect(sent.url.path, '/api/v1/prayers/responses/1/audio');
        expect(sent.headers['authorization'], 'Bearer current-token');
        expect(source, isA<BytesSource>());
        expect((source as BytesSource).bytes, [1, 2, 3]);
        expect(source.mimeType, 'audio/wav');
        expect(tokens.refreshCount, 0);
      },
    );

    test('rejects empty or non-audio successful responses', () async {
      final api = ApiClient(
        MockClient(
          (_) async =>
              http.Response('', 200, headers: {'content-type': 'audio/wav'}),
        ),
        baseUrl: 'https://audio.example/api',
      )..tokens = _TestTokens(accessToken: 'token');

      await expectLater(
        audioSourceForUrl(
          'https://audio.example/api/v1/voice-overs/1/audio',
          requiresAuthentication: true,
          apiClient: api,
        ),
        throwsA(isA<FormatException>()),
      );

      final jsonApi = ApiClient(
        MockClient(
          (_) async => http.Response(
            '{"message":"not audio"}',
            200,
            headers: {'content-type': 'application/json'},
          ),
        ),
        baseUrl: 'https://audio.example/api',
      )..tokens = _TestTokens(accessToken: 'token');
      await expectLater(
        audioSourceForUrl(
          'https://audio.example/api/v1/voice-overs/1/audio',
          requiresAuthentication: true,
          apiClient: jsonApi,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'retries expired audio credentials after a successful token refresh',
      () async {
        final requests = <http.Request>[];
        final tokens = _TestTokens(accessToken: 'expired-token');
        final api = ApiClient(
          MockClient((request) async {
            requests.add(request);
            if (request.headers['authorization'] == 'Bearer expired-token') {
              return http.Response(
                jsonEncode({
                  'message': 'Session expired',
                  'code': 'unauthorized',
                }),
                401,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response.bytes(
              [4, 5, 6],
              200,
              headers: {'content-type': 'audio/wav'},
            );
          }),
          baseUrl: 'https://audio.example/api',
        )..tokens = tokens;

        final source = await audioSourceForUrl(
          'https://audio.example/api/v1/prayers/responses/1/audio',
          requiresAuthentication: true,
          apiClient: api,
        );

        expect(requests, hasLength(2));
        expect(requests.map((request) => request.headers['authorization']), [
          'Bearer expired-token',
          'Bearer refreshed-token',
        ]);
        expect(tokens.refreshCount, 1);
        expect(source, isA<BytesSource>());
        expect((source as BytesSource).bytes, [4, 5, 6]);
      },
    );

    test(
      'reports an expired session when refreshing audio credentials fails',
      () async {
        var requestCount = 0;
        final tokens = _TestTokens(
          accessToken: 'expired-token',
          refreshResult: false,
        );
        final api = ApiClient(
          MockClient((_) async {
            requestCount++;
            return http.Response(
              jsonEncode({
                'message': 'Session expired',
                'code': 'unauthorized',
              }),
              401,
              headers: {'content-type': 'application/json'},
            );
          }),
          baseUrl: 'https://audio.example/api',
        )..tokens = tokens;

        await expectLater(
          audioSourceForUrl(
            'https://audio.example/api/v1/prayers/responses/1/audio',
            requiresAuthentication: true,
            apiClient: api,
          ),
          throwsA(isA<Unauthorized>()),
        );
        expect(requestCount, 1);
        expect(tokens.refreshCount, 1);
      },
    );

    test(
      'times out while waiting for authenticated audio response headers',
      () async {
        final tokens = _TestTokens(accessToken: 'current-token');
        final api = ApiClient(
          MockClient((_) => Completer<http.Response>().future),
          baseUrl: 'https://audio.example/api',
        )..tokens = tokens;

        await expectLater(
          audioSourceForUrl(
            'https://audio.example/api/v1/prayers/responses/1/audio',
            requiresAuthentication: true,
            apiClient: api,
            timeout: const Duration(milliseconds: 10),
          ),
          throwsA(isA<NetworkError>()),
        );
      },
    );

    test(
      'uses the overall deadline and cancels a stalled response body',
      () async {
        var bodyCancelled = false;
        final bodyController = StreamController<List<int>>(
          onCancel: () => bodyCancelled = true,
        );
        final bodyTimer = Stopwatch();
        final api = ApiClient(
          MockClient.streaming((_, _) async {
            await Future<void>.delayed(const Duration(milliseconds: 500));
            bodyTimer.start();
            return http.StreamedResponse(bodyController.stream, 200);
          }),
          baseUrl: 'https://audio.example/api',
        )..tokens = _TestTokens(accessToken: 'current-token');
        final requestTimer = Stopwatch()..start();

        await expectLater(
          audioSourceForUrl(
            'https://audio.example/api/v1/prayers/responses/1/audio',
            requiresAuthentication: true,
            apiClient: api,
            timeout: const Duration(milliseconds: 800),
          ),
          throwsA(isA<NetworkError>()),
        );

        expect(bodyCancelled, isTrue);
        expect(bodyTimer.elapsed, lessThan(const Duration(milliseconds: 500)));
        expect(
          requestTimer.elapsed,
          lessThan(const Duration(milliseconds: 1000)),
        );
        await bodyController.close();
      },
    );
  });

  group('bundled asset audio', () {
    const sample = PlaybackItem(
      key: 'k',
      label: 'Prayer from Maria Santos',
      subtitle: 'Healing',
      text: 'Heavenly Father',
      assetPath: 'audio/sample-prayer.wav',
    );

    test('an example with a bundled clip plays from the asset, on a phone and on the web', () {
      expect(audioSourceOf(sample, web: false), (
        AudioSourceKind.asset,
        'audio/sample-prayer.wav',
      ));
      expect(audioSourceOf(sample, web: true), (
        AudioSourceKind.asset,
        'audio/sample-prayer.wav',
      ));
    });

    test('a real recording still wins over a bundled clip', () {
      // The asset is a last resort. Adding one to example data must not shadow API or device audio.
      const streamed = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        url: 'https://api.example/api/v1/prayers/responses/1/audio',
        assetPath: 'audio/sample-prayer.wav',
      );
      expect(audioSourceOf(streamed, web: true), (
        AudioSourceKind.url,
        'https://api.example/api/v1/prayers/responses/1/audio',
      ));

      const take = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        localPath: '/data/tmp/verse.wav',
        assetPath: 'audio/sample-prayer.wav',
      );
      expect(audioSourceOf(take, web: false), (
        AudioSourceKind.file,
        '/data/tmp/verse.wav',
      ));
    });

    test('an empty asset path is simulated rather than played', () {
      const empty = PlaybackItem(
        key: 'k',
        label: 'l',
        subtitle: '',
        text: 't',
        assetPath: '',
      );
      expect(audioSourceOf(empty, web: false), isNull);
    });

    test('the sample prayer is a real WAV file, bundled and declared in pubspec.yaml', () {
      const path = MockPrayerRepository.samplePrayerAsset;
      // audioplayers resolves an AssetSource against its own 'assets/' prefix, so the stored path
      // leaves that folder out and the bundled file sits at assets/<path>.
      expect(AssetSource(path).path, path);

      final file = File('assets/$path');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'assets/$path is not in the repository',
      );
      final head = file.readAsBytesSync().sublist(0, 12);
      expect(
        utf8.decode(head.sublist(0, 4)),
        'RIFF',
        reason: 'not a RIFF container',
      );
      expect(
        utf8.decode(head.sublist(8, 12)),
        'WAVE',
        reason: 'not WAVE audio',
      );
      expect(
        file.lengthSync(),
        greaterThan(44),
        reason: 'a header with no audio in it',
      );

      expect(File('pubspec.yaml').readAsStringSync(), contains('assets/$path'));
    });

    test('example prayers keep both paths: one is audible, the rest stay simulated', () async {
      final wall = await MockPrayerRepository(latency: Duration.zero)
          .fetchWall(const PrayerWallFilters());
      final voices = [for (final request in wall.items) ...request.voices];

      expect(voices, isNotEmpty);
      expect(
        voices.where((v) => v.audioAsset != null),
        isNotEmpty,
        reason: 'no example prayer would be audible',
      );
      expect(
        voices.where((v) => v.audioAsset == null),
        isNotEmpty,
        reason: 'the simulated path is meant to stay in use',
      );
      // Every clip points at the one bundled file, and its caption is what the clip says.
      for (final voice in voices.where((v) => v.audioAsset != null)) {
        expect(voice.audioAsset, MockPrayerRepository.samplePrayerAsset);
        expect(voice.transcript, MockPrayerRepository.samplePrayerTranscript);
      }
    });
  });

  group('the device engine', () {
    // testWidgets, not test: DevicePlaybackEngine opens an audioplayers channel that only a widget
    // test's binding absorbs. Nothing in this test reaches the player, which is the point.
    testWidgets(
      'an item with no audio plays on the simulated fallback, and stop ends it',
      (tester) async {
        final fallback = _CountingEngine();
        final engine = DevicePlaybackEngine(fallback: fallback);
        const silent = PlaybackItem(
          key: 'k',
          label: 'l',
          subtitle: '',
          text: 't',
        );

        var started = false;
        final playing = engine.play(silent, onStarted: () => started = true);

        expect(fallback.played.single.key, 'k');
        expect(started, isTrue);

        engine.stop();
        await playing; // completes rather than leaving the queue hanging
        expect(fallback.stopped, greaterThanOrEqualTo(1));
      },
    );

    testWidgets(
      'a play() superseded while resolving its URL does not call the player afterwards',
      (tester) async {
        const slow = PlaybackItem(
          key: 'slow',
          label: 'l',
          subtitle: '',
          text: 't',
          url: 'https://audio.example/api/v1/voice-overs/1/audio',
          requiresAuthentication: true,
        );
        const silent = PlaybackItem(
          key: 'silent',
          label: 'l',
          subtitle: '',
          text: 't',
        );

        var slowStarted = false;
        var silentStarted = false;
        late List<PlaybackItem> played;
        // The ApiClient's overall-deadline machinery (Future.timeout, StreamIterator) needs real
        // Timers, which a widget test's fake clock never fires on its own, so this whole exchange
        // runs in real time. A Completer awaited from here must also be created here: one made in
        // the surrounding fake-time zone never notifies its listener while runAsync is running.
        await tester.runAsync(() async {
          final fallback = _CountingEngine();
          played = fallback.played;
          final fetchGate = Completer<http.Response>();
          final api = ApiClient(
            MockClient((_) => fetchGate.future),
            baseUrl: 'https://audio.example/api',
          )..tokens = _TestTokens(accessToken: 'token');
          final engine = DevicePlaybackEngine(
            fallback: fallback,
            apiClient: api,
          );

          final firstPlay = engine.play(
            slow,
            onStarted: () => slowStarted = true,
          );
          // Let the first call reach its still-pending authenticated fetch before superseding it.
          await Future<void>.delayed(Duration.zero);

          engine.play(silent, onStarted: () => silentStarted = true);

          // The first item's fetch finally resolves, long after it was superseded. Before the
          // fix, the orphaned continuation would go on to call the real player, hijacking the
          // playback started above.
          fetchGate.complete(
            http.Response.bytes(
              [1, 2, 3],
              200,
              headers: {'content-type': 'audio/wav'},
            ),
          );
          await firstPlay;

          engine.stop();
        });

        expect(silentStarted, isTrue);
        expect(played.single.key, 'silent');
        expect(
          slowStarted,
          isFalse,
          reason: 'a superseded play() must not start after a newer one has',
        );
      },
    );

    testWidgets(
      'pause and resume on a simulated item delegate to the fallback engine',
      (tester) async {
        final fallback = _CountingEngine();
        final engine = DevicePlaybackEngine(fallback: fallback);
        const silent = PlaybackItem(
          key: 'k',
          label: 'l',
          subtitle: '',
          text: 't',
        );

        engine.play(silent);
        engine.pause();
        expect(fallback.paused, 1);
        engine.resume();
        expect(fallback.resumed, 1);

        engine.stop();
      },
    );
  });
}

/// A stand-in fallback engine that records what it was asked to do.
class _CountingEngine implements PlaybackEngine {
  final played = <PlaybackItem>[];
  int stopped = 0;
  int paused = 0;
  int resumed = 0;
  Completer<void>? _done;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    played.add(item);
    onStarted?.call();
    return (_done = Completer<void>()).future;
  }

  @override
  void pause() => paused++;

  @override
  void resume() => resumed++;

  @override
  void stop() {
    stopped++;
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
  }
}

class _TestTokens implements TokenAccess {
  _TestTokens({required this.accessToken, this.refreshResult = true});

  @override
  String? accessToken;
  final bool refreshResult;
  int refreshCount = 0;

  @override
  Future<bool> refreshTokens() async {
    refreshCount++;
    if (refreshResult) accessToken = 'refreshed-token';
    return refreshResult;
  }
}
