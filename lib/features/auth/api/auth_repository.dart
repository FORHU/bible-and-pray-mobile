import '../models/account.dart';

/// Accounts and tokens. Every method throws an `ApiException` when the server says no.
abstract interface class AuthRepository {
  Future<AuthResult> signUp({required String email, required String password, String? displayName});

  Future<AuthResult> signIn({required String email, required String password});

  /// Trades a refresh token for a new pair. The old refresh token stops working.
  Future<TokenPair> refresh(String refreshToken);

  /// Revokes the refresh token.
  Future<void> signOut(String refreshToken);

  /// The signed-in account, using the current access token.
  Future<Account> me();
}
