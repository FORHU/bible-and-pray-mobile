import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// Gives the client the current access token, and a fresh one when the API says it expired.
abstract interface class TokenAccess {
  /// The current access token, or null when there is none.
  String? get accessToken;

  /// Exchanges the refresh token for a new pair. False when the session is over.
  Future<bool> refreshTokens();
}

/// JSON over HTTP to bible-and-pray-api. Every response body is `{"message": …}`; calls return
/// the unwrapped `message` or throw an [ApiException].
class ApiClient {
  ApiClient(this._http, {required String baseUrl, this.timeout = const Duration(seconds: 10)})
    : _base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  final http.Client _http;
  final String _base;
  final Duration timeout;

  /// Used by calls made with `auth: true`. Set once the session exists.
  TokenAccess? tokens;

  Future<Object?> get(String path, {bool auth = false}) => _send('GET', path, null, auth);

  Future<Object?> post(String path, {Map<String, Object?>? body, bool auth = false}) =>
      _send('POST', path, body, auth);

  Future<Object?> patch(String path, {Map<String, Object?>? body, bool auth = false}) =>
      _send('PATCH', path, body, auth);

  Future<Object?> _send(String method, String path, Map<String, Object?>? body, bool auth) async {
    var response = await _once(method, path, body, auth);
    final access = tokens;
    if (response.statusCode == 401 && auth && access != null && await access.refreshTokens()) {
      response = await _once(method, path, body, auth);
    }
    return _unwrap(response);
  }

  Future<http.Response> _once(String method, String path, Map<String, Object?>? body, bool auth) async {
    final request = http.Request(method, Uri.parse('$_base$path'))..headers['accept'] = 'application/json';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final token = auth ? tokens?.accessToken : null;
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    try {
      final streamed = await _http.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw const NetworkError('The server took too long to answer.');
    } on http.ClientException catch (error) {
      // Socket failures arrive as ClientException on every platform, web included.
      throw NetworkError(error.message);
    }
  }

  Object? _unwrap(http.Response response) {
    Object? message;
    try {
      final decoded = jsonDecode(response.body);
      message = decoded is Map<String, dynamic> ? decoded['message'] : decoded;
    } on FormatException {
      message = null;
    }
    final status = response.statusCode;
    if (status >= 200 && status < 300) return message;
    final text = message is String ? message : 'HTTP $status';
    throw switch (status) {
      400 => BadRequest(text),
      401 => Unauthorized(text),
      404 => NotFound(text),
      409 => Conflict(text),
      _ => ServerError(text),
    };
  }
}
