import 'dart:ui' show Locale;

/// The app's interface language: the chrome (buttons, labels, navigation, dialogs), never the
/// Bible's own text. Independent of both the country ([RegionStore]) and the Bible's reading
/// language ([BibleStore.language]): changing one must never change another.
enum AppLocale {
  english('en', 'English'),
  korean('ko', '한국어'),
  spanish('es', 'Español'),
  tagalog('tl', 'Tagalog'),
  japanese('ja', '日本語');

  const AppLocale(this.code, this.nativeName);

  /// The BCP-47 language code, and this app's [Locale.languageCode].
  final String code;

  /// How this language names itself, for the picker.
  final String nativeName;

  Locale get locale => Locale(code);

  /// English is this app's default and fallback: the first unresolved locale, and what every
  /// catalog falls back to for a key it does not have.
  static const fallback = AppLocale.english;

  static AppLocale? byCode(String? code) {
    for (final value in AppLocale.values) {
      if (value.code == code) return value;
    }
    return null;
  }
}
