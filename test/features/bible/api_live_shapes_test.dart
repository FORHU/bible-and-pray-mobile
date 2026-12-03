import 'dart:io';
import 'dart:ui' show TextDirection;

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/features/bible/api/api_bible_repository.dart';
import 'package:biblenprayer/features/bible/stores/bible_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Responses recorded from a running bible-and-pray-api (test/fixtures/api). The scripture routes
/// (`/versions`, `/books`, `/chapters`) answer with bare JSON; the others wrap it in `{message}`.
/// This test keeps the app honest about both.
class StaticTokens implements TokenAccess {
  @override
  String? get accessToken => 'access-1';

  @override
  Future<bool> refreshTokens() async => false;
}

String fixture(String name) => File('test/fixtures/api/$name.json').readAsStringSync();

ApiBibleRepository liveRepository() {
  final routes = {
    '/api/v1/bible/versions': 'versions',
    '/api/v1/bible/en-asv/progress': 'progress-en-asv',
    '/api/v1/bible/de-tkw/progress': 'progress-de-tkw',
    for (final v in ['arb-kehm', 'ny-tccl', 'cs-bkr', 'ee-oal', 'sr-Latn-srp1865', 'es-bes'])
      '/api/v1/bible/$v/progress': 'progress-$v',
    '/api/v1/bible/en-asv/books': 'books-en-asv',
    '/api/v1/bible/en-asv/books/psalms/chapters/23': 'psalms-23',
    '/api/v1/bible/en-asv/books/psalms/chapters/23/voice-overs': 'psalms-23-voice-overs',
    '/api/v1/bible/en-asv/books/genesis/chapters/1/voice-overs': 'genesis-1-voice-overs',
    '/api/v1/voice-overs/mine': null,
  };
  final client = ApiClient(
    MockClient((request) async {
      if (!routes.containsKey(request.url.path)) return http.Response('{"message":"Not found."}', 404);
      final name = routes[request.url.path];
      final body = name == null ? '{"message":{"limit":66,"used":0,"items":[]}}' : fixture(name);
      return http.Response(body, 200, headers: {'content-type': 'application/json; charset=utf-8'});
    }),
    baseUrl: 'http://localhost:3101/api',
  )..tokens = StaticTokens();
  return ApiBibleRepository(client);
}

void main() {
  test('reads the live scripture responses, which are not wrapped in {message}', () async {
    final repo = liveRepository();

    final editions = await repo.fetchEditions();
    final books = await repo.fetchBooks('en-asv');
    final votd = await repo.fetchVerseOfTheDay('en-asv');

    expect(editions.map((e) => e.id), [
      'en-asv', 'arb-kehm', 'ny-tccl', 'cs-bkr', 'ee-oal', 'de-tkw', 'sr-Latn-srp1865', 'es-bes',
    ]);
    expect(editions.where((e) => e.textDirection == TextDirection.rtl).map((e) => e.id), ['arb-kehm']);
    expect(books, hasLength(66));
    expect(votd.verse.reference, 'Psalms 23:1');
    expect(votd.verse.text, 'Jehovah is my shepherd; I shall not want.');
  });

  test('reads the live voice-overs, which are wrapped', () async {
    final readings = await liveRepository().fetchReadings('en-asv', 'genesis', 1);
    expect(readings, isNotEmpty);
    expect(readings.values.first.audioUrl, startsWith('http://localhost:3101/api/v1/voice-overs/'));
  });

  test('the Bible store loads from the live responses', () async {
    final store = BibleStore(liveRepository());

    await store.load();

    expect(store.error, isNull);
    expect(store.language, 'English');
    expect(store.books.first.name, 'Genesis');
  });
}
