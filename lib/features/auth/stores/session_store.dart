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
    this.id,
    this.email,
    this.churchId,
  });

  /// A real account, with its actual profile. `city`, `country` and `church` are empty until the
  /// account has set them (`PATCH /v1/auth/me`) — not the example's values.
  factory CurrentUser.forAccount(Account account) {
    final display = account.displayName?.trim() ?? '';
    final name = display.isEmpty ? account.email.split('@').first : display;
    return CurrentUser(
      id: account.id,
      email: account.email,
      name: name,
      initials: initialsOf(name),
      church: account.churchName ?? '',
      churchId: account.churchId,
      city: account.city ?? '',
      country: account.country ?? '',
    );
  }

  /// Null for the example reader, which has no account behind it.
  final String? id;
  final String? email;

  final String name;
  final String initials;
  final String church;
  final String? churchId;
  final String city;
  final String country;

  /// "City, Country", or just the one that is set, or empty when neither is.
  String get place {
    if (city.isEmpty) return country;
    if (country.isEmpty) return city;
    return '$city, $country';
  }

  /// First letters of the first two words: "Joel Diaz" → "JD".
  static String initialsOf(String name) => name
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
}

/// The example reader used by the mock-mode social sign-in shortcut.
///
/// The id matches the `userId` the mock Circle repository gives the "You" member row, so screens
/// can compare `session.user.id` against a member id to recognise the signed-in reader without
/// branching on mock mode.
const mockCurrentUser = CurrentUser(
  id: 'me',
  name: 'Joel D.',
  initials: 'JD',
  church: 'Davao Victory Church',
  city: 'Davao',
  country: 'Philippines',
);

enum SessionStatus { restoring, signedOut, signedIn }

/// Who is signed in, and their tokens. Real accounts come from [AuthRepository]; the mock-mode
/// example account has no tokens and never touches the API.
class SessionStore extends ChangeNotifier implements TokenAccess {
  SessionStore({
    required this._auth,
    required TokenStore tokens,
    this.exampleIsStaff = false,
  }) : _store = tokens;

  final AuthRepository _auth;
  final TokenStore _store;

  /// The prototype demo shows the example reader the moderation queue; the real app never does.
  final bool exampleIsStaff;

  SessionStatus _status = SessionStatus.signedOut;
  Account? _account;
  TokenPair? _tokens;
  bool _example = false;
  bool _offline = false;
  Future<bool>? _refreshing;

  SessionStatus get status => _status;
  bool get signedIn => _status == SessionStatus.signedIn;
  Account? get account => _account;

  /// Signed in as the example reader rather than a real account.
  bool get isExample => _example;

  /// Opened without a connection, as the account remembered on this device. Downloaded books
  /// read; the API catches up (refreshing the tokens) once it is reachable.
  bool get isOffline => _offline;

  /// May open the moderation queue: a moderator or admin account (or the demo's example reader).
  bool get isStaff => _example ? exampleIsStaff : (_account?.isStaff ?? false);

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
      await _remember(_account!);
      _set(SessionStatus.signedIn);
    } on Unauthorized {
      await _end();
    } on NetworkError {
      // Offline: open as the remembered account so downloaded books still read.
      final tokens = await _store.read();
      final remembered = await _store.readAccount();
      if (tokens != null && remembered != null) {
        _tokens = tokens;
        _account = remembered;
        _offline = true;
        _set(SessionStatus.signedIn);
        return;
      }
      _forget();
      _set(SessionStatus.signedOut);
    } catch (_) {
      // Server trouble or unreadable storage: keep the saved tokens and try next launch.
      _forget();
      _set(SessionStatus.signedOut);
    }
  }

  /// Best effort: an account not remembered only means no offline launch.
  Future<void> _remember(Account account) async {
    try {
      await _store.writeAccount(account);
    } catch (_) {}
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? name,
  }) => _begin(
    _auth.signUp(
      email: email.trim(),
      password: password,
      displayName: name?.trim(),
    ),
  );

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

  /// Updates the signed-in account's profile. Only non-null fields change. Throws if there is no
  /// real account signed in (the example reader has nothing to save to).
  Future<void> updateProfile({
    String? displayName,
    String? city,
    String? country,
    String? church,
  }) async {
    if (_account == null) {
      throw const Unauthorized('Sign in to edit your profile.');
    }
    _account = await _auth.updateProfile(
      displayName: displayName,
      city: city,
      country: country,
      church: church,
    );
    notifyListeners();
  }

  /// One refresh at a time: refresh tokens are single-use, so a second call in parallel would
  /// present a revoked token. Callers that arrive mid-refresh share its result.
  @override
  Future<bool> refreshTokens() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final current = _tokens;
    if (current == null) return false;
    try {
      final fresh = await _auth.refresh(current.refresh);
      _tokens = fresh;
      _offline = false;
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
    // Sign-in answers without roles; /me has them. Best effort: without it you are a reader.
    try {
      _account = await _auth.me();
    } on ApiException {
      // Keep the account from sign-in.
    }
    await _remember(_account!);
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
    _offline = false;
  }

  void _set(SessionStatus status) {
    _status = status;
    notifyListeners();
  }
}
