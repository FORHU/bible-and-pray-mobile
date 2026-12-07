import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_diagnostics.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('API HTTP diagnostics', () {
    test(
      'the voice request 404 is recorded without request or response data',
      () async {
        final diagnostics = ApiDiagnosticCollector();
        final client = ApiClient(
          MockClient((request) async {
            expect(request.method, 'POST');
            expect(request.url.path, '/api/v1/prayers/requests/voice');
            expect(
              request.headers['authorization'],
              'Bearer do-not-log-this-token',
            );
            expect(
              utf8.decode(request.bodyBytes),
              'private prayer audio bytes',
            );
            return http.Response(
              jsonEncode({'message': 'private prayer text from the server'}),
              404,
            );
          }),
          baseUrl: 'https://api.biblenpray.com/api',
          diagnostics: diagnostics,
        )..tokens = _Tokens();

        await expectLater(
          client.postBytes(
            '/v1/prayers/requests/voice?title=private+title&category=health&anonymous=false',
            utf8.encode('private prayer audio bytes'),
            contentType: 'audio/wav',
            auth: true,
          ),
          throwsA(isA<NotFound>()),
        );

        expect(diagnostics.entries, hasLength(1));
        final entry = diagnostics.entries.single;
        expect(entry.method, 'POST');
        expect(entry.url, contains('/api/v1/prayers/requests/voice'));
        expect(entry.url, isNot(contains('private')));
        expect(entry.statusCode, 404);
        expect(diagnostics.shareText, isNot(contains('do-not-log-this-token')));
        expect(diagnostics.shareText, isNot(contains('prayer audio bytes')));
        expect(
          diagnostics.shareText,
          isNot(contains('prayer text from the server')),
        );
      },
    );

    test('successful API responses are recorded', () async {
      final diagnostics = ApiDiagnosticCollector();
      final client = ApiClient(
        MockClient((_) async => http.Response('{"message":"ok"}', 200)),
        baseUrl: 'https://api.biblenpray.com/api',
        diagnostics: diagnostics,
      );

      expect(await client.get('/v1/ping'), 'ok');

      expect(diagnostics.entries.single.statusCode, 200);
      expect(diagnostics.entries.single.method, 'GET');
    });

    test('Logcat trace redacts path IDs, query values, and response content', () async {
      final messages = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) messages.add(message);
      };

      try {
        final client = ApiClient(
          MockClient(
            (_) async => http.Response(
              '{"message":"private prayer response"}',
              404,
            ),
          ),
          baseUrl: 'https://api.biblenpray.com/api',
        )..tokens = _Tokens();

        await expectLater(
          client.get(
            '/v1/prayers/requests/private-request-id?title=private+prayer',
            auth: true,
          ),
          throwsA(isA<NotFound>()),
        );

        expect(messages, hasLength(1));
        expect(messages.single, contains('API_HTTP_TRACE GET'));
        expect(messages.single, contains('/prayers/requests/%7Bredacted%7D'));
        expect(messages.single, contains('-> 404'));
        expect(messages.single, isNot(contains('private-request-id')));
        expect(messages.single, isNot(contains('private')));
        expect(messages.single, isNot(contains('do-not-log-this-token')));
      } finally {
        debugPrint = previousDebugPrint;
      }
    });
  }, skip: !kApiDiagnosticsEnabled);
}

class _Tokens implements TokenAccess {
  @override
  String? get accessToken => 'do-not-log-this-token';

  @override
  Future<bool> refreshTokens() async => false;
}
