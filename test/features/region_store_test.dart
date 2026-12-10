import 'package:biblenprayer/shared/region/region.dart';
import 'package:biblenprayer/shared/region/region_preferences.dart';
import 'package:biblenprayer/shared/region/region_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryRegionPreferences prefs;
  late RegionStore store;

  setUp(() {
    prefs = MemoryRegionPreferences();
    store = RegionStore(preferences: prefs);
  });

  test('defaults to the Philippines until a saved choice loads', () async {
    expect(store.country, kDefaultRegion);
    expect(store.isLoaded, isFalse);

    await store.load();

    expect(store.isLoaded, isTrue);
    expect(store.country, kDefaultRegion);
  });

  test('a saved country loads in place of the default', () async {
    await prefs.writeCountry('JP');

    await store.load();

    expect(store.country.code, 'JP');
  });

  test('choosing a country notifies and persists it', () async {
    var notified = false;
    store.addListener(() => notified = true);

    await store.setCountry(kRegions.firstWhere((r) => r.code == 'DE'));

    expect(notified, isTrue);
    expect(store.country.code, 'DE');
    expect(await prefs.readCountry(), 'DE');
  });

  group('kRegions', () {
    test('offers every country, not a short hand-picked list', () {
      expect(kRegions.length, greaterThan(150));
      expect(kRegions.map((r) => r.code).toSet().length, kRegions.length);
    });

    test("the flag is built from the code's two letters, not stored separately", () {
      expect(kRegions.firstWhere((r) => r.code == 'PH').flag, '🇵🇭');
      expect(kRegions.firstWhere((r) => r.code == 'JP').flag, '🇯🇵');
      expect(kRegions.firstWhere((r) => r.code == 'DE').flag, '🇩🇪');
    });
  });
}
