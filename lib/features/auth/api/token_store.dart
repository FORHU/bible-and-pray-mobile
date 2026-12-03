import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/account.dart';

/// Where the session's tokens survive app restarts.
abstract interface class TokenStore {
  Future<TokenPair?> read();
  Future<void> write(TokenPair tokens);
  Future<void> clear();
}

/// Keychain on iOS, Keystore-backed storage on Android, encrypted browser storage on web.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _accessKey = 'auth.accessToken';
  static const _refreshKey = 'auth.refreshToken';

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
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

/// For tests and mock services: forgets everything when the app stops.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.saved]);

  TokenPair? saved;

  @override
  Future<TokenPair?> read() async => saved;

  @override
  Future<void> write(TokenPair tokens) async => saved = tokens;

  @override
  Future<void> clear() async => saved = null;
}
