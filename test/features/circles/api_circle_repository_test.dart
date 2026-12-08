import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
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
}
