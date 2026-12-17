import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show CaseInsensitiveMap, parseHttpDate;

import 'api_diagnostics.dart';
import 'api_exception.dart';

const _httpTraceEnabled = kApiDiagnosticsEnabled;

/// "The recording upload failed. Please try again.", one of the few user-visible strings this
/// client synthesizes itself rather than relays from the server. [ApiClient] is plain Dart with no
/// [BuildContext] to read `AppLocalizations` from, so the caller gives it the interface language's
/// code instead (see [ApiClient.localeCode]), and this switch is kept in step with the ARB
/// catalogs by hand.
String uploadFailedMessage(String localeCode) => switch (localeCode) {
  'ko' => '녹음 업로드에 실패했습니다. 다시 시도해 주세요.',
  'es' => 'No se pudo subir la grabación. Inténtalo de nuevo.',
  'tl' => 'Nabigo ang pag-upload ng rekording. Subukan ulit.',
  'ja' => '録音のアップロードに失敗しました。もう一度お試しください。',
  _ => 'The recording upload failed. Please try again.',
};

/// "Please wait a moment and try again.", for the same reason as [uploadFailedMessage]: the
/// server's own 429 response carried no message to relay.
String rateLimitedDefaultMessage(String localeCode) => switch (localeCode) {
  'ko' => '잠시 후 다시 시도해 주세요.',
  'es' => 'Espera un momento e inténtalo de nuevo.',
  'tl' => 'Maghintay sandali at subukan ulit.',
  'ja' => '少し待ってからもう一度お試しください。',
  _ => 'Please wait a moment and try again.',
};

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
class ApiBinaryResponse {
  const ApiBinaryResponse({required this.bytes, this.contentType});

  final Uint8List bytes;
  final String? contentType;
}

class _RequestDeadline {
  _RequestDeadline(this.limit) : _elapsed = Stopwatch()..start();

  final Duration limit;
  final Stopwatch _elapsed;

  Duration remaining() {
    final duration = limit - _elapsed.elapsed;
    if (duration <= Duration.zero) {
      throw TimeoutException('Request deadline expired.');
    }
    return duration;
  }

  bool get expired => _elapsed.elapsed >= limit;
}

class ApiClient {
  ApiClient(
    this._http, {
    required String baseUrl,
    this.timeout = const Duration(seconds: 10),
    ApiDiagnosticCollector? diagnostics,
    String Function()? localeCode,
  }) : _base = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       _diagnostics = _httpTraceEnabled
           ? diagnostics ?? apiDiagnosticCollector
           : null,
       _localeCode = localeCode ?? (() => 'en');

  final http.Client _http;
  final String _base;
  final Duration timeout;
  final ApiDiagnosticCollector? _diagnostics;

  /// The interface language's code, for the few messages this client must word itself (see
  /// [uploadFailedMessage], [rateLimitedDefaultMessage]) rather than relay from the server.
  /// Defaults to English when the caller gives none (most tests).
  final String Function() _localeCode;

  /// Used by calls made with `auth: true`. Set once the session exists.
  TokenAccess? tokens;

