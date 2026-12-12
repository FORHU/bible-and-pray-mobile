import 'package:flutter/foundation.dart';

import 'region.dart';
import 'region_preferences.dart';

/// The app's own country preference: an app-wide setting, not the profile's free-text
/// `Account.country`, and independent of the Bible's chosen language. Defaults to
/// [kDefaultRegion] until a saved choice loads.
class RegionStore extends ChangeNotifier {
  RegionStore({RegionPreferences? preferences}) : _preferences = preferences ?? MemoryRegionPreferences();

  final RegionPreferences _preferences;
  Region _country = kDefaultRegion;
  bool _isLoaded = false;

  Region get country => _country;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    if (_isLoaded) return;
    final saved = await _preferences.readCountry();
    final match = kRegions.where((r) => r.code == saved);
    if (match.isNotEmpty) _country = match.first;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setCountry(Region region) async {
    if (region.code == _country.code) return;
    _country = region;
    notifyListeners();
    await _preferences.writeCountry(region.code);
  }
}
