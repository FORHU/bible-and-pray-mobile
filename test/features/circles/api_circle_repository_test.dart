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
