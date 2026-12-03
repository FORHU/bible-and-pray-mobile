import 'dart:async';
import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response reply(int status, Object? body) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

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

void main() {
  test('unwraps the message envelope and joins the base URL and path', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return reply(200, {'message': {'hello': 'world'}});
      }),
      baseUrl: 'http://api.test/api/',
    );

    final result = await client.get('/v1/ping');

    expect(seen.url.toString(), 'http://api.test/api/v1/ping');
    expect(seen.method, 'GET');
    expect(result, {'hello': 'world'});
  });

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

  test('maps error statuses to exceptions carrying the server message', () async {
    Future<Object?> call(int status) => ApiClient(
      MockClient((_) async => reply(status, {'message': 'nope $status'})),
      baseUrl: 'http://api.test/api',
    ).get('/x');

    await expectLater(call(400), throwsA(isA<BadRequest>().having((e) => e.message, 'message', 'nope 400')));
    await expectLater(call(401), throwsA(isA<Unauthorized>()));
    await expectLater(call(404), throwsA(isA<NotFound>()));
    await expectLater(call(409), throwsA(isA<Conflict>()));
    await expectLater(call(500), throwsA(isA<ServerError>()));
    await expectLater(call(503), throwsA(isA<ServerError>()));
  });

  test('a body that is not JSON still maps by status', () async {
    final client = ApiClient(MockClient((_) async => http.Response('<html>', 502)), baseUrl: 'http://api.test');
    await expectLater(client.get('/x'), throwsA(isA<ServerError>().having((e) => e.message, 'message', 'HTTP 502')));
  });

  test('connection failures become NetworkError', () async {
    final client = ApiClient(
      MockClient((_) async => throw http.ClientException('Connection refused')),
      baseUrl: 'http://api.test',
    );
    await expectLater(client.get('/x'), throwsA(isA<NetworkError>()));
  });

  test('a server that never answers becomes NetworkError after the timeout', () async {
    final client = ApiClient(
      MockClient((_) => Completer<http.Response>().future),
      baseUrl: 'http://api.test',
      timeout: const Duration(milliseconds: 20),
    );
    await expectLater(client.get('/x'), throwsA(isA<NetworkError>()));
  });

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
      MockClient((_) async => reply(401, {'message': 'Authorization token expired'})),
      baseUrl: 'http://api.test',
    )..tokens = tokens;

    await expectLater(client.get('/me', auth: true), throwsA(isA<Unauthorized>()));
    expect(tokens.refreshes, 1);
  });

  test('a 401 on an unauthenticated call does not refresh', () async {
    final tokens = FakeTokens('old', refreshTo: 'new');
    final client = ApiClient(
      MockClient((_) async => reply(401, {'message': 'Invalid email or password.'})),
      baseUrl: 'http://api.test',
    )..tokens = tokens;

    await expectLater(client.post('/login', body: {}), throwsA(isA<Unauthorized>()));
    expect(tokens.refreshes, 0);
  });
}
