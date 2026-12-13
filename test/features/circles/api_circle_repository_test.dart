import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/circles/api/api_circle_repository.dart';
import 'package:biblenprayer/features/circles/api/circle_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Tokens implements TokenAccess {
  @override
  String? get accessToken => 'demo-token';

  @override
  Future<bool> refreshTokens() async => false;
}

Map<String, dynamic> _summary({
  String id = 'c1',
  String name = 'Tuesday Bible Study',
  String? role = 'owner',
  bool joined = true,
}) => {
  'id': id,
  'name': name,
  'description': 'Weekly reading',
  'visibility': 'private',
  'status': 'active',
  'language': 'English',
  'country': 'Philippines',
  'role': role,
  'joined': joined,
  'createdAt': '2026-01-01T00:00:00.000Z',
  'updatedAt': '2026-01-01T00:00:00.000Z',
};

void main() {
  ApiClient clientFor(Future<http.Response> Function(http.Request) handler) =>
      ApiClient(MockClient(handler), baseUrl: 'https://example.test')..tokens = _Tokens();

  group('shared reading', () {
    const ref = (version: 'en-asv', bookId: 'john', chapter: 3);
    final selection = {'version': ref.version, 'bookId': ref.bookId, 'chapter': ref.chapter,
      'setBy': {'userId': 'u1', 'displayName': 'Maria'}, 'setAt': '2026-06-01T00:00:00Z', 'readCount': 4};
    test('authenticated GET and POST use the reference and the confirmed participation count', () async {
      final methods = <String>[];
      final repo = ApiCircleRepository(clientFor((request) async {
        methods.add(request.method);
        expect(request.url.path, '/v1/circles/c1/reading');
        expect(request.headers['authorization'], 'Bearer demo-token');
        if (request.method == 'POST') {
          expect(jsonDecode(request.body), {'version': 'en-asv', 'bookId': 'john', 'chapter': 3});
        }
        return http.Response(jsonEncode({'message': methods.length == 1 ? null : selection}),
            request.method == 'POST' ? 201 : 200);
      }));
      expect(await repo.fetchReadingSelection('c1'), isNull);
      final saved = await repo.setReadingSelection('c1', ref);
      expect(saved.reference, ref);
      expect((saved.setterId, saved.setterName, saved.setAt, saved.readCount), ('u1', 'Maria', DateTime.utc(2026, 6), 4));
      expect((await repo.fetchReadingSelection('c1'))!.readCount, 4);
      expect(methods, ['GET', 'POST', 'GET']);
    });

    test('malformed data cannot become an empty selection or a confirmed write', () async {
      for (final body in [{}, {'message': {...selection, 'readCount': -1}}]) {
        final repo = ApiCircleRepository(clientFor((_) async => http.Response(jsonEncode(body), 200)));
        await expectLater(repo.fetchReadingSelection('c1'), throwsFormatException);
      }
      final repo = ApiCircleRepository(clientFor((_) async => http.Response(jsonEncode({'message':
          {...selection, 'chapter': 4}}), 201)));
      await expectLater(repo.setReadingSelection('c1', ref), throwsFormatException);
    });
  });

  test('updates forward authentication and page bounds and preserve wire order', () async {
    final kinds = ['reading_changed', 'future_kind', 'prayer_request_answered', 'prayer_answered', 'prayer_asked'];
    final repo = ApiCircleRepository(clientFor((req) async {
      expect(req.method, 'GET');
      expect(req.headers['authorization'], 'Bearer demo-token');
      expect(req.url.path, '/v1/circles/c1/updates');
      expect(req.url.queryParameters, {'page': '2', 'pageSize': '5'});
      return http.Response(jsonEncode({'message': {
        'items': [for (final kind in kinds) {
          'id': kind, 'kind': kind, 'actorId': 'u1', 'actorName': 'Maria', 'circleId': 'c1',
          'createdAt': '2026-06-01T00:00:00Z', 'requestId': null, 'message': 'John 3',
        }],
        'page': 2, 'pageSize': 5, 'total': 17,
      }}), 200);
    }));
    final page = await repo.fetchPrayerUpdates('c1', page: 2, pageSize: 5);
    expect((page.page, page.pageSize, page.total), (2, 5, 17));
    expect(page.items.map((u) => u.kind), [
      CircleUpdateKind.readingChanged, CircleUpdateKind.prayerRequestAnswered,
      CircleUpdateKind.prayerAnswered, CircleUpdateKind.prayerAsked,
    ]);
    final row = page.items.first;
    expect((row.id, row.circleId, row.actorId, row.personName, row.message, row.requestId, row.occurredAt),
        ('reading_changed', 'c1', 'u1', 'Maria', 'John 3', null, DateTime.utc(2026, 6)));
  });

  test('updates reject invalid page metadata', () async {
    final repo = ApiCircleRepository(clientFor((_) async => http.Response(
      '{"message":{"items":[],"pageSize":0,"page":1,"total":5}}', 200,
    )));
    await expectLater(repo.fetchPrayerUpdates('c1'), throwsFormatException);
  });

  test('Pray, Save and Unsave return the authenticated server confirmations', () async {
    final calls = <http.Request>[];
    final responses = [
      {'prayedCount': 31, 'prayedByMe': true},
      {'savedByMe': true},
      {'savedByMe': false},
    ];
    final repo = ApiCircleRepository(clientFor((request) async {
      calls.add(request);
      return http.Response(jsonEncode({'message': responses.removeAt(0)}), 200);
    }));
    expect(repo.supportsPrayerActions, isTrue);
    expect(await repo.prayFor(circleId: 'c1', requestId: 'r2'), (prayedCount: 31, prayedByMe: true));
    expect(await repo.toggleSaved(circleId: 'c1', requestId: 'r2'), isTrue);
    expect(await repo.toggleSaved(circleId: 'c1', requestId: 'r2'), isFalse);
    expect(calls.map((r) => r.url.path), [
      '/v1/circles/c1/prayers/r2/pray',
      '/v1/circles/c1/prayers/r2/save',
      '/v1/circles/c1/prayers/r2/save',
    ]);
    for (final call in calls) {
      expect(call.method, 'POST');
      expect(call.headers['authorization'], 'Bearer demo-token');
    }
  });

  test('malformed action responses fail without inventing state', () async {
    final repo = ApiCircleRepository(clientFor((_) async => http.Response('{"message":{}}', 200)));
    await expectLater(repo.prayFor(circleId: 'c1', requestId: 'r2'), throwsFormatException);
    await expectLater(repo.toggleSaved(circleId: 'c1', requestId: 'r2'), throwsFormatException);
  });

  test('fetchMyCircles requests the right page and parses the list', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(
        jsonEncode({
          'message': {'items': [_summary()], 'total': 1, 'page': 1, 'pageSize': 20},
        }),
        200,
      );
    });
    final repo = ApiCircleRepository(client);

    final page = await repo.fetchMyCircles(page: 1, pageSize: 20);

    expect(calls.single.url.path, '/v1/circles');
    expect(calls.single.url.queryParameters, {'page': '1', 'pageSize': '20'});
    expect(calls.single.headers['authorization'], 'Bearer demo-token');
    expect(page.items.single.id, 'c1');
    expect(page.total, 1);
  });

  test('discover sends the search term as q', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(
        jsonEncode({
          'message': {'items': <Object?>[], 'total': 0, 'page': 1, 'pageSize': 20},
        }),
        200,
      );
    });
    final repo = ApiCircleRepository(client);

    await repo.discover(q: 'bible study', page: 1, pageSize: 20);

    expect(calls.single.url.path, '/v1/circles/discover');
    expect(calls.single.url.queryParameters['q'], 'bible study');
  });

  test('create posts the body and returns the created Circle', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(jsonEncode({'message': _summary()}), 201);
    });
    final repo = ApiCircleRepository(client);

    final circle = await repo.create(
      name: 'Tuesday Bible Study',
      description: 'Weekly reading',
      visibility: CircleVisibility.private,
      language: 'English',
      country: 'Philippines',
    );

    expect(calls.single.method, 'POST');
    expect(calls.single.url.path, '/v1/circles');
    final body = jsonDecode(calls.single.body) as Map<String, dynamic>;
    expect(body, {
      'name': 'Tuesday Bible Study',
      'description': 'Weekly reading',
      'visibility': 'private',
      'language': 'English',
      'country': 'Philippines',
    });
    expect(circle.name, 'Tuesday Bible Study');
    expect(circle.role, CircleRole.owner);
  });

  test('joinPublic and redeemInvite parse {circle, joined}', () async {
    final client = clientFor((request) async {
      return http.Response(
        jsonEncode({
          'message': {'circle': _summary(role: 'member'), 'joined': true},
        }),
        201,
      );
    });
    final repo = ApiCircleRepository(client);

    final joinResult = await repo.joinPublic('c1');
    expect(joinResult.joined, isTrue);
    expect(joinResult.circle.role, CircleRole.member);

    final redeemResult = await repo.redeemInvite('a-code');
    expect(redeemResult.joined, isTrue);
  });

  test('leave calls DELETE and confirms the {left: true} response', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(jsonEncode({'message': {'left': true}}), 200);
    });
    final repo = ApiCircleRepository(client);

    await repo.leave('c1');

    expect(calls.single.method, 'DELETE');
    expect(calls.single.url.path, '/v1/circles/c1/membership');
  });

  test('createInvite sends type, expiresAt, maxUses and rotate, and parses the invite', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(
        jsonEncode({
          'message': {
            'id': 'invite-1',
            'code': 'a' * 43,
            'type': 'single_use',
            'expiresAt': '2027-01-01T00:00:00.000Z',
            'maxUses': 1,
          },
        }),
        201,
      );
    });
    final repo = ApiCircleRepository(client);

    final invite = await repo.createInvite(
      circleId: 'c1',
      type: CircleInviteType.singleUse,
      expiresAt: DateTime.utc(2027),
      maxUses: 1,
      rotate: true,
    );

    final body = jsonDecode(calls.single.body) as Map<String, dynamic>;
    expect(body['type'], 'single_use');
    expect(body['rotate'], true);
    expect(body['maxUses'], 1);
    expect(invite.type, CircleInviteType.singleUse);
    expect(invite.code, 'a' * 43);
    expect(invite.maxUses, 1);
  });

  test('revokeInvite confirms the {revoked: true} response', () async {
    final client = clientFor(
      (request) async => http.Response(jsonEncode({'message': {'revoked': true}}), 200),
    );
    final repo = ApiCircleRepository(client);

    await repo.revokeInvite(circleId: 'c1', inviteId: 'invite-1');
  });

  test('fetchMembers parses {items, page, pageSize, hasMore} and never a total', () async {
    final client = clientFor(
      (request) async => http.Response(
        jsonEncode({
          'message': {
            'items': [
              {'userId': 'u1', 'displayName': 'Owner', 'role': 'owner', 'joinedAt': '2026-01-01T00:00:00.000Z'},
            ],
            'page': 1,
            'pageSize': 20,
            'hasMore': false,
          },
        }),
        200,
      ),
    );
    final repo = ApiCircleRepository(client);

    final page = await repo.fetchMembers(circleId: 'c1');

    expect(page.items.single.displayName, 'Owner');
    expect(page.items.single.role, CircleRole.owner);
    expect(page.hasMore, isFalse);
  });

  test('update sends a PATCH with all five fields', () async {
    final calls = <http.Request>[];
    final client = clientFor((request) async {
      calls.add(request);
      return http.Response(jsonEncode({'message': _summary(name: 'New name')}), 200);
    });
    final repo = ApiCircleRepository(client);

    final circle = await repo.update(
      circleId: 'c1',
      name: 'New name',
      description: '',
      visibility: CircleVisibility.public,
      language: '',
      country: '',
    );

    expect(calls.single.method, 'PATCH');
    final body = jsonDecode(calls.single.body) as Map<String, dynamic>;
    expect(body, {
      'name': 'New name',
      'description': '',
      'visibility': 'public',
      'language': '',
      'country': '',
    });
    expect(circle.name, 'New name');
  });

  test('a malformed list response throws FormatException', () async {
    final client = clientFor(
      (request) async => http.Response(jsonEncode({'message': {'items': 'not a list'}}), 200),
    );
    final repo = ApiCircleRepository(client);

    await expectLater(repo.fetchMyCircles(), throwsFormatException);
  });

  Map<String, dynamic> prayerJson({
    String id = 'p1',
    String title = 'A safe trip home',
    String status = 'open',
    Object? answeredAt,
    bool mine = false,
  }) => {
    'id': id,
    'circleId': 'c1',
    'authorId': 'u7',
    'authorName': 'Maria Santos',
    'title': title,
    'status': status,
    'createdAt': '2026-01-01T00:00:00.000Z',
    'answeredAt': answeredAt,
    'prayedCount': 4,
    'prayedByMe': true,
    'savedByMe': false,
    'mine': mine,
  };

  group('markAnswered', () {
    final timestamp = '2026-01-02T00:00:00Z';
    final answered = prayerJson(status: 'answered', answeredAt: timestamp, mine: true);

    test('authenticated repeats return the same complete answered request', () async {
      final calls = <http.Request>[];
      final repo = ApiCircleRepository(clientFor((request) async {
        calls.add(request);
        return http.Response(jsonEncode({'message': answered}), 200);
      }));
      for (var i = 0; i < 2; i++) {
        final row = await repo.markAnswered(circleId: 'c1', requestId: 'p1');
        expect(row.id, 'p1');
        expect(row.circleId, 'c1');
        expect(row.title, 'A safe trip home');
        expect(row.authorId, 'u7');
        expect(row.authorName, 'Maria Santos');
        expect(row.mine, isTrue);
        expect(row.createdAt, DateTime.utc(2026));
        expect(row.status, CirclePrayerStatus.answered);
        expect(row.answeredAt, DateTime.parse(timestamp));
        expect(row.prayedCount, 4);
        expect(row.prayedByMe, isTrue);
        expect(row.savedByMe, isFalse);
      }
      expect(calls, hasLength(2));
      for (final call in calls) {
        expect(call.method, 'POST');
        expect(call.url.path, '/v1/circles/c1/prayers/p1/answer');
        expect(call.headers['authorization'], 'Bearer demo-token');
        expect(call.body, isEmpty);
      }
    });

    test('rejects an unconfirmed transition or a different request', () async {
      for (final change in [
        {'status': 'open'}, {'answeredAt': null}, {'id': 'other'}, {'circleId': 'other'}, {'savedByMe': null},
      ]) {
        final repo = ApiCircleRepository(clientFor((_) async =>
            http.Response(jsonEncode({'message': {...answered, ...change}}), 200)));
        await expectLater(repo.markAnswered(circleId: 'c1', requestId: 'p1'), throwsFormatException);
      }
    });
  });

  group('fetchPrayerRequests', () {
    test('sends page and pageSize, and parses the page', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(
          jsonEncode({
            'message': {
              'items': [prayerJson(), prayerJson(id: 'p2', title: 'A new job')],
              'total': 7,
              'page': 2,
              'pageSize': 2,
            },
          }),
          200,
        );
      });
      final repo = ApiCircleRepository(client);

      final page = await repo.fetchPrayerRequests('c1', page: 2, pageSize: 2);

      expect(calls.single.method, 'GET');
      expect(calls.single.url.path, '/v1/circles/c1/prayers');
      expect(calls.single.url.queryParameters, {'page': '2', 'pageSize': '2'});
      expect(calls.single.headers['authorization'], 'Bearer demo-token');
      expect(page.items.map((r) => r.id), ['p1', 'p2']);
      expect(page.total, 7);
      expect(page.page, 2);
      expect(page.pageSize, 2);
    });

    test('always sends page explicitly, since the endpoint requires it', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(
          jsonEncode({
            'message': {'items': [], 'total': 0, 'page': 1, 'pageSize': 20},
          }),
          200,
        );
      });
      final repo = ApiCircleRepository(client);

      await repo.fetchPrayerRequests('c1');

      expect(
        calls.single.url.queryParameters,
        {'page': '1', 'pageSize': '20'},
        reason: 'the default is sent on the wire, not left to the server',
      );
    });

    test('parses every field the board actually sends', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({
            'message': {
              'items': [
                prayerJson(
                  status: 'answered',
                  answeredAt: '2026-01-03T05:00:00.000Z',
                  mine: true,
                ),
              ],
              'total': 1,
              'page': 1,
              'pageSize': 20,
            },
          }),
          200,
        ),
      );
      final repo = ApiCircleRepository(client);

      final request = (await repo.fetchPrayerRequests('c1')).items.single;

      expect(request.circleId, 'c1');
      expect(request.authorId, 'u7');
      expect(request.authorName, 'Maria Santos');
      expect(request.title, 'A safe trip home');
      expect(request.status, CirclePrayerStatus.answered);
      expect(request.answeredAt, DateTime.parse('2026-01-03T05:00:00.000Z'));
      expect(request.prayedCount, 4);
      expect(request.prayedByMe, isTrue);
      expect(request.savedByMe, isFalse);
      expect(request.mine, isTrue);
      // Nothing the endpoint never sends is invented.
      expect(request.place, isNull);
      expect(request.day, isNull);
      expect(request.hoursLeft, isNull);
      expect(request.hasVoice, isFalse);
    });

    test('keeps the order the server sent, rather than sorting', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({
            'message': {
              'items': [
                prayerJson(id: 'newest', title: 'Newest'),
                prayerJson(id: 'middle', title: 'Middle'),
                prayerJson(id: 'oldest', title: 'Oldest'),
              ],
              'total': 3,
              'page': 1,
              'pageSize': 20,
            },
          }),
          200,
        ),
      );
      final repo = ApiCircleRepository(client);

      final page = await repo.fetchPrayerRequests('c1');

      expect(page.items.map((r) => r.id), ['newest', 'middle', 'oldest']);
    });

    test('an empty board is an empty page, not an error', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({
            'message': {'items': [], 'total': 0, 'page': 1, 'pageSize': 20},
          }),
          200,
        ),
      );
      final repo = ApiCircleRepository(client);

      final page = await repo.fetchPrayerRequests('c1');

      expect(page.items, isEmpty);
      expect(page.total, 0);
    });

    test('missing items or pagination details throw FormatException', () async {
      final bodies = <Map<String, Object?>>[
        {'items': 'not a list', 'total': 0, 'page': 1, 'pageSize': 20},
        {'items': [], 'total': null, 'page': 1, 'pageSize': 20},
        {'items': [], 'total': 0, 'page': null, 'pageSize': 20},
        {'items': [], 'total': 0, 'page': 1, 'pageSize': null},
        <String, Object?>{},
      ];
      for (final body in bodies) {
        final repo = ApiCircleRepository(
          clientFor(
            (request) async => http.Response(jsonEncode({'message': body}), 200),
          ),
        );
        await expectLater(
          repo.fetchPrayerRequests('c1'),
          throwsFormatException,
          reason: 'body $body should not parse',
        );
      }
    });

    test('a malformed row throws rather than being dropped silently', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({
            'message': {
              'items': [
                {'id': 'p1', 'circleId': 'c1'},
              ],
              'total': 1,
              'page': 1,
              'pageSize': 20,
            },
          }),
          200,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(repo.fetchPrayerRequests('c1'), throwsFormatException);
    });

    test('a 404 surfaces as NotFound, for a Circle you cannot read', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'circle_not_found', 'message': 'Gone.'}),
          404,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.fetchPrayerRequests('c1'),
        throwsA(isA<NotFound>().having((e) => e.code, 'code', 'circle_not_found')),
      );
    });

    test('a 400 surfaces as BadRequest, carrying the validator\'s own text', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'invalid_request', 'message': '"page" is required'}),
          400,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.fetchPrayerRequests('c1'),
        throwsA(
          isA<BadRequest>()
              .having((e) => e.code, 'code', 'invalid_request')
              .having((e) => e.message, 'message', '"page" is required'),
        ),
      );
    });
  });

  group('postPrayerRequest', () {
    test('POSTs the title and parses the created request', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(
          jsonEncode({'message': prayerJson(id: 'new', title: 'My exam', mine: true)}),
          201,
        );
      });
      final repo = ApiCircleRepository(client);

      final created = await repo.postPrayerRequest(circleId: 'c1', title: 'My exam');

      expect(calls.single.method, 'POST');
      expect(calls.single.url.path, '/v1/circles/c1/prayers');
      expect(calls.single.headers['authorization'], 'Bearer demo-token');
      expect(jsonDecode(calls.single.body), {'title': 'My exam'});
      expect(created.id, 'new');
      expect(created.title, 'My exam');
      expect(created.mine, isTrue);
      expect(created.status, CirclePrayerStatus.open);
    });

    test('sends only the title, and never a field the endpoint does not accept', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(jsonEncode({'message': prayerJson()}), 201);
      });
      final repo = ApiCircleRepository(client);

      await repo.postPrayerRequest(circleId: 'c1', title: 'A safe trip home');

      expect((jsonDecode(calls.single.body) as Map).keys, ['title']);
    });

    test('a 400 surfaces as BadRequest with the validator\'s message', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({
            'code': 'invalid_request',
            'message': '"title" length must be less than or equal to 400 characters long',
          }),
          400,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.postPrayerRequest(circleId: 'c1', title: 'x'),
        throwsA(
          isA<BadRequest>()
              .having((e) => e.code, 'code', 'invalid_request')
              .having(
                (e) => e.message,
                'message',
                '"title" length must be less than or equal to 400 characters long',
              ),
        ),
      );
    });

    test('a 409 surfaces as Conflict, for an archived Circle', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'circle_unavailable', 'message': 'Unavailable.'}),
          409,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.postPrayerRequest(circleId: 'c1', title: 'A safe trip home'),
        throwsA(isA<Conflict>().having((e) => e.code, 'code', 'circle_unavailable')),
      );
    });

    test('a 404 surfaces as NotFound, for a membership that is gone', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'circle_not_found', 'message': 'Gone.'}),
          404,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.postPrayerRequest(circleId: 'c1', title: 'A safe trip home'),
        throwsA(isA<NotFound>().having((e) => e.code, 'code', 'circle_not_found')),
      );
    });

    test('a response that is not a request throws FormatException', () async {
      final client = clientFor(
        (request) async => http.Response(jsonEncode({'message': null}), 201),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.postPrayerRequest(circleId: 'c1', title: 'A safe trip home'),
        throwsFormatException,
      );
    });
  });

  group('mapOrNull', () {
    test('keeps an absent body distinct from an empty one', () {
      // The distinction matters for the endpoints that answer `{message: null}` to mean "there is
      // none" (the shared reading selection). Folding null into an empty map would turn "no
      // reading set" into "a reading with every field missing", so null stays null.
      expect(ApiCircleRepository.mapOrNull(null), isNull);
      expect(ApiCircleRepository.mapOrNull(<String, dynamic>{}), isEmpty);
    });

    test('passes a map through and widens a Map<dynamic, dynamic>', () {
      expect(ApiCircleRepository.mapOrNull({'a': 1}), {'a': 1});
      expect(ApiCircleRepository.mapOrNull(<dynamic, dynamic>{'a': 1}), {'a': 1});
    });

    test('a non-map body reads as empty rather than throwing here', () {
      // Each parser decides what a missing field means; this helper only normalises the shape.
      expect(ApiCircleRepository.mapOrNull('not a map'), isEmpty);
      expect(ApiCircleRepository.mapOrNull(<int>[1, 2]), isEmpty);
    });
  });

  group('removeMember', () {
    test('sends a DELETE to the member and accepts {removed: true}', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(jsonEncode({'message': {'removed': true}}), 200);
      });
      final repo = ApiCircleRepository(client);

      await repo.removeMember(circleId: 'c1', userId: 'u9');

      expect(calls.single.method, 'DELETE');
      expect(calls.single.url.path, '/v1/circles/c1/members/u9');
      expect(calls.single.headers['authorization'], 'Bearer demo-token');
    });

    test('percent-encodes ids rather than letting them change the path', () async {
      final calls = <http.Request>[];
      final client = clientFor((request) async {
        calls.add(request);
        return http.Response(jsonEncode({'message': {'removed': true}}), 200);
      });
      final repo = ApiCircleRepository(client);

      await repo.removeMember(circleId: 'c1', userId: 'a b');

      expect(calls.single.url.pathSegments, ['v1', 'circles', 'c1', 'members', 'a b']);
    });

    test('a 403 surfaces as Forbidden, carrying the rule it broke', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'owner_cannot_be_removed', 'message': 'Nope.'}),
          403,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.removeMember(circleId: 'c1', userId: 'u9'),
        throwsA(isA<Forbidden>().having((e) => e.code, 'code', 'owner_cannot_be_removed')),
      );
    });

    test('a 404 surfaces as NotFound, for a member who is already gone', () async {
      final client = clientFor(
        (request) async => http.Response(
          jsonEncode({'code': 'circle_not_found', 'message': 'Gone.'}),
          404,
        ),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(
        repo.removeMember(circleId: 'c1', userId: 'u9'),
        throwsA(isA<NotFound>().having((e) => e.code, 'code', 'circle_not_found')),
      );
    });

    test('a 200 that does not confirm the change throws FormatException', () async {
      final client = clientFor(
        (request) async => http.Response(jsonEncode({'message': {'removed': false}}), 200),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(repo.removeMember(circleId: 'c1', userId: 'u9'), throwsFormatException);
    });

    test('a null envelope throws rather than reading as a silent success', () async {
      // `{message: null}` must not collapse into an empty map that then reads as "no removed
      // field, so nothing happened" -- it is a malformed answer and says so.
      final client = clientFor(
        (request) async => http.Response(jsonEncode({'message': null}), 200),
      );
      final repo = ApiCircleRepository(client);

      await expectLater(repo.removeMember(circleId: 'c1', userId: 'u9'), throwsFormatException);
    });
  });
}
