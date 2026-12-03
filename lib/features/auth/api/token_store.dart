import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/account.dart';

/// Where the session's tokens (and the account they belong to) survive app restarts.
abstract interface class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair tokens);

  /// The signed-in account, remembered so the app can open offline (downloaded books).
  Future<Account?> readAccount();
  Future<void> writeAccount(Account account);

  /// Forgets the tokens and the account.
  Future<void> clear();
}

/// Keychain on iOS, Keystore-backed storage on Android, encrypted browser storage on web.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'auth.accessToken';
  static const _refreshKey = 'auth.refreshToken';
  static const _accountKey = 'auth.account';

  final FlutterSecureStorage _storage;

  @override
  Future<TokenPair?> read() async {
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    if (access == null || refresh == null) return null;
    return TokenPair(access: access, refresh: refresh);
  }

  @override
  Future<void> write(TokenPair tokens) async {
    await _storage.write(key: _accessKey, value: tokens.access);
    await _storage.write(key: _refreshKey, value: tokens.refresh);
  }

  @override
  Future<Account?> readAccount() async {
    final raw = await _storage.read(key: _accountKey);
    if (raw == null) return null;
    try {
      return Account.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> writeAccount(Account account) => _storage.write(key: _accountKey, value: jsonEncode(account.toJson()));

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _accountKey);
  }
}

/// For tests and mock services: forgets everything when the app stops.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.saved]);

  TokenPair? saved;
  Account? savedAccount;

  @override
  Future<TokenPair?> read() async => saved;

  @override
  Future<void> write(TokenPair tokens) async => saved = tokens;

  @override
  Future<Account?> readAccount() async => savedAccount;

  @override
  Future<void> writeAccount(Account account) async => savedAccount = account;

  @override
  Future<void> clear() async {
    saved = null;
    savedAccount = null;
  }
}
