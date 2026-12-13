import 'dart:async';
import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/auth/api/api_auth_repository.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response reply(int status, Object? body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

class FakeTokens implements TokenAccess {
  FakeTokens(this.accessToken, {this.refreshTo});

  @override
  String? accessToken;

  /// The token a refresh hands out, or null when the refresh fails.
  final String? refreshTo;
  int refreshes = 0;

  @override
  Future<bool> refreshTokens() async {
    refreshes++;
    if (refreshTo == null) return false;
    accessToken = refreshTo;
    return true;
  }
}

class _RefreshingTokens extends FakeTokens {
  _RefreshingTokens(this.client) : super('expired');
  final ApiClient client;

  @override
  Future<bool> refreshTokens() async {
    await ApiAuthRepository(client).refresh('refresh-token');
    return true;
  }
}

void main() {
  test(
    'resolves API paths and leaves absolute signed audio URLs unchanged',
    () {
      final client = ApiClient(
        MockClient((_) async => reply(200, const {})),
        baseUrl: 'https://api.example.test/api',
      );

      expect(
        client.resolve('/v1/voice-overs/1/audio'),
        'https://api.example.test/api/v1/voice-overs/1/audio',
      );
      expect(
        client.resolve('https://storage.example.test/take.wav?signature=abc'),
        'https://storage.example.test/take.wav?signature=abc',
      );
      expect(
        client.isApiUrl('https://api.example.test/api/v1/voice-overs/1/audio'),
        isTrue,
      );
      expect(
        client.isApiUrl('https://storage.example.test/take.wav?signature=abc'),
        isFalse,
      );
    },
  );

  test(
    'unwraps the message envelope and joins the base URL and path',
    () async {
      late http.Request seen;
      final client = ApiClient(
        MockClient((request) async {
          seen = request;
          return reply(200, {
            'message': {'hello': 'world'},
          });
        }),
        baseUrl: 'http://api.test/api/',
      );

      final result = await client.get('/v1/ping');

      expect(seen.url.toString(), 'http://api.test/api/v1/ping');
      expect(seen.method, 'GET');
      expect(result, {'hello': 'world'});
    },
  );

  test('posts JSON bodies', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return reply(201, {'message': 'ok'});
      }),
      baseUrl: 'http://api.test/api',
    );

    final result = await client.post('/v1/things', body: {'a': 1});

    expect(seen.method, 'POST');
    expect(seen.headers['content-type'], startsWith('application/json'));
    expect(jsonDecode(seen.body), {'a': 1});
    expect(result, 'ok');
  });

  test('PATCHes JSON bodies', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return reply(200, {'message': 'ok'});
      }),
      baseUrl: 'http://api.test/api',
    );

    final result = await client.patch('/v1/things/1', body: {'a': 1});

    expect(seen.method, 'PATCH');
    expect(jsonDecode(seen.body), {'a': 1});
    expect(result, 'ok');
  });

  test(
    'maps error statuses to exceptions carrying the server message',
    () async {
      Future<Object?> call(int status) => ApiClient(
        MockClient((_) async => reply(status, {'message': 'nope $status'})),
        baseUrl: 'http://api.test/api',
      ).get('/x');

      await expectLater(
        call(400),
        throwsA(
          isA<BadRequest>().having((e) => e.message, 'message', 'nope 400'),
        ),
      );
      await expectLater(call(401), throwsA(isA<Unauthorized>()));
      await expectLater(call(404), throwsA(isA<NotFound>()));
      await expectLater(call(409), throwsA(isA<Conflict>()));
      await expectLater(call(500), throwsA(isA<ServerError>()));
      await expectLater(call(503), throwsA(isA<ServerError>()));
    },
  );

  test('a body that is not JSON still maps by status', () async {
    final client = ApiClient(
      MockClient((_) async => http.Response('<html>', 502)),
      baseUrl: 'http://api.test',
    );
    await expectLater(
      client.get('/x'),
      throwsA(
        isA<ServerError>().having((e) => e.message, 'message', 'HTTP 502'),
      ),
    );
  });

  for (final duringRefresh in [false, true]) {
    test(
      'prayer Send propagates 429 with duringRefresh=$duringRefresh',
      () async {
        final paths = <String>[];
        final client = ApiClient(
          MockClient((request) async {
            paths.add(request.url.path);
            if (duringRefresh && paths.length == 1) return reply(401, {});
            return http.Response(
              'Too many requests',
              429,
              headers: {'Retry-After': '30'},
            );
          }),
          baseUrl: 'https://api.test',
        );
        client.tokens = _RefreshingTokens(client);
        final now = DateTime.utc(2026, 12, 8);
        await withClock(Clock.fixed(now), () async {
          await expectLater(
            client.postBytes(
              '/prayer',
              [1],
              contentType: 'audio/wav',
              auth: true,
            ),
            throwsA(
              isA<RateLimited>().having(
                (e) => e.retryAt,
                'deadline',
                now.add(const Duration(seconds: 30)),
              ),
            ),
          );
        });
        expect(paths, ['/prayer', if (duringRefresh) '/v1/auth/refresh']);
      },
    );
  }

  test('429 handles HTTP-date, malformed and absent retry headers', () async {
    for (final header in ['Tue, 08 Dec 2026 12:00:00 GMT', 'soon', null]) {
      final client = ApiClient(
        MockClient(
          (_) async => http.Response(
            '{"message":"Wait","code":"rate_limited"}',
            429,
            headers: {'retry-after': ?header},
          ),
        ),
        baseUrl: 'https://api.test',
      );
      await expectLater(
        client.get('/x'),
        throwsA(
          isA<RateLimited>()
              .having((e) => e.message, 'message', 'Wait')
              .having((e) => e.code, 'code', 'rate_limited')
              .having(
                (e) => e.retryAt,
                'deadline',
                header == null || header == 'soon'
                    ? null
                    : DateTime.utc(2026, 12, 8, 12),
              ),
        ),
      );
    }
  });

  test('connection failures become NetworkError', () async {
    final client = ApiClient(
      MockClient((_) async => throw http.ClientException('Connection refused')),
      baseUrl: 'http://api.test',
    );
    await expectLater(client.get('/x'), throwsA(isA<NetworkError>()));
  });

  test(
    'a server that never answers becomes NetworkError after the timeout',
    () async {
      final client = ApiClient(
        MockClient((_) => Completer<http.Response>().future),
        baseUrl: 'http://api.test',
        timeout: const Duration(milliseconds: 20),
      );
      await expectLater(client.get('/x'), throwsA(isA<NetworkError>()));
    },
  );

  test('authenticated calls send the Bearer token; others do not', () async {
    final headers = <Map<String, String>>[];
    final client = ApiClient(
      MockClient((request) async {
        headers.add(request.headers);
        return reply(200, {'message': null});
      }),
      baseUrl: 'http://api.test',
    )..tokens = FakeTokens('abc');

    await client.get('/me', auth: true);
    await client.get('/open');

    expect(headers[0]['authorization'], 'Bearer abc');
    expect(headers[1].containsKey('authorization'), isFalse);
  });

  test('a 401 on an authenticated call refreshes once and retries with the new token', () async {
    final sent = <String?>[];
    final tokens = FakeTokens('old', refreshTo: 'new');
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request.headers['authorization']);
        return request.headers['authorization'] == 'Bearer new'
            ? reply(200, {'message': 'fresh'})
            : reply(401, {'message': 'Authorization token expired'});
      }),
      baseUrl: 'http://api.test',
    )..tokens = tokens;

    expect(await client.get('/me', auth: true), 'fresh');
    expect(sent, ['Bearer old', 'Bearer new']);
    expect(tokens.refreshes, 1);
  });

  test('when the refresh fails the 401 surfaces as Unauthorized', () async {
    final tokens = FakeTokens('old');
    final client = ApiClient(
      MockClient(
        (_) async => reply(401, {'message': 'Authorization token expired'}),
      ),
      baseUrl: 'http://api.test',
    )..tokens = tokens;

    await expectLater(
      client.get('/me', auth: true),
      throwsA(isA<Unauthorized>()),
    );
    expect(tokens.refreshes, 1);
  });

  test('a 401 on an unauthenticated call does not refresh', () async {
    final tokens = FakeTokens('old', refreshTo: 'new');
    final client = ApiClient(
      MockClient(
        (_) async => reply(401, {'message': 'Invalid email or password.'}),
      ),
      baseUrl: 'http://api.test',
    )..tokens = tokens;

    await expectLater(
      client.post('/login', body: {}),
      throwsA(isA<Unauthorized>()),
    );
    expect(tokens.refreshes, 0);
  });

  test('keeps the error code the server sends with a broken rule', () async {
    final client = ApiClient(
      MockClient(
        (_) async => reply(409, {
          'message': 'You have already contributed a voice-over for this book.',
          'code': 'book_limit',
        }),
      ),
      baseUrl: 'http://api.test/api',
    );

    await expectLater(
      client.get('/x'),
      throwsA(
        isA<Conflict>()
            .having((e) => e.code, 'code', 'book_limit')
            .having((e) => e.message, 'message', contains('this book')),
      ),
    );
  });

  test('maps 403 to Forbidden', () async {
    final client = ApiClient(
      MockClient(
        (_) async =>
            reply(403, {'message': 'Purchase this book to download it.'}),
      ),
      baseUrl: 'http://api.test/api',
    );
    await expectLater(client.get('/x'), throwsA(isA<Forbidden>()));
  });

  test('posts raw bytes with their content type, and sends them again after a refresh', () async {
    final seen = <http.Request>[];
    final tokens = FakeTokens('old', refreshTo: 'new');
    final client = ApiClient(
      MockClient((request) async {
        seen.add(request);
        return request.headers['authorization'] == 'Bearer old'
            ? reply(401, {'message': 'expired'})
            : reply(201, {
                'message': {'id': 'vo1'},
              });
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = tokens;

    final result = await client.postBytes(
      '/v1/upload',
      [1, 2, 3],
      contentType: 'audio/wav',
      auth: true,
    );

    expect(result, {'id': 'vo1'});
    expect(seen, hasLength(2));
    expect(seen.last.headers['content-type'], 'audio/wav');
    expect(seen.last.bodyBytes, [1, 2, 3]);
  });

  test('puts JSON bodies', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return reply(200, {'message': 'saved'});
      }),
      baseUrl: 'http://api.test/api',
    );

    expect(await client.put('/v1/price', body: {'amountCents': 99}), 'saved');
    expect(seen.method, 'PUT');
    expect(jsonDecode(seen.body), {'amountCents': 99});
  });

  test('deletes, with the token when asked', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return reply(200, {'message': 'gone'});
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = FakeTokens('access-1');

    expect(await client.delete('/v1/thing', auth: true), 'gone');
    expect(seen.method, 'DELETE');
    expect(seen.url.toString(), 'http://api.test/api/v1/thing');
    expect(seen.headers['authorization'], 'Bearer access-1');
  });

  test('downloads with progress and unwraps the message', () async {
    final body = utf8.encode(
      jsonEncode({
        'message': {'chapters': List.filled(50, 'verse text')},
      }),
    );
    final client = ApiClient(
      MockClient.streaming((request, _) async {
        final chunks = [
          for (var i = 0; i < body.length; i += 100)
            body.sublist(i, i + 100 > body.length ? body.length : i + 100),
        ];
        return http.StreamedResponse(
          Stream.fromIterable(chunks),
          200,
          contentLength: body.length,
        );
      }),
      baseUrl: 'http://api.test/api',
    );
    final progress = <double>[];

    final result = await client.download('/v1/book', onProgress: progress.add);

    expect((result as Map)['chapters'], hasLength(50));
    expect(progress.length, greaterThan(2));
    expect(progress.last, 1.0);
    expect(progress, orderedEquals([...progress]..sort()));
  });
}
