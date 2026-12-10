import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the chosen country between launches. Mirrors `BiblePreferences`, but for a
/// preference the Bible store has no part in.
abstract interface class RegionPreferences {
  Future<String?> readCountry();

  Future<void> writeCountry(String code);
}

class MemoryRegionPreferences implements RegionPreferences {
  String? _code;

  @override
  Future<String?> readCountry() async => _code;

  @override
  Future<void> writeCountry(String code) async => _code = code;
}

/// On the device (shared preferences: user defaults, Android preferences, browser storage).
class DeviceRegionPreferences implements RegionPreferences {
  static const _key = 'app.country';

  @override
  Future<String?> readCountry() async => (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> writeCountry(String code) async => (await SharedPreferences.getInstance()).setString(_key, code);
}
