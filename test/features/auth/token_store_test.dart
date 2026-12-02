import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/auth/models/account.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AuthResult parses the signup/login message', () {
    final result = AuthResult.fromJson({
      'accessToken': 'a1',
      'refreshToken': 'r1',
      'user': {'id': 'u1', 'email': 'ruth@example.com', 'displayName': null, 'createdAt': 'x', 'updatedAt': 'y'},
    });
    expect(result.tokens.access, 'a1');
    expect(result.tokens.refresh, 'r1');
    expect(result.account.id, 'u1');
    expect(result.account.email, 'ruth@example.com');
    expect(result.account.displayName, isNull);
  });

  group('SecureTokenStore', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('reads null when nothing is saved', () async {
      expect(await SecureTokenStore().read(), isNull);
    });

    test('writes, reads back and clears a pair', () async {
      final store = SecureTokenStore();
      await store.write(const TokenPair(access: 'a', refresh: 'r'));

      final read = await store.read();
      expect(read?.access, 'a');
      expect(read?.refresh, 'r');

      await store.clear();
      expect(await store.read(), isNull);
    });
  });

  test('MemoryTokenStore keeps a pair in memory', () async {
    final store = MemoryTokenStore();
    expect(await store.read(), isNull);
    await store.write(const TokenPair(access: 'a', refresh: 'r'));
    expect(store.saved?.refresh, 'r');
    await store.clear();
    expect(store.saved, isNull);
  });
}
