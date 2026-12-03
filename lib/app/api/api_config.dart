import 'package:flutter/foundation.dart';

/// Where the API lives. Pass `--dart-define=API_BASE_URL=https://…/api` to override.
abstract final class ApiConfig {
  static const _fromBuild = String.fromEnvironment('API_BASE_URL');

  /// The build's URL, else the local API: `10.0.2.2` is the Android emulator's name for this
  /// computer; web, the iOS simulator and desktop reach it as `localhost`.
  static String get baseUrl {
    if (_fromBuild.isNotEmpty) return _fromBuild;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:3001/api';
    return 'http://localhost:3001/api';
  }
}
