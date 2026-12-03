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

/// JSON over HTTP to bible-and-pray-api. Response bodies are `{"message": …}` (with a `code` when
/// a request broke a rule); calls return the unwrapped `message` or throw an [ApiException]. The
/// scripture routes answer with bare JSON: read those with `envelope: false`.
class ApiClient {
  ApiClient(this._http, {required String baseUrl, this.timeout = const Duration(seconds: 10)})
    : _base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;

  final http.Client _http;
  final String _base;
  final Duration timeout;

  /// Used by calls made with `auth: true`. Set once the session exists.
  TokenAccess? tokens;

  /// The absolute URL of an API [path], such as a voice-over's `/v1/voice-overs/…/audio`.
  String resolve(String path) => '$_base$path';

  /// [envelope] false returns the whole body, for routes that do not wrap it in `{message}`.
  Future<Object?> get(String path, {bool auth = false, bool envelope = true}) => _send('GET', path, auth: auth, envelope: envelope);

  Future<Object?> post(String path, {Map<String, Object?>? body, bool auth = false}) =>
      _send('POST', path, json: body, auth: auth);

  Future<Object?> put(String path, {Map<String, Object?>? body, bool auth = false}) =>
      _send('PUT', path, json: body, auth: auth);

  Future<Object?> delete(String path, {bool auth = false}) => _send('DELETE', path, auth: auth);

  /// Posts [bytes] as the body, such as a recording (`audio/wav`).
  Future<Object?> postBytes(String path, List<int> bytes, {required String contentType, bool auth = false}) =>
      _send('POST', path, bytes: bytes, contentType: contentType, auth: auth, limit: const Duration(seconds: 60));

  /// GETs a large response, reporting how much has arrived (0 to 1) when the size is known.
  Future<Object?> download(String path, {bool auth = false, void Function(double progress)? onProgress}) =>
      _send('GET', path, auth: auth, onProgress: onProgress, limit: const Duration(minutes: 3));

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? json,
    List<int>? bytes,
    String? contentType,
    bool auth = false,
    bool envelope = true,
    Duration? limit,
    void Function(double progress)? onProgress,
  }) async {
    Future<http.Response> once() =>
        _once(method, path, json: json, bytes: bytes, contentType: contentType, auth: auth, limit: limit ?? timeout, onProgress: onProgress);
    var response = await once();
    final access = tokens;
    if (response.statusCode == 401 && auth && access != null && await access.refreshTokens()) {
      response = await once();
    }
    return _unwrap(response, envelope: envelope);
  }

  Future<http.Response> _once(
    String method,
    String path, {
    required Map<String, Object?>? json,
    required List<int>? bytes,
    required String? contentType,
    required bool auth,
    required Duration limit,
    required void Function(double progress)? onProgress,
  }) async {
    final request = http.Request(method, Uri.parse('$_base$path'))..headers['accept'] = 'application/json';
    if (json != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(json);
    } else if (bytes != null) {
      request.headers['content-type'] = contentType ?? 'application/octet-stream';
      request.bodyBytes = bytes;
    }
    final token = auth ? tokens?.accessToken : null;
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    try {
      final streamed = await _http.send(request).timeout(limit);
      if (onProgress == null) return await http.Response.fromStream(streamed).timeout(limit);
      return await _collect(streamed, onProgress).timeout(limit);
    } on TimeoutException {
      throw const NetworkError('The server took too long to answer.');
    } on http.ClientException catch (error) {
      // Socket failures arrive as ClientException on every platform, web included.
      throw NetworkError(error.message);
    }
  }

  static Future<http.Response> _collect(http.StreamedResponse streamed, void Function(double) onProgress) async {
    final total = streamed.contentLength;
    final body = <int>[];
    await for (final chunk in streamed.stream) {
      body.addAll(chunk);
      if (total != null && total > 0) onProgress((body.length / total).clamp(0.0, 1.0));
    }
    onProgress(1);
    return http.Response.bytes(body, streamed.statusCode, headers: streamed.headers, request: streamed.request);
  }

  Object? _unwrap(http.Response response, {bool envelope = true}) {
    Object? decoded;
    Object? message;
    String? code;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
      message = decoded is Map<String, dynamic> ? decoded['message'] : decoded;
      if (decoded is Map<String, dynamic> && decoded['code'] is String) code = decoded['code'] as String;
    } on FormatException {
      message = null;
    }
    final status = response.statusCode;
    if (status >= 200 && status < 300) return envelope ? message : decoded;
    final text = message is String ? message : 'HTTP $status';
    throw switch (status) {
      400 || 413 => BadRequest(text, code),
      401 => Unauthorized(text, code),
      403 => Forbidden(text, code),
      404 => NotFound(text, code),
      409 => Conflict(text, code),
      _ => ServerError(text, code),
    };
  }
}
