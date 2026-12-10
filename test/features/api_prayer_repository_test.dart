import 'dart:convert';
import 'dart:typed_data';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/features/prayers/api/api_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/api/prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Tokens implements TokenAccess {
  @override
  String? get accessToken => 'demo-token';

  @override
  Future<bool> refreshTokens() async => false;
}

void main() {
  test(
    'History is paginated and expired rounds do not expose playable audio',
    () async {
      final now = DateTime.now().toUtc();
      final activeStart = now
          .subtract(const Duration(minutes: 10))
          .toIso8601String();
      final activeExpiry = now.add(const Duration(hours: 23)).toIso8601String();
      final expiredStart = now
          .subtract(const Duration(days: 2))
          .toIso8601String();
      final expiredExpiry = now
          .subtract(const Duration(days: 1))
          .toIso8601String();
      final calls = <http.Request>[];
      final client = ApiClient(
        MockClient((request) async {
          calls.add(request);
          final page = int.parse(request.url.queryParameters['page']!);
          final item = _historyItem(
            id: 'request-$page',
            roundId: 'round-$page',
            roundNumber: page,
            status: page == 1 ? 'active' : 'expired',
            startedAt: page == 1 ? activeStart : expiredStart,
            expiresAt: page == 1 ? activeExpiry : expiredExpiry,
            audioUrl: '/v1/prayers/audio/$page',
          );
          return http.Response(
            jsonEncode({
              'message': {
                'items': [item],
                'total': 2,
                'page': page,
                'pageSize': 1,
              },
            }),
            200,
          );
        }),
        baseUrl: 'https://example.test',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);

      final firstPage = await repository.fetchHistoryPage(page: 1, pageSize: 1);
      final secondPage = await repository.fetchHistoryPage(
        page: 2,
        pageSize: 1,
      );
      final history = [...firstPage.items, ...secondPage.items];

      expect(repository.supportsHistory, isTrue);
      expect(repository.supportsHistoryActions, isTrue);
      expect(calls.map((call) => call.url.path), [
        '/v1/prayers/history',
        '/v1/prayers/history',
      ]);
      expect(calls.map((call) => call.url.queryParameters), [
        {'page': '1', 'pageSize': '1'},
        {'page': '2', 'pageSize': '1'},
      ]);
      expect(calls.first.headers['authorization'], 'Bearer demo-token');
      expect(history.first.rounds.single.roundNumber, 1);
      expect(history.first.rounds.single.status, PrayerRoundStatus.active);
      expect(history.first.hasActiveRound, isTrue);
      expect(
        history.first.rounds.single.prayers.single.audioUrl,
        'https://example.test/v1/prayers/audio/1',
      );
      expect(history.last.rounds.single.status, PrayerRoundStatus.expired);
      expect(history.last.hasActiveRound, isFalse);
      expect(history.last.rounds.single.prayers.single.name, 'Mia');
      expect(history.last.rounds.single.prayers.single.audioUrl, isNull);
      expect(history.last.rounds.single.canPlayAudio, isFalse);
    },
  );

  test(
    'History parses a cancelled round without throwing, and keeps its audio accessible by time',
    () async {
      final now = DateTime.now().toUtc();
      final startedAt = now.subtract(const Duration(hours: 2)).toIso8601String();
      final expiresAt = now.add(const Duration(hours: 22)).toIso8601String();
      final client = ApiClient(
        MockClient((request) async {
          final item = _historyItem(
            id: 'request-1',
            roundId: 'round-1',
            roundNumber: 1,
            status: 'cancelled',
            startedAt: startedAt,
            expiresAt: expiresAt,
            audioUrl: '/v1/prayers/audio/1',
          );
          return http.Response(
            jsonEncode({
              'message': {
                'items': [item],
                'total': 1,
                'page': 1,
                'pageSize': 1,
              },
            }),
            200,
          );
        }),
        baseUrl: 'https://example.test',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);

      final page = await repository.fetchHistoryPage(page: 1, pageSize: 1);

      expect(page.items.single.rounds.single.status, PrayerRoundStatus.cancelled);
      // Not purged by its own cancellation, same as any other non-expired round: the recording
      // remains reachable until its own natural deadline passes.
      expect(page.items.single.rounds.single.canPlayAudio, isTrue);
      expect(page.items.single.canPrayAgain, isFalse);
    },
  );

  test('Cancel request uses the approved PUT route', () async {
    final calls = <http.Request>[];
    final client = ApiClient(
      MockClient((request) async {
        calls.add(request);
        return http.Response(jsonEncode({'message': {'cancelled': true}}), 200);
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    await repository.cancelRequest('request-1');

    expect(calls.single.method, 'PUT');
    expect(calls.single.url.path, '/v1/prayers/requests/request-1/cancelled');
    expect(calls.single.headers['authorization'], 'Bearer demo-token');
  });

  test('My requests loads all owned pages and the full active round', () async {
    final calls = <http.Request>[];
    final client = ApiClient(
      MockClient((request) async {
        calls.add(request);
        final page = int.parse(request.url.queryParameters['page']!);
        final items = page == 1
            ? List.generate(50, (index) => _mineRequest(id: 'owned-$index'))
            : [_mineRequest(id: 'answered-request', status: 'answered')];
        return http.Response(
          jsonEncode({
            'message': {
              'items': items,
              'total': 51,
              'page': page,
              'pageSize': 50,
            },
          }),
          200,
        );
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    final mine = await repository.fetchMyRequests();

    expect(
      calls.every((call) => call.url.queryParameters['activeOnly'] == 'true'),
      isTrue,
    );
    expect(calls.map((call) => call.url.path), [
      '/v1/prayers/mine',
      '/v1/prayers/mine',
    ]);
    expect(calls.map((call) => call.url.queryParameters['page']), ['1', '2']);
    expect(
      calls.every((call) => call.url.queryParameters['pageSize'] == '50'),
      isTrue,
    );
    expect(
      calls.every(
        (call) => call.headers['authorization'] == 'Bearer demo-token',
      ),
      isTrue,
    );
    expect(mine, hasLength(50));
    expect(mine.first.id, 'owned-0');
    expect(mine.first.prayedCount, 4);
    expect(mine.first.voices, hasLength(4));
    expect(mine.first.newCount, 4);
    expect(mine.first.round, 3);
    expect(mine.first.roundId, 'owned-0-round-3');
    expect(mine.first.roundStartedAt, isNotNull);
    expect(mine.first.expiresAt, isNotNull);
    expect(
      mine.first.voices.first.audioUrl,
      'https://example.test/v1/prayers/responses/owned-0-prayer-0/audio',
    );
    expect(mine.first.voices.first.requiresAuthentication, isTrue);
  });

  test('Prayer response pages preserve contributor names, audio routes and total metadata', () async {
    final calls = <http.Request>[];
    final client = ApiClient(
      MockClient((request) async {
        calls.add(request);
        final page = int.parse(request.url.queryParameters['page']!);
        final pageSize = int.parse(request.url.queryParameters['pageSize']!);
        final start = (page - 1) * pageSize;
        final count = (125 - start).clamp(0, pageSize);
        return http.Response(
          jsonEncode({
            'message': {
              'items': [
                for (var i = start; i < start + count; i++)
                  {
                    'id': 'response-$i',
                    'requestId': 'request-1',
                    'roundId': 'round-1',
                    'contributor': {
                      'id': 'participant-$i',
                      'name': 'Contributor $i',
                    },
                    'responder': {'name': 'Contributor $i', 'location': 'Cebu'},
                    'durationMs': 12000,
                    'mimeType': 'audio/wav',
                    'createdAt': DateTime.utc(
                      2026,
                      12,
                      6,
                      12,
                      i,
                    ).toIso8601String(),
                    'audioExpiresAt': '2026-12-07T12:00:00.000Z',
                    'audioAvailable': true,
                    'audioUrl': '/v1/prayers/recordings/response-$i/audio',
                    'mine': false,
                    'transcript': null,
                  },
              ],
              'total': 125,
              'page': page,
              'pageSize': pageSize,
            },
          }),
          200,
        );
      }),
      baseUrl: 'https://example.test/api',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    final first = await repository.fetchPrayerResponses(
      requestId: 'request-1',
      roundId: 'round-1',
      page: 1,
      pageSize: 50,
    );
    final second = await repository.fetchPrayerResponses(
      requestId: 'request-1',
      roundId: 'round-1',
      page: 2,
      pageSize: 50,
    );
    final third = await repository.fetchPrayerResponses(
      requestId: 'request-1',
      roundId: 'round-1',
      page: 3,
      pageSize: 50,
    );
    final voices = [...first.items, ...second.items, ...third.items];

    expect(first.total, 125);
    expect(second.page, 2);
    expect(voices, hasLength(125));
    expect(voices.map((voice) => voice.personId).toSet(), hasLength(125));
    expect(voices.map((voice) => voice.personId), [
      for (var i = 0; i < 125; i++) 'response-$i',
    ]);
    expect(voices.map((voice) => voice.displayName), [
      for (var i = 0; i < 125; i++) 'Contributor $i',
    ]);
    expect(
      voices.first.audioUrl,
      'https://example.test/api/v1/prayers/recordings/response-0/audio',
    );
    expect(voices.first.requiresAuthentication, isTrue);
    expect(calls.map((call) => call.url.queryParameters['page']), [
      '1',
      '2',
      '3',
    ]);
    expect(
      calls.every((call) => call.url.queryParameters['pageSize'] == '50'),
      isTrue,
    );
    expect(
      calls.every(
        (call) => call.url.path == '/api/v1/prayers/requests/request-1/prayers',
      ),
      isTrue,
    );
    expect(
      calls.every(
        (call) => call.headers['authorization'] == 'Bearer demo-token',
      ),
      isTrue,
    );
  });

  test('Wall rejects incomplete or mismatched pagination metadata', () async {
    final client = ApiClient(
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'message': {
              'items': [],
              'categories': [],
              'total': 125,
              'page': 2,
              'pageSize': 50,
            },
          }),
          200,
        ),
      ),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    await expectLater(
      repository.fetchWall(const PrayerWallFilters(page: 1)),
      throwsA(isA<FormatException>()),
    );
  });

  test('Wall parses the backend roundNumber for a restarted request', () async {
    final client = ApiClient(
      MockClient((request) async {
        final restarted = {
          ..._textRequest,
          'roundId': 'round-4',
          'roundNumber': 4,
          'dayStartedAt': DateTime.now().toUtc().toIso8601String(),
          'expiresAt': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 24))
              .toIso8601String(),
        };
        return http.Response(
          jsonEncode({
            'message': {
              'items': [restarted],
              'categories': ['Work'],
              'total': 1,
              'page': 1,
              'pageSize': 50,
            },
          }),
          200,
        );
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    final wall = await repository.fetchWall(const PrayerWallFilters());

    expect(wall.items.single.round, 4);
    expect(wall.items.single.roundId, 'round-4');
  });

  test('Mark answered and Pray Again use the approved request routes and roundNumber', () async {
    final calls = <http.Request>[];
    final client = ApiClient(
      MockClient((request) async {
        calls.add(request);
        final response = request.method == 'POST'
            ? {
                ..._textRequest,
                'roundId': 'round-4',
                'roundNumber': 4,
                'dayStartedAt': '2026-12-04T00:00:00.000Z',
                'expiresAt': '2026-12-05T00:00:00.000Z',
              }
            : {
                'requestId': 'request-1',
                'roundNumber': 3,
                'status': 'answered',
              };
        return http.Response(
          jsonEncode({'message': response}),
          request.method == 'POST' ? 201 : 200,
        );
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    await repository.markAnswered('request-1');
    final next = await repository.prayAgain(
      'request-1',
      round: 4,
      authorName: 'You',
      place: 'Davao',
    );

    expect(calls.first.method, 'PUT');
    expect(calls.first.url.path, '/v1/prayers/requests/request-1/answered');
    expect(calls.last.method, 'POST');
    expect(calls.last.url.path, '/v1/prayers/requests/request-1/rounds');
    expect(jsonDecode(calls.last.body), isEmpty);
    expect(next.title, 'Help with work');
    expect(next.round, 4);
    expect(next.roundId, 'round-4');
  });

  test(
    'Wall query sends search, sorting, facets, and page with authentication',
    () async {
      late http.Request sent;
      final client = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode({
              'message': {
                'items': [],
                'categories': ['Family', 'Health'],
                'total': 0,
                'page': 2,
                'pageSize': 50,
              },
            }),
            200,
          );
        }),
        baseUrl: 'https://example.test/api',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);

      final page = await repository.fetchWall(
        const PrayerWallFilters(
          search: 'healing',
          sort: PrayerWallSort.endingSoon,
          savedOnly: true,
          notPrayedToday: true,
          category: 'Health',
          minimumPrayerCount: 5,
          maximumPrayerCount: 70,
          page: 2,
        ),
      );

      expect(sent.url.path, '/api/v1/prayers/wall');
      expect(sent.url.queryParameters, {
        'q': 'healing',
        'sort': 'endingSoon',
        'saved': 'true',
        'notPrayedToday': 'true',
        'category': 'Health',
        'minPrayerCount': '5',
        'maxPrayerCount': '70',
        'page': '2',
        'pageSize': '50',
      });
      expect(sent.headers['authorization'], 'Bearer demo-token');
      expect(page.categories, ['Family', 'Health']);
      expect(page.page, 2);
    },
  );

  test('create text and toggle saved use the Prayer API routes', () async {
    final calls = <http.Request>[];
    final client = ApiClient(
      MockClient((request) async {
        calls.add(request);
        final response = request.method == 'PUT'
            ? {'requestId': 'request-1', 'saved': true}
            : _textRequest;
        return http.Response(
          jsonEncode({'message': response}),
          request.method == 'POST' ? 201 : 200,
        );
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);

    final created = await repository.postRequest(
      title: 'Help with work',
      kind: RequestKind.text,
      text: 'Please pray for an interview.',
      category: 'Work',
      anonymous: true,
      authorName: 'Ignored for anonymous',
      place: 'Davao',
    );
    final saved = await repository.setSaved(created.id, true);

    expect(created.kind, RequestKind.text);
    expect(created.transcript, 'Please pray for an interview.');
    expect(created.author, 'Anonymous');
    expect(saved, isTrue);
    expect(jsonDecode(calls.first.body), {
      'title': 'Help with work',
      'category': 'Work',
      'kind': 'text',
      'text': 'Please pray for an interview.',
      'anonymous': true,
    });
    expect(calls.last.method, 'PUT');
    expect(calls.last.url.path, '/v1/prayers/requests/request-1/saved');
  });

  test('voice prayer submission uploads the recorded bytes as audio', () async {
    late http.Request sent;
    final client = ApiClient(
      MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode({'message': {}}), 201);
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);
    final clip = RecordedClip(
      length: const Duration(seconds: 8),
      read: () async => Uint8List.fromList([1, 2, 3, 4]),
    );

    await repository.sendPrayer(
      'request-1',
      clip.length,
      roundId: 'round-1',
      clip: clip,
    );

    expect(sent.method, 'POST');
    expect(sent.url.path, '/v1/prayers/requests/request-1/prayers');
    expect(sent.url.queryParameters['roundId'], 'round-1');
    expect(sent.headers['content-type'], 'audio/wav');
    expect(sent.bodyBytes, [1, 2, 3, 4]);
  });

  test('create voice request uploads audio with its title, category and privacy flag', () async {
    late http.Request sent;
    final client = ApiClient(
      MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'message': {
              ..._textRequest,
              'kind': 'voice',
              'text': null,
              'requestAudioUrl': '/v1/prayers/requests/request-1/audio',
              'requestDurationMs': 8000,
            },
          }),
          201,
        );
      }),
      baseUrl: 'https://example.test',
    )..tokens = _Tokens();
    final repository = ApiPrayerRepository(client);
    final clip = RecordedClip(
      length: const Duration(seconds: 8),
      read: () async => Uint8List.fromList([9, 8, 7]),
    );

    final request = await repository.postRequest(
      title: 'Strength today',
      kind: RequestKind.voice,
      category: 'Faith',
      anonymous: false,
      authorName: 'Reader',
      place: 'Davao',
      clip: clip,
    );

    expect(sent.method, 'POST');
    expect(sent.url.path, '/v1/prayers/requests/voice');
    expect(sent.url.queryParameters, {
      'title': 'Strength today',
      'category': 'Faith',
      'anonymous': 'false',
    });
    expect(sent.bodyBytes, [9, 8, 7]);
    expect(sent.headers.containsKey('x-prayer-text'), isFalse);
    expect(request.kind, RequestKind.voice);
    expect(
      request.requestAudioUrl,
      'https://example.test/v1/prayers/requests/request-1/audio',
    );
    expect(request.requestAudioRequiresAuthentication, isTrue);
  });

  test(
    'create voice request with written text sends it percent-encoded in the x-prayer-text header, never the URL',
    () async {
      late http.Request sent;
      final client = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode({
              'message': {
                ..._textRequest,
                'kind': 'voice',
                'text': ' 가족을 위해 기도해주세요 🙏 ',
                'requestAudioUrl': '/v1/prayers/requests/request-1/audio',
                'requestDurationMs': 8000,
              },
            }),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
        baseUrl: 'https://example.test',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);
      final clip = RecordedClip(
        length: const Duration(seconds: 8),
        read: () async => Uint8List.fromList([9, 8, 7]),
      );

      await repository.postRequest(
        title: 'Strength today',
        kind: RequestKind.voice,
        category: 'Faith',
        anonymous: false,
        authorName: 'Reader',
        place: 'Davao',
        text: ' 가족을 위해 기도해주세요 🙏 ',
        clip: clip,
      );

      expect(sent.url.queryParameters, {
        'title': 'Strength today',
        'category': 'Faith',
        'anonymous': 'false',
      });
      expect(sent.url.toString(), isNot(contains('가족')));
      expect(
        sent.headers['x-prayer-text'],
        Uri.encodeComponent('가족을 위해 기도해주세요 🙏'),
      );
    },
  );

  test(
    'create voice request with only whitespace text sends no x-prayer-text header',
    () async {
      late http.Request sent;
      final client = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode({
              'message': {..._textRequest, 'kind': 'voice', 'text': null},
            }),
            201,
          );
        }),
        baseUrl: 'https://example.test',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);

      await repository.postRequest(
        title: 'Strength today',
        kind: RequestKind.voice,
        category: 'Faith',
        anonymous: false,
        authorName: 'Reader',
        place: 'Davao',
        text: '   ',
        clip: RecordedClip(
          length: const Duration(seconds: 8),
          read: () async => Uint8List.fromList([9, 8, 7]),
        ),
      );

      expect(sent.headers.containsKey('x-prayer-text'), isFalse);
    },
  );

  test(
    'public signed request audio does not require API authentication',
    () async {
      const signedUrl =
          'https://cdn.example.test/request-audio.wav?signature=abc';
      final client = ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'message': {
                ..._textRequest,
                'kind': 'voice',
                'text': null,
                'requestAudioUrl': signedUrl,
                'requestDurationMs': 8000,
              },
            }),
            201,
          ),
        ),
        baseUrl: 'https://example.test',
      )..tokens = _Tokens();
      final repository = ApiPrayerRepository(client);

      final request = await repository.postRequest(
        title: 'Strength today',
        kind: RequestKind.voice,
        category: 'Faith',
        anonymous: false,
        authorName: 'Reader',
        place: 'Davao',
        clip: RecordedClip(
          length: const Duration(seconds: 8),
          read: () async => Uint8List.fromList([9, 8, 7]),
        ),
      );

      expect(request.requestAudioUrl, signedUrl);
      expect(request.requestAudioRequiresAuthentication, isFalse);
    },
  );
}

