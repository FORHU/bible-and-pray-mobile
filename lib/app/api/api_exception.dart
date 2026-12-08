/// What can go wrong talking to the API. `message` is the server's text when it sent one; `code`
/// names the rule a request broke (`verse_taken`, `already_owned`, …) when the server says.
sealed class ApiException implements Exception {
  const ApiException(this.message, [this.code]);

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType: $message';
}

/// 400 (and 413): the request failed validation.
class BadRequest extends ApiException {
  const BadRequest(super.message, [super.code]);
}

/// 401: wrong credentials, or a missing, expired or revoked token.
class Unauthorized extends ApiException {
  const Unauthorized(super.message, [super.code]);
}

/// 403: signed in, but not allowed (not staff, or a book you do not own).
class Forbidden extends ApiException {
  const Forbidden(super.message, [super.code]);
}

/// 404.
class NotFound extends ApiException {
  const NotFound(super.message, [super.code]);
}

/// 409: for example an email that is already registered, or a verse someone already voiced.
class Conflict extends ApiException {
  const Conflict(super.message, [super.code]);
}

/// 5xx, or any other status the app does not expect.
class ServerError extends ApiException {
  const ServerError(super.message, [super.code]);
}

/// 429: the server may specify the earliest time for a manual retry.
class RateLimited extends ServerError {
  const RateLimited(super.message, super.code, this.retryAt);

  final DateTime? retryAt;
}

/// The server could not be reached or did not answer in time.
class NetworkError extends ApiException {
  const NetworkError(super.message, [super.code]);
}
