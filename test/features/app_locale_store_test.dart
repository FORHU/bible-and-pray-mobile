import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:biblenprayer/shared/locale/app_locale_preferences.dart';
import 'package:biblenprayer/shared/locale/app_locale_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryAppLocalePreferences prefs;
  late AppLocaleStore store;

  setUp(() {
    prefs = MemoryAppLocalePreferences();
    store = AppLocaleStore(preferences: prefs);
  });

  test('defaults to English until a saved choice loads', () async {
    expect(store.language, AppLocale.english);
    expect(store.isLoaded, isFalse);

    await store.load();

    expect(store.isLoaded, isTrue);
    expect(store.language, AppLocale.english);
  });

  test('a saved interface language loads in place of the default', () async {
    await prefs.writeLanguageCode('ko');

    await store.load();

    expect(store.language, AppLocale.korean);
  });

  test('an unrecognized saved code falls back to English rather than crashing', () async {
    await prefs.writeLanguageCode('xx');

    await store.load();

    expect(store.language, AppLocale.english);
  });

  test('choosing a language notifies and persists it', () async {
    var notified = false;
    store.addListener(() => notified = true);

    await store.setLanguage(AppLocale.japanese);

    expect(notified, isTrue);
    expect(store.language, AppLocale.japanese);
    expect(await prefs.readLanguageCode(), 'ja');
  });

  test('setting the same language again does not notify', () async {
    await store.setLanguage(AppLocale.spanish);
    var notified = false;
    store.addListener(() => notified = true);

    await store.setLanguage(AppLocale.spanish);

    expect(notified, isFalse);
  });
}
