import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the chosen translation between launches.
abstract interface class BiblePreferences {
  Future<String?> readVersion();

  Future<void> writeVersion(String version);
}

class MemoryBiblePreferences implements BiblePreferences {
  String? _version;

  @override
  Future<String?> readVersion() async => _version;

  @override
  Future<void> writeVersion(String version) async => _version = version;
}

/// On the device (shared preferences: user defaults, Android preferences, browser storage).
class DeviceBiblePreferences implements BiblePreferences {
  static const _key = 'bible.version';

  @override
  Future<String?> readVersion() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> writeVersion(String version) async => (await SharedPreferences.getInstance()).setString(_key, version);
}
