import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the chosen interface language between launches. Mirrors `RegionPreferences` and
/// `BiblePreferences`, but under its own key: it must never collide with, or be confused for,
/// either the country preference or the Bible's reading language.
abstract interface class AppLocalePreferences {
  Future<String?> readLanguageCode();

  Future<void> writeLanguageCode(String code);
}

class MemoryAppLocalePreferences implements AppLocalePreferences {
  String? _code;

  @override
  Future<String?> readLanguageCode() async => _code;

  @override
  Future<void> writeLanguageCode(String code) async => _code = code;
}

/// On the device (shared preferences: user defaults, Android preferences, browser storage).
class DeviceAppLocalePreferences implements AppLocalePreferences {
  static const _key = 'app.interfaceLanguage';

  @override
  Future<String?> readLanguageCode() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> writeLanguageCode(String code) async => (await SharedPreferences.getInstance()).setString(_key, code);
}
