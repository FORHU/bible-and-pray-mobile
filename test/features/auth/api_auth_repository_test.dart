import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/auth/api/api_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const user = {'id': 'u1', 'email': 'ruth@example.com', 'displayName': 'Ruth Martin', 'createdAt': 'x', 'updatedAt': 'y'};
const userWithProfile = {
  'id': 'u1',
  'email': 'ruth@example.com',
  'displayName': 'Ruth Martin',
  'city': 'Davao',
  'country': 'Philippines',
  'church': {'id': 'c1', 'name': 'Davao Victory Church'},
  'createdAt': 'x',
  'updatedAt': 'y',
};

class StaticTokens implements TokenAccess {
  @override
  String? get accessToken => 'access-1';

  @override
  Future<bool> refreshTokens() async => false;
}

void main() {
  late List<http.Request> sent;
  late ApiAuthRepository repo;

  void answer(int status, Object? message) {
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request);
        return http.Response(jsonEncode({'message': message}), status);
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = StaticTokens();
    repo = ApiAuthRepository(client);
  }

  setUp(() => sent = []);

  test('signUp posts email, password and display name', () async {
    answer(201, {'accessToken': 'a', 'refreshToken': 'r', 'user': user});

    final result = await repo.signUp(email: 'ruth@example.com', password: 'password1', displayName: 'Ruth Martin');

    expect(sent.single.url.path, '/api/v1/auth/signup');
    expect(jsonDecode(sent.single.body), {
      'email': 'ruth@example.com',
      'password': 'password1',
      'displayName': 'Ruth Martin',
    });
    expect(result.account.displayName, 'Ruth Martin');
    expect(result.tokens.refresh, 'r');
  });

  test('signUp leaves out an empty display name', () async {
    answer(201, {'accessToken': 'a', 'refreshToken': 'r', 'user': user});
    await repo.signUp(email: 'ruth@example.com', password: 'password1', displayName: '');
    expect((jsonDecode(sent.single.body) as Map).containsKey('displayName'), isFalse);
  });

  test('signIn posts to login', () async {
    answer(200, {'accessToken': 'a', 'refreshToken': 'r', 'user': user});
    final result = await repo.signIn(email: 'ruth@example.com', password: 'password1');
    expect(sent.single.url.path, '/api/v1/auth/login');
    expect(result.account.email, 'ruth@example.com');
  });

  test('refresh posts the refresh token and returns the new pair', () async {
    answer(200, {'accessToken': 'a2', 'refreshToken': 'r2'});
    final pair = await repo.refresh('r1');
    expect(sent.single.url.path, '/api/v1/auth/refresh');
    expect(jsonDecode(sent.single.body), {'refreshToken': 'r1'});
    expect(pair.access, 'a2');
    expect(pair.refresh, 'r2');
  });

  test('signOut posts the refresh token to logout', () async {
    answer(200, 'Successfully logged out.');
    await repo.signOut('r1');
    expect(sent.single.url.path, '/api/v1/auth/logout');
    expect(jsonDecode(sent.single.body), {'refreshToken': 'r1'});
  });

  test('me sends the access token', () async {
    answer(200, user);
    final account = await repo.me();
    expect(sent.single.method, 'GET');
    expect(sent.single.url.path, '/api/v1/auth/me');
    expect(sent.single.headers['authorization'], 'Bearer access-1');
    expect(account.id, 'u1');
  });

  test('me parses city, country and the church object', () async {
    answer(200, userWithProfile);
    final account = await repo.me();
    expect(account.city, 'Davao');
    expect(account.country, 'Philippines');
    expect(account.churchId, 'c1');
    expect(account.churchName, 'Davao Victory Church');
  });

  test('me leaves profile fields null when the account has none', () async {
    answer(200, user);
    final account = await repo.me();
    expect(account.city, isNull);
    expect(account.churchId, isNull);
  });

  test('updateProfile PATCHes only the fields given, with the access token', () async {
    answer(200, userWithProfile);
    final account = await repo.updateProfile(city: 'Davao', country: 'Philippines', church: 'Davao Victory Church');

    expect(sent.single.method, 'PATCH');
    expect(sent.single.url.path, '/api/v1/auth/me');
    expect(sent.single.headers['authorization'], 'Bearer access-1');
    expect(jsonDecode(sent.single.body), {'city': 'Davao', 'country': 'Philippines', 'church': 'Davao Victory Church'});
    expect(account.churchId, 'c1');
    expect(account.churchName, 'Davao Victory Church');
  });

  test('updateProfile omits fields that are null', () async {
    answer(200, userWithProfile);
    await repo.updateProfile(displayName: 'Ruth');
    expect(jsonDecode(sent.single.body), {'displayName': 'Ruth'});
  });

  test('errors pass through as ApiException', () async {
    answer(409, 'Email is already registered.');
    await expectLater(repo.signUp(email: 'ruth@example.com', password: 'password1'), throwsA(isA<Conflict>()));
  });

  group('MockAuthRepository', () {
    test('rejects a second sign-up with the same email', () async {
      final mock = MockAuthRepository();
      await mock.signUp(email: 'ruth@example.com', password: 'password1');
      await expectLater(mock.signUp(email: 'RUTH@example.com', password: 'x'), throwsA(isA<Conflict>()));
    });

    test('refresh tokens are single-use', () async {
      final mock = MockAuthRepository();
      final first = mock.seed(email: 'ruth@example.com', password: 'password1');
      final second = await mock.refresh(first.refresh);
      expect(second.refresh, isNot(first.refresh));
      await expectLater(mock.refresh(first.refresh), throwsA(isA<Unauthorized>()));
    });

    test('failNext throws once', () async {
      final mock = MockAuthRepository()..failNext = const NetworkError('down');
      await expectLater(mock.signIn(email: 'a@b.co', password: 'x'), throwsA(isA<NetworkError>()));
      await expectLater(mock.signIn(email: 'a@b.co', password: 'x'), throwsA(isA<Unauthorized>()));
    });

    test('updateProfile changes only the fields given and keeps the account current', () async {
      final mock = MockAuthRepository();
      mock.seed(email: 'ruth@example.com', password: 'password1', displayName: 'Ruth');
      await mock.signIn(email: 'ruth@example.com', password: 'password1');

      final updated = await mock.updateProfile(city: 'Davao', country: 'Philippines', church: 'Davao Victory Church');
      expect(updated.city, 'Davao');
      expect(updated.churchName, 'Davao Victory Church');
      expect(updated.churchId, isNotNull);
      expect((await mock.me()).city, 'Davao');

      final again = await mock.updateProfile(city: 'Manila');
      expect(again.city, 'Manila');
      expect(again.country, 'Philippines', reason: 'fields not sent stay as they were');
      expect(again.churchName, 'Davao Victory Church', reason: 'fields not sent stay as they were');
    });

    test('updateProfile requires a signed-in account', () async {
      final mock = MockAuthRepository();
      await expectLater(mock.updateProfile(city: 'Davao'), throwsA(isA<Unauthorized>()));
    });

    test('updateProfile requires at least one field', () async {
      final mock = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1');
      await expectLater(mock.updateProfile(), throwsA(isA<BadRequest>()));
    });
  });
}
