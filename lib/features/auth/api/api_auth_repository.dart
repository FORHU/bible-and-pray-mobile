import '../../../app/api/api_client.dart';
import '../models/account.dart';
import 'auth_repository.dart';

export 'auth_repository.dart';

/// `/v1/auth/*` on bible-and-pray-api.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._client);

  final ApiClient _client;

  static Map<String, dynamic> _map(Object? value) => value as Map<String, dynamic>;

  @override
  Future<AuthResult> signUp({required String email, required String password, String? displayName}) async {
    final body = {
      'email': email,
      'password': password,
      if (displayName != null && displayName.isNotEmpty) 'displayName': displayName,
    };
    return AuthResult.fromJson(_map(await _client.post('/v1/auth/signup', body: body)));
  }

  @override
  Future<AuthResult> signIn({required String email, required String password}) async =>
      AuthResult.fromJson(_map(await _client.post('/v1/auth/login', body: {'email': email, 'password': password})));

  @override
  Future<TokenPair> refresh(String refreshToken) async =>
      TokenPair.fromJson(_map(await _client.post('/v1/auth/refresh', body: {'refreshToken': refreshToken})));

  @override
  Future<void> signOut(String refreshToken) async {
    await _client.post('/v1/auth/logout', body: {'refreshToken': refreshToken});
  }

  @override
  Future<Account> me() async => Account.fromJson(_map(await _client.get('/v1/auth/me', auth: true)));

  @override
  Future<Account> updateProfile({String? displayName, String? city, String? country, String? church}) async {
    final body = {
      if (displayName != null) 'displayName': displayName,
      if (city != null) 'city': city,
      if (country != null) 'country': country,
      if (church != null) 'church': church,
    };
    return Account.fromJson(_map(await _client.patch('/v1/auth/me', body: body, auth: true)));
  }
}
