/// What can go wrong talking to the API. `message` is the server's text when it sent one.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// 400: the request failed validation.
class BadRequest extends ApiException {
  const BadRequest(super.message);
}

/// 401: wrong credentials, or a missing, expired or revoked token.
class Unauthorized extends ApiException {
  const Unauthorized(super.message);
}

/// 404.
class NotFound extends ApiException {
  const NotFound(super.message);
}

/// 409: for example an email that is already registered.
class Conflict extends ApiException {
  const Conflict(super.message);
}

/// 5xx, or any other status the app does not expect.
class ServerError extends ApiException {
  const ServerError(super.message);
}

/// The server could not be reached or did not answer in time.
class NetworkError extends ApiException {
  const NetworkError(super.message);
}
