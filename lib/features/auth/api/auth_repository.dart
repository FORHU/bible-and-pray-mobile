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

  /// Updates the signed-in account's profile and returns it as stored. Only the fields passed
  /// are changed; `church` is a plain name, resolved server-side. Throws `BadRequest` if every
  /// field is null.
  Future<Account> updateProfile({String? displayName, String? city, String? country, String? church});
}
