import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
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
      expect((source as UrlSource).url, 'https://audio.example/public/test.wav');
      expect(requested, isFalse);
    });

    test('fetches authenticated audio bytes with the current bearer token', () async {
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
    });

    test('retries expired audio credentials after a successful token refresh', () async {
      final requests = <http.Request>[];
      final tokens = _TestTokens(accessToken: 'expired-token');
      final api = ApiClient(
        MockClient((request) async {
          requests.add(request);
          if (request.headers['authorization'] == 'Bearer expired-token') {
            return http.Response(
              jsonEncode({'message': 'Session expired', 'code': 'unauthorized'}),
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
    });

    test('reports an expired session when refreshing audio credentials fails', () async {
      var requestCount = 0;
      final tokens = _TestTokens(accessToken: 'expired-token', refreshResult: false);
      final api = ApiClient(
        MockClient((_) async {
          requestCount++;
          return http.Response(
            jsonEncode({'message': 'Session expired', 'code': 'unauthorized'}),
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
    });

    test('times out while waiting for authenticated audio response headers', () async {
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
    });

    test('uses the overall deadline and cancels a stalled response body', () async {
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
      expect(requestTimer.elapsed, lessThan(const Duration(milliseconds: 1000)));
      await bodyController.close();
    });
  });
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
