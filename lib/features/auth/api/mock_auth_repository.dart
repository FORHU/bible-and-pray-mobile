import '../../../app/api/api_exception.dart';
import '../models/account.dart';
import 'auth_repository.dart';

export 'auth_repository.dart';

/// Accounts in memory, with the API's rules: unique emails, single-use refresh tokens.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.latency = Duration.zero});

  final Duration latency;

  final _passwords = <String, String>{};
  final _accounts = <String, Account>{};

  /// Live refresh tokens and whose they are.
  final _refreshOwners = <String, String>{};
  Account? _current;
  var _issued = 0;

  int refreshCalls = 0;
  int signOutCalls = 0;

  /// Thrown by the next call instead of answering, then cleared.
  ApiException? failNext;

  /// Registers an account and returns a live token pair for it, as if it had just signed in.
  TokenPair seed({
    required String email,
    required String password,
    String? displayName,
    List<String> roles = const [],
  }) {
    final key = email.trim().toLowerCase();
    _passwords[key] = password;
    _accounts[key] = Account(
      id: 'user-${_accounts.length + 1}',
      email: key,
      displayName: displayName,
      roles: roles,
    );
    return _issue(key);
  }

  Future<void> _wait() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }

  TokenPair _issue(String email) {
    _issued++;
    final tokens = TokenPair(
      access: 'access-$_issued',
      refresh: 'refresh-$_issued',
    );
    _refreshOwners[tokens.refresh] = email;
    _current = _accounts[email];
    return tokens;
  }

  @override
  Future<AuthResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    await _wait();
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const Conflict('Email is already registered.');
    }
    final name = displayName?.trim();
    final tokens = seed(
      email: key,
      password: password,
      displayName: (name == null || name.isEmpty) ? null : name,
    );
    return AuthResult(account: _withoutRoles(_accounts[key]!), tokens: tokens);
  }

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    await _wait();
    final key = email.trim().toLowerCase();
    if (_passwords[key] != password) {
      throw const Unauthorized('Invalid email or password.');
    }
    return AuthResult(
      account: _withoutRoles(_accounts[key]!),
      tokens: _issue(key),
    );
  }

  /// Like the API, sign-up and sign-in answer without roles; only me() has them.
  static Account _withoutRoles(Account a) => Account(
    id: a.id,
    email: a.email,
    displayName: a.displayName,
    city: a.city,
    country: a.country,
    churchId: a.churchId,
    churchName: a.churchName,
  );

  @override
  Future<TokenPair> refresh(String refreshToken) async {
    refreshCalls++;
    await _wait();
    final email = _refreshOwners.remove(refreshToken);
    if (email == null) {
      throw const Unauthorized('Invalid or expired refresh token.');
    }
    return _issue(email);
  }

  @override
  Future<void> signOut(String refreshToken) async {
    signOutCalls++;
    await _wait();
    _refreshOwners.remove(refreshToken);
    _current = null;
  }

  @override
  Future<Account> me() async {
    await _wait();
    return _current ?? (throw const Unauthorized('Unauthorized'));
  }

  @override
  Future<Account> updateProfile({
    String? displayName,
    String? city,
    String? country,
    String? church,
  }) async {
    await _wait();
    final current = _current ?? (throw const Unauthorized('Unauthorized'));
    if (displayName == null &&
        city == null &&
        country == null &&
        church == null) {
      throw const BadRequest('"value" must have at least 1 key');
    }
    final updated = Account(
      id: current.id,
      email: current.email,
      displayName: displayName ?? current.displayName,
      roles: current.roles,
      city: city ?? current.city,
      country: country ?? current.country,
      churchId: church != null ? 'church-${current.id}' : current.churchId,
      churchName: church ?? current.churchName,
    );
    _accounts[current.email] = updated;
    _current = updated;
    return updated;
  }
}
