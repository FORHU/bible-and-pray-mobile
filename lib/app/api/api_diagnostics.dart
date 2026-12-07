import 'package:flutter/foundation.dart';

/// API diagnostics are available only in builds that opt in with
/// `--dart-define=API_HTTP_TRACE=true`.
const bool kApiDiagnosticsEnabled = bool.fromEnvironment('API_HTTP_TRACE');

const int apiDiagnosticHistoryLimit = 100;

/// A single sanitized request result. Instances are created by [ApiDiagnosticCollector].
@immutable
class ApiDiagnosticEntry {
  const ApiDiagnosticEntry._({
    required this.timestamp,
    required this.method,
    required this.url,
    required this.statusCode,
    required this.error,
  });

  final DateTime timestamp;
  final String method;
  final String url;
  final int? statusCode;

  /// A short, allowlisted error category. Never contains server or exception text.
  final String? error;

  String get shareLine {
    final status = statusCode?.toString() ?? 'no response';
    final errorText = error == null ? '' : ' ($error)';
    return '${timestamp.toIso8601String()} $method $url -> $status$errorText';
  }
}

/// Holds a small, in-memory list of sanitized request results.
///
/// Request and response bodies, headers, and raw exception messages are never accepted by this
/// collector.
class ApiDiagnosticCollector extends ChangeNotifier {
  ApiDiagnosticCollector({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final List<ApiDiagnosticEntry> _entries = [];

  List<ApiDiagnosticEntry> get entries => List.unmodifiable(_entries);

  String get shareText => _entries.isEmpty
      ? ''
      : [
          'BibleNPrayer API diagnostics',
          for (final entry in _entries) entry.shareLine,
        ].join('\n');

  void recordResponse({
    required String method,
    required String url,
    required int statusCode,
    String? error,
    bool redactUrl = false,
  }) {
    _record(
      method: method,
      url: sanitizeDiagnosticUrl(url, redactUrl: redactUrl),
      statusCode: statusCode,
      error: _safeError(error),
    );
  }

  void recordFailure({
    required String method,
    required String url,
    required String error,
    bool redactUrl = false,
  }) {
    _record(
      method: method,
      url: sanitizeDiagnosticUrl(url, redactUrl: redactUrl),
      statusCode: null,
      error: _safeError(error) ?? 'Request failed',
    );
  }

  void _record({
    required String method,
    required String url,
    required int? statusCode,
    required String? error,
  }) {
    _entries.add(
      ApiDiagnosticEntry._(
        timestamp: _now().toUtc(),
        method: _safeMethod(method),
        url: url,
        statusCode: statusCode,
        error: error,
      ),
    );
    if (_entries.length > apiDiagnosticHistoryLimit) {
      _entries.removeRange(0, _entries.length - apiDiagnosticHistoryLimit);
    }
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }

  static String _safeMethod(String method) {
    final normalized = method.toUpperCase();
    return const {
          'GET',
          'POST',
          'PUT',
          'PATCH',
          'DELETE',
          'HEAD',
        }.contains(normalized)
        ? normalized
        : 'HTTP';
  }

  static String? _safeError(String? error) => switch (error) {
    'HTTP response' => 'HTTP response',
    'Request timed out' => 'Request timed out',
    'Connection failed' => 'Connection failed',
    'Request failed' => 'Request failed',
    _ => null,
  };
}

/// The shared in-memory history used by the API client and diagnostic screen.
final apiDiagnosticCollector = ApiDiagnosticCollector();

/// Returns a URL suitable for a user-shared diagnostic report.
///
/// Query parameter values and unknown path segments are hidden. Upload URLs containing signing
/// parameters are replaced completely so no object key, signature, or credential can escape.
String sanitizeDiagnosticUrl(String value, {bool redactUrl = false}) {
  if (redactUrl) return 'external upload URL redacted';

  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme || !uri.hasAuthority) return 'URL redacted';
  if (_hasSigningQuery(uri)) return 'external upload URL redacted';

  final path = uri.pathSegments.map(_safePathSegment).join('/');
  final query = uri.queryParametersAll;
  final queryParameters = <String, List<String>>{};
  var unknownParameter = 0;
  for (final entry in query.entries) {
    final key = _safeQueryKey(entry.key)
        ? entry.key
        : 'parameter${unknownParameter++}';
    queryParameters[key] = List.filled(entry.value.length, '<redacted>');
  }
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: path,
    queryParameters: query.isEmpty ? null : queryParameters,
  ).toString();
}

const _safePathSegments = {
  'api',
  'v1',
  'auth',
  'register',
  'login',
  'logout',
  'refresh',
  'password',
  'reset',
  'verify',
  'me',
  'profile',
  'prayers',
  'requests',
  'voice',
  'partners',
  'pray',
  'history',
  'rounds',
  'circles',
  'bible',
  'editions',
  'books',
  'chapters',
  'verses',
  'voice-overs',
  'audio',
  'reading',
  'progress',
  'library',
  'points',
  'transactions',
  'purchases',
  'staff',
  'admin',
  'moderation',
  'users',
  'upload',
  'complete',
  'finalize',
  'download',
  'queue',
  'comments',
};

const _safeQueryKeys = {
  'title',
  'category',
  'anonymous',
  'page',
  'limit',
  'offset',
  'cursor',
  'roundid',
  'sort',
  'order',
  'edition',
  'book',
  'chapter',
  'language',
  'locale',
  'search',
  'query',
  'q',
};

bool _safeQueryKey(String key) => _safeQueryKeys.contains(key.toLowerCase());

String _safePathSegment(String segment) {
  if (segment.isEmpty || _safePathSegments.contains(segment.toLowerCase())) {
    return segment;
  }
  return '{redacted}';
}

bool _hasSigningQuery(Uri uri) {
  const signingKeys = {
    'signature',
    'sig',
    'token',
    'access_token',
    'credential',
    'policy',
    'x-amz-signature',
    'x-amz-credential',
    'x-amz-security-token',
    'x-goog-signature',
    'googleaccessid',
    'awsaccesskeyid',
  };
  return uri.queryParameters.keys.any(
    (key) => signingKeys.contains(key.toLowerCase()),
  );
}
