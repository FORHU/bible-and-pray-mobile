/// A signed-up user as the API returns it (`PublicUser`). `city`, `country` and the church are
/// null until the account's profile has been filled in via `PATCH /v1/auth/me`.
class Account {
  const Account({required this.id, required this.email, this.displayName, this.roles = const []});

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    email: json['email'] as String,
    displayName: json['displayName'] as String?,
    roles: [for (final r in json['roles'] as List<dynamic>? ?? const []) r as String],
  );

  final String id;
  final String email;
  final String? displayName;

  /// Staff roles from `/v1/auth/me`: "moderator" reviews reported voice-overs, "admin" also sets
  /// prices. Sign-up and sign-in responses do not carry them.
  final List<String> roles;

  bool get isStaff => roles.contains('admin') || roles.contains('moderator');

  /// What the device remembers for launching offline (no secrets).
  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'displayName': displayName, 'roles': roles};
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
