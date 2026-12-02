/// A signed-up user as the API returns it (`PublicUser`). `city`, `country` and the church are
/// null until the account's profile has been filled in via `PATCH /v1/auth/me`.
class Account {
  const Account({
    required this.id,
    required this.email,
    this.displayName,
    this.city,
    this.country,
    this.churchId,
    this.churchName,
  });

  factory Account.fromJson(Map<String, dynamic> json) {
    final church = json['church'] as Map<String, dynamic>?;
    return Account(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      city: json['city'] as String?,
      country: json['country'] as String?,
      churchId: church?['id'] as String?,
      churchName: church?['name'] as String?,
    );
  }

  final String id;
  final String email;
  final String? displayName;
  final String? city;
  final String? country;

  /// The church's id, kept alongside its name so a future call can act on it, not just display
  /// it (the API returns `church: {id, name} | null`, not a bare string).
  final String? churchId;
  final String? churchName;
}

/// A 15-minute access token and the single-use refresh token that renews it.
class TokenPair {
  const TokenPair({required this.access, required this.refresh});

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      TokenPair(access: json['accessToken'] as String, refresh: json['refreshToken'] as String);

  final String access;
  final String refresh;
}

/// What sign-up and sign-in return.
class AuthResult {
  const AuthResult({required this.account, required this.tokens});

  factory AuthResult.fromJson(Map<String, dynamic> json) =>
      AuthResult(account: Account.fromJson(json['user'] as Map<String, dynamic>), tokens: TokenPair.fromJson(json));

  final Account account;
  final TokenPair tokens;
}
