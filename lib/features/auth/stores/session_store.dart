import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../app/api/api_client.dart';
import '../../../app/api/api_exception.dart';
import '../api/auth_repository.dart';
import '../api/token_store.dart';
import '../models/account.dart';

class CurrentUser {
  const CurrentUser({
    required this.name,
    required this.initials,
    required this.church,
    required this.city,
    required this.country,
  });

  /// A real account. The API has no profile yet, so church and place are the example's.
  factory CurrentUser.forAccount(Account account) {
    final display = account.displayName?.trim() ?? '';
    final name = display.isEmpty ? account.email.split('@').first : display;
    return CurrentUser(
      name: name,
      initials: initialsOf(name),
      church: mockCurrentUser.church,
      city: mockCurrentUser.city,
      country: mockCurrentUser.country,
    );
  }

  final String name;
  final String initials;
  final String church;
  final String city;
  final String country;

  String get place => '$city, $country';

  /// First letters of the first two words: "Joel Diaz" → "JD".
  static String initialsOf(String name) =>
      name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
}

/// The example reader the social buttons sign in as.
const mockCurrentUser = CurrentUser(
  name: 'Joel D.',
  initials: 'JD',
  church: 'Davao Victory Church',
  city: 'Davao',
  country: 'Philippines',
);

enum SessionStatus { restoring, signedOut, signedIn }

/// Who is signed in, and their tokens. Real accounts come from [AuthRepository]; the example
/// account (social buttons) has no tokens and never touches the API.
class SessionStore extends ChangeNotifier implements TokenAccess {
  SessionStore({required this._auth, required TokenStore tokens}) : _store = tokens;

  final AuthRepository _auth;
  final TokenStore _store;

  SessionStatus _status = SessionStatus.signedOut;
  Account? _account;
  TokenPair? _tokens;
  bool _example = false;
  Future<bool>? _refreshing;

  SessionStatus get status => _status;
  bool get signedIn => _status == SessionStatus.signedIn;
  Account? get account => _account;

  /// Signed in as the example reader rather than a real account.
  bool get isExample => _example;

  CurrentUser get user {
    final account = _account;
    return account == null ? mockCurrentUser : CurrentUser.forAccount(account);
  }

  @override
  String? get accessToken => _tokens?.access;

  /// At launch: resumes a saved session if the API still accepts it.
  Future<void> restore() async {
    _set(SessionStatus.restoring);
    try {
      _tokens = await _store.read();
      if (_tokens == null || !await refreshTokens()) {
        _forget();
        _set(SessionStatus.signedOut);
        return;
      }
      _account = await _auth.me();
      _set(SessionStatus.signedIn);
    } on Unauthorized {
      await _end();
    } catch (_) {
      // Offline, server trouble or unreadable storage: keep the saved tokens and try next launch.
      _forget();
      _set(SessionStatus.signedOut);
    }
  }

  Future<void> signUp({required String email, required String password, String? name}) =>
      _begin(_auth.signUp(email: email.trim(), password: password, displayName: name?.trim()));

  Future<void> signIn({required String email, required String password}) =>
      _begin(_auth.signIn(email: email.trim(), password: password));

  void signInAsExample() {
    _forget();
    _example = true;
    _set(SessionStatus.signedIn);
  }

  Future<void> signOut() async {
    final tokens = _tokens;
    if (tokens != null) {
      try {
        await _auth.signOut(tokens.refresh);
      } catch (_) {
        // Best effort: the token expires on its own, and the user still wants out.
      }
    }
    await _end();
  }

  /// One refresh at a time: refresh tokens are single-use, so a second call in parallel would
  /// present a revoked token. Callers that arrive mid-refresh share its result.
  @override
  Future<bool> refreshTokens() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final current = _tokens;
    if (current == null) return false;
    try {
      final fresh = await _auth.refresh(current.refresh);
      _tokens = fresh;
      await _store.write(fresh);
      return true;
    } on Unauthorized {
      await _end();
      return false;
    }
  }

  Future<void> _begin(Future<AuthResult> call) async {
    final result = await call;
    await _store.write(result.tokens);
    _forget();
    _tokens = result.tokens;
    _account = result.account;
    _set(SessionStatus.signedIn);
  }

  Future<void> _end() async {
    _forget();
    try {
      await _store.clear();
    } catch (_) {
      // Nothing more to do; the tokens are already forgotten in memory.
    }
    _set(SessionStatus.signedOut);
  }

  void _forget() {
    _tokens = null;
    _account = null;
    _example = false;
  }

  void _set(SessionStatus status) {
    _status = status;
    notifyListeners();
  }
}
