import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/features/library/api/api_library_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class StaticTokens implements TokenAccess {
  @override
  String? get accessToken => 'access-1';

  @override
  Future<bool> refreshTokens() async => false;
}

void main() {
  late List<http.Request> sent;
  late ApiLibraryRepository repo;

  void serve(Map<String, Object? Function(http.Request)> routes) {
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request);
        final route = routes['${request.method} ${request.url.path.replaceFirst('/api', '')}${request.url.hasQuery ? '?${request.url.query}' : ''}'];
        if (route == null) return http.Response(jsonEncode({'message': 'Not found.'}), 404);
        return http.Response.bytes(utf8.encode(jsonEncode({'message': route(request)})), 200);
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = StaticTokens();
    repo = ApiLibraryRepository(client);
  }

  setUp(() => sent = []);

  test('downloads the book bundle for a translation', () async {
    serve({
      'GET /v1/store/books/ruth/download?version=de-tkw': (_) => {
        'format': 'biblenprayer.book.v1',
        'translation': {'id': 'de-tkw', 'abbreviation': 'TKW'},
        'book': {'id': 'ruth', 'name': 'Ruth', 'order': 8, 'chapters': 1},
        'chapters': [
          {
            'chapter': 1,
            'verses': [
              {'verse': 1, 'text': 'Zur Zeit, als die Richter richteten.'},
            ],
          },
        ],
      },
    });

    final book = await repo.download('ruth', 'de-tkw');

    expect(book.version, 'de-tkw');
    expect(book.chapter(1)!.verses.single.text, 'Zur Zeit, als die Richter richteten.');
  });
}