  /// Resolves a relative API path, while keeping already absolute (for example, signed) URLs
  /// intact.
  String resolve(String path) {
    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme && uri.hasAuthority) return path;
    final base = Uri.parse(_base);
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    final pathOnly = uri?.path ?? path;
    if (basePath.isNotEmpty &&
        (pathOnly == basePath || pathOnly.startsWith('$basePath/'))) {
      return '${base.origin}$path';
    }
    return '$_base${path.startsWith('/') ? path : '/$path'}';
  }

  /// Whether a URL belongs to the configured API origin and base path.
  bool isApiUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return true;
    final base = Uri.parse(_base);
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return uri.scheme == base.scheme &&
        uri.host == base.host &&
        uri.port == base.port &&
        (basePath.isEmpty ||
            uri.path == basePath ||
            uri.path.startsWith('$basePath/'));
  }

  /// [envelope] false returns the whole body, for routes that do not wrap it in `{message}`.
  Future<Object?> get(String path, {bool auth = false, bool envelope = true}) =>
      _send('GET', path, auth: auth, envelope: envelope);

  Future<Object?> post(
    String path, {
    Map<String, Object?>? body,
    bool auth = false,
  }) => _send('POST', path, json: body, auth: auth);

  Future<Object?> put(
    String path, {
    Map<String, Object?>? body,
    bool auth = false,
  }) => _send('PUT', path, json: body, auth: auth);

  Future<Object?> patch(
    String path, {
    Map<String, Object?>? body,
    bool auth = false,
  }) => _send('PATCH', path, json: body, auth: auth);

  Future<Object?> delete(String path, {bool auth = false}) =>
      _send('DELETE', path, auth: auth);

  /// Posts [bytes] as the body, such as a recording (`audio/wav`). [headers] adds to, and never
  /// replaces, the method's own headers (content-type, authorization): use it for extra metadata
  /// that must not go in the URL, such as prayer text percent-encoded into a request header.
  Future<Object?> postBytes(
    String path,
    List<int> bytes, {
    required String contentType,
    bool auth = false,
    Map<String, String>? headers,
  }) => _send(
    'POST',
    path,
    bytes: bytes,
    contentType: contentType,
    auth: auth,
    headers: headers,
    limit: const Duration(seconds: 60),
  );

  Future<void> uploadPresigned(
    Uri url,
    Map<String, String> fields,
    List<int> bytes,
  ) async {
    final request = http.MultipartRequest('POST', url)
      ..fields.addAll(fields)
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'recording'),
      );
    try {
      final response = await _http
          .send(request)
          .timeout(const Duration(seconds: 60));
      _traceRequestStatus('POST', url, response.statusCode, redactUrl: true);
      await response.stream.drain<void>().timeout(const Duration(seconds: 60));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ServerError(uploadFailedMessage(_localeCode()));
      }
    } on TimeoutException {
      _diagnostics?.recordFailure(
        method: 'POST',
        url: url.toString(),
        error: 'Request timed out',
        redactUrl: true,
      );
      throw const NetworkError('The recording upload timed out.');
    } on http.ClientException {
      _diagnostics?.recordFailure(
        method: 'POST',
        url: url.toString(),
        error: 'Connection failed',
        redactUrl: true,
      );
      throw const NetworkError('Could not connect to recording storage.');
    }
  }

  /// GETs a large response, reporting how much has arrived (0 to 1) when the size is known.
  Future<Object?> download(
    String path, {
    bool auth = false,
    void Function(double progress)? onProgress,
  }) => _send(
    'GET',
    path,
    auth: auth,
    onProgress: onProgress,
    limit: const Duration(minutes: 3),
  );

  /// A GET that sends [etag] as `If-None-Match`. Returns null when the server answers 304 (nothing
  /// changed), else the unwrapped `message` with the response's own ETag.
  Future<({Object? body, String? etag})?> getIfChanged(
    String path, {
    String? etag,
    bool auth = false,
  }) async {
    final response = await _sendResponse(
      'GET',
      path,
      auth: auth,
      limit: timeout,
      headers: etag == null ? null : {'if-none-match': etag},
    );
    if (response.statusCode == 304) return null;
    final body = _unwrap(response);
    return (body: body, etag: response.headers['etag']);
  }

  /// Fetches authenticated binary content using the same bearer and one-time 401 refresh flow as
  /// JSON calls. [url] must resolve to this API's origin so credentials are never sent elsewhere.
  Future<ApiBinaryResponse> getBytesFromUrl(
    String url, {
    bool auth = false,
    Duration limit = const Duration(seconds: 60),
  }) async {
    final path = _pathForResolvedUrl(url);
    final response = await _sendResponse(
      'GET',
      path,
      auth: auth,
      accept: '*/*',
      totalLimit: limit,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      _unwrap(response);
      throw StateError('Unreachable: failed API responses must throw.');
    }
    return ApiBinaryResponse(
      bytes: response.bodyBytes,
      contentType: response.headers['content-type'],
    );
  }

  String _pathForResolvedUrl(String url) {
    final uri = Uri.parse(url);
    if (!uri.hasScheme || !uri.hasAuthority) return url;
    final base = Uri.parse(_base);
    if (uri.scheme != base.scheme ||
        uri.host != base.host ||
        uri.port != base.port) {
      throw ArgumentError.value(
        url,
        'url',
        'Must use the configured API origin.',
      );
    }
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    if (basePath.isNotEmpty &&
        uri.path != basePath &&
        !uri.path.startsWith('$basePath/')) {
      throw ArgumentError.value(
        url,
        'url',
        'Must use the configured API base path.',
      );
    }
    final path = basePath.isEmpty
        ? uri.path
        : uri.path.substring(basePath.length);
    return Uri(
      path: path.isEmpty ? '/' : path,
      query: uri.hasQuery ? uri.query : null,
    ).toString();
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, Object?>? json,
    List<int>? bytes,
    String? contentType,
    bool auth = false,
    bool envelope = true,
    Duration? limit,
    Map<String, String>? headers,
    void Function(double progress)? onProgress,
  }) async {
    final response = await _sendResponse(
      method,
      path,
      json: json,
      bytes: bytes,
      contentType: contentType,
      auth: auth,
      limit: limit ?? timeout,
      headers: headers,
      onProgress: onProgress,
    );
    return _unwrap(response, envelope: envelope);
  }

  Future<http.Response> _sendResponse(
    String method,
    String path, {
    Map<String, Object?>? json,
    List<int>? bytes,
    String? contentType,
    bool auth = false,
    String accept = 'application/json',
    Duration? limit,
    Duration? totalLimit,
    Map<String, String>? headers,
    void Function(double progress)? onProgress,
  }) async {
    final deadline = totalLimit == null ? null : _RequestDeadline(totalLimit);
    Duration requestLimit() {
      if (deadline == null) {
        return limit ?? timeout;
      }
      try {
        return deadline.remaining();
      } on TimeoutException {
        throw const NetworkError('The server took too long to answer.');
      }
    }

    Future<http.Response> once() => _once(
      method,
      path,
      json: json,
      bytes: bytes,
      contentType: contentType,
      auth: auth,
      accept: accept,
      limit: requestLimit(),
      headers: headers,
      onProgress: onProgress,
      deadline: deadline,
    );

    Future<http.Response> tracedOnce() async {
      try {
        return await once();
      } catch (_) {
        _diagnostics?.recordFailure(
          method: method,
          url: '$_base$path',
          error: 'Request failed',
        );
        rethrow;
      }
    }

    var response = await tracedOnce();
    _traceResponse(method, path, response);
    final access = tokens;
    if (response.statusCode == 401 && auth && access != null) {
      bool refreshed;
      if (deadline == null) {
        refreshed = await access.refreshTokens();
      } else {
        try {
          refreshed = await access.refreshTokens().timeout(requestLimit());
        } on TimeoutException {
          throw const NetworkError('The server took too long to answer.');
        }
        requestLimit();
      }
      if (refreshed) {
        response = await tracedOnce();
        _traceResponse(method, path, response);
      }
    }
    return response;
  }

  void _traceResponse(String method, String path, http.Response response) {
    if (!_httpTraceEnabled) return;
    _traceRequestStatus(method, Uri.parse('$_base$path'), response.statusCode);
  }

  void _traceRequestStatus(
    String method,
    Uri uri,
    int statusCode, {
    bool redactUrl = false,
  }) {
    if (!_httpTraceEnabled) return;
    final safeUrl = sanitizeDiagnosticUrl(
      uri.toString(),
      redactUrl: redactUrl,
    );
    debugPrint('API_HTTP_TRACE $method $safeUrl -> $statusCode');
    _diagnostics?.recordResponse(
      method: method,
      url: uri.toString(),
      statusCode: statusCode,
      error: statusCode >= 400 ? 'HTTP response' : null,
      redactUrl: redactUrl,
    );
  }

  Future<http.Response> _once(
    String method,
    String path, {
    required Map<String, Object?>? json,
    required List<int>? bytes,
    required String? contentType,
    required bool auth,
    required String accept,
    required Duration limit,
    required void Function(double progress)? onProgress,
    Map<String, String>? headers,
    _RequestDeadline? deadline,
  }) async {
    final abort = deadline == null ? null : Completer<void>();
    final http.Request request = abort == null
        ? http.Request(method, Uri.parse('$_base$path'))
        : http.AbortableRequest(
            method,
            Uri.parse('$_base$path'),
            abortTrigger: abort.future,
          );
    request.headers['accept'] = accept;
    if (json != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(json);
    } else if (bytes != null) {
      request.headers['content-type'] =
          contentType ?? 'application/octet-stream';
      request.bodyBytes = bytes;
    }
    final token = auth ? tokens?.accessToken : null;
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (headers != null) request.headers.addAll(headers);
    if (abort != null && deadline != null) {
      return _sendWithOverallDeadline(request, abort, deadline, onProgress);
    }
    try {
      final streamed = await _http.send(request).timeout(limit);
      if (onProgress == null) {
        return await http.Response.fromStream(streamed).timeout(limit);
      }
      return await _collect(streamed, onProgress).timeout(limit);
    } on TimeoutException {
      throw const NetworkError('The server took too long to answer.');
    } on http.ClientException catch (error) {
      // Socket failures arrive as ClientException on every platform, web included.
      throw NetworkError(error.message);
    }
  }

  Future<http.Response> _sendWithOverallDeadline(
    http.Request request,
    Completer<void> abort,
    _RequestDeadline deadline,
    void Function(double progress)? onProgress,
  ) async {
    StreamIterator<List<int>>? body;

    Future<void> cancelRequest() async {
      await body?.cancel();
      if (!abort.isCompleted) {
        abort.complete();
      }
    }

    try {
      final streamed = await _http.send(request).timeout(deadline.remaining());
      final bytes = <int>[];
      body = StreamIterator<List<int>>(streamed.stream);
      while (await body.moveNext().timeout(deadline.remaining())) {
        final chunk = body.current;
        bytes.addAll(chunk);
        final size = streamed.contentLength;
        if (size != null && size > 0) {
          onProgress?.call((bytes.length / size).clamp(0.0, 1.0));
        }
      }
      if (deadline.expired) {
        throw TimeoutException('Request deadline expired.');
      }
      onProgress?.call(1);
      return http.Response.bytes(
        bytes,
        streamed.statusCode,
        headers: streamed.headers,
        request: streamed.request,
      );
    } on TimeoutException {
      await cancelRequest();
      throw const NetworkError('The server took too long to answer.');
    } on http.ClientException catch (error) {
      if (deadline.expired) {
        await cancelRequest();
        throw const NetworkError('The server took too long to answer.');
      }
      throw NetworkError(error.message);
    } finally {
      await body?.cancel();
    }
  }

  static Future<http.Response> _collect(
    http.StreamedResponse streamed,
    void Function(double) onProgress,
  ) async {
    final total = streamed.contentLength;
    final body = <int>[];
    await for (final chunk in streamed.stream) {
      body.addAll(chunk);
      if (total != null && total > 0) {
        onProgress((body.length / total).clamp(0.0, 1.0));
      }
    }
    onProgress(1);
    return http.Response.bytes(
      body,
      streamed.statusCode,
      headers: streamed.headers,
      request: streamed.request,
    );
  }

  static DateTime? _retryAt(Map<String, String> headers) {
    final header = CaseInsensitiveMap.from(headers)['retry-after'];
    if (header == null) return null;
    final value = header.trim();
    if (RegExp(r'^\d+$').hasMatch(value)) {
      final seconds = int.tryParse(value);
      // Ignore delays outside DateTime's representable range.
      final now = clock.now().toUtc();
      final maxSeconds =
          (8640000000000000 - now.millisecondsSinceEpoch) ~/ 1000;
      if (seconds == null || seconds > maxSeconds) return null;
      return now.add(Duration(seconds: seconds));
    }
    try {
      return parseHttpDate(value);
    } on FormatException {
      return null;
    }
  }

  Object? _unwrap(http.Response response, {bool envelope = true}) {
    Object? decoded;
    Object? message;
    String? code;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
      message = decoded is Map<String, dynamic> ? decoded['message'] : decoded;
      if (decoded is Map<String, dynamic> && decoded['code'] is String) {
        code = decoded['code'] as String;
      }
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
      429 => RateLimited(
        message is String ? message : rateLimitedDefaultMessage(_localeCode()),
        code,
        _retryAt(response.headers),
      ),
      _ => ServerError(text, code),
    };
  }
}