Map<String, Object?> _historyItem({
  required String id,
  required String roundId,
  required int roundNumber,
  required String status,
  required String startedAt,
  required String expiresAt,
  required String audioUrl,
}) => {
  'id': id,
  'title': 'Please pray for my family',
  'category': 'Family',
  'kind': 'text',
  'text': 'We need strength.',
  'anonymous': false,
  'createdAt': startedAt,
  'round': roundNumber,
  'people': 1,
  'prayerIds': ['responder-1'],
  'postedToday': status == 'active',
  'rounds': [
    {
      'id': roundId,
      'roundNumber': roundNumber,
      'startedAt': startedAt,
      'expiresAt': expiresAt,
      'prayerCount': 1,
      'answeredAt': null,
      'status': status,
      'prayers': [
        {
          'id': 'prayer-$roundNumber',
          'durationMs': 9000,
          'audioUrl': audioUrl,
          'responder': {'name': 'Mia', 'location': 'Cebu'},
        },
      ],
    },
  ],
};

Map<String, Object?> _mineRequest({
  required String id,
  String status = 'active',
}) {
  final startedAt = DateTime.now().toUtc().subtract(
    const Duration(minutes: 10),
  );
  final expiresAt = startedAt.add(const Duration(hours: 24));
  return {
    'id': id,
    'roundId': '$id-round-3',
    'roundNumber': 3,
    'title': 'Please pray for my family',
    'category': 'Family',
    'kind': 'text',
    'text': 'We need strength.',
    'anonymous': true,
    'requester': {'name': 'Anonymous', 'location': 'Cebu'},
    'createdAt': startedAt.toIso8601String(),
    'day': startedAt.toIso8601String().substring(0, 10),
    'dayStartedAt': startedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'status': status,
    'prayerCount': 4,
    'full': false,
    'requestAudioUrl': null,
    'requestDurationMs': null,
    'prayers': [
      for (var index = 0; index < 4; index++)
        {
          'id': '$id-prayer-$index',
          'responder': {'name': 'Prayer partner $index', 'location': 'Cebu'},
          'createdAt': startedAt.toIso8601String(),
          'durationMs': 9000,
          'mimeType': 'audio/wav',
          'audioUrl': '/v1/prayers/responses/$id-prayer-$index/audio',
        },
    ],
  };
}

const _textRequest = {
  'id': 'request-1',
  'roundId': 'round-1',
  'title': 'Help with work',
  'category': 'Work',
  'kind': 'text',
  'text': 'Please pray for an interview.',
  'anonymous': true,
  'isMine': true,
  'requester': {'name': 'Anonymous', 'location': 'Davao, Philippines'},
  'createdAt': '2026-12-04T00:00:00.000Z',
  'day': '2026-12-04',
  'dayStartedAt': '2026-12-04T00:00:00.000Z',
  'expiresAt': '2026-12-05T00:00:00.000Z',
  'prayerCount': 0,
  'full': false,
  'saved': false,
  'prayedToday': false,
  'requestAudioUrl': null,
  'requestDurationMs': null,
  'prayers': [],
};
