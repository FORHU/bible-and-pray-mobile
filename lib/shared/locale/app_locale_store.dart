import 'package:flutter/foundation.dart';

import 'app_locale.dart';
import 'app_locale_preferences.dart';

/// The app's own interface-language preference: which language buttons, labels and dialogs show
/// in. Defaults to [AppLocale.fallback] (English) until a saved choice loads, and falls back to
/// it again for any key a catalog is missing. Independent of the country and the Bible's reading
/// language: setting this one never touches either of the other two.
class AppLocaleStore extends ChangeNotifier {
  AppLocaleStore({AppLocalePreferences? preferences}) : _preferences = preferences ?? MemoryAppLocalePreferences();

  final AppLocalePreferences _preferences;
  AppLocale _language = AppLocale.fallback;
  bool _isLoaded = false;

  AppLocale get language => _language;
  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    if (_isLoaded) return;
    final saved = AppLocale.byCode(await _preferences.readLanguageCode());
    if (saved != null) _language = saved;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLocale language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    await _preferences.writeLanguageCode(language.code);
  }
}
