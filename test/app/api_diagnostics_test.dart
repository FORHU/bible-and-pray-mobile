import 'package:biblenprayer/app/api/api_diagnostics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiDiagnosticCollector', () {
    test('records successful and failed responses with safe URLs', () {
      final diagnostics = ApiDiagnosticCollector();

      diagnostics.recordResponse(
        method: 'POST',
        url: 'https://api.biblenpray.com/api/v1/prayers/requests/voice?title=private+prayer&category=health&anonymous=false',
        statusCode: 404,
        error: 'HTTP response',
      );
      diagnostics.recordResponse(
        method: 'GET',
        url: 'https://api.biblenpray.com/api/v1/prayers/requests?page=2',
        statusCode: 200,
      );

      expect(diagnostics.entries, hasLength(2));
      expect(diagnostics.entries.first.method, 'POST');
      expect(
        diagnostics.entries.first.url,
        'https://api.biblenpray.com/api/v1/prayers/requests/voice?title=%3Credacted%3E&category=%3Credacted%3E&anonymous=%3Credacted%3E',
      );
      expect(diagnostics.entries.first.statusCode, 404);
      expect(diagnostics.entries.first.error, 'HTTP response');
      expect(diagnostics.entries.last.statusCode, 200);
      expect(diagnostics.shareText, contains('POST'));
      expect(diagnostics.shareText, contains('-> 404'));
      expect(diagnostics.shareText, contains('-> 200'));
      expect(diagnostics.shareText, isNot(contains('private')));
      expect(diagnostics.shareText, isNot(contains('health')));
    });

    test('redacts identity-bearing path segments and signed upload URLs', () {
      final diagnostics = ApiDiagnosticCollector();

      diagnostics.recordResponse(
        method: 'GET',
        url: 'https://api.biblenpray.com/api/v1/users/person@example.com/profile',
        statusCode: 200,
      );
      diagnostics.recordResponse(
        method: 'PUT',
        url: 'https://storage.example.com/bucket/private.wav?X-Amz-Credential=secret&X-Amz-Signature=signed',
        statusCode: 200,
      );

      expect(diagnostics.entries.first.url, contains('%7Bredacted%7D'));
      expect(diagnostics.entries.last.url, 'external upload URL redacted');
      expect(diagnostics.shareText, isNot(contains('person@example.com')));
      expect(diagnostics.shareText, isNot(contains('secret')));
      expect(diagnostics.shareText, isNot(contains('signed')));
      expect(diagnostics.shareText, isNot(contains('private.wav')));
    });

    test('retains only the most recent 100 entries', () {
      final diagnostics = ApiDiagnosticCollector();

      for (var request = 0; request < 105; request++) {
        diagnostics.recordResponse(
          method: 'GET',
          url: 'https://api.example.test/v1/ping',
          statusCode: request,
        );
      }

      expect(diagnostics.entries, hasLength(100));
      expect(diagnostics.entries.first.statusCode, 5);
      expect(diagnostics.entries.last.statusCode, 104);
    });

    test('clears captured history', () {
      final diagnostics = ApiDiagnosticCollector()
        ..recordResponse(
          method: 'GET',
          url: 'https://api.example.test/v1/ping',
          statusCode: 200,
        );

      diagnostics.clear();

      expect(diagnostics.entries, isEmpty);
      expect(diagnostics.shareText, isEmpty);
    });

    test('keeps only allowlisted error categories', () {
      final diagnostics = ApiDiagnosticCollector()
        ..recordFailure(
          method: 'POST',
          url: 'https://api.example.test/api/v1/prayers/requests/voice',
          error: 'Private server message and personal prayer text',
        );

      expect(diagnostics.entries.single.statusCode, isNull);
      expect(diagnostics.entries.single.error, 'Request failed');
      expect(diagnostics.shareText, isNot(contains('Private server message')));
      expect(diagnostics.shareText, isNot(contains('personal prayer text')));
    });
  });
}
