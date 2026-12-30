import 'dart:ui' show TextDirection;

import '../../../l10n/gen/app_localizations.dart';

/// Whether a translation's [attribution] calls it a draft: not approved by a reviewer yet. The API
/// opens such a credit with "Draft", until the translation is approved.
bool isDraftAttribution(String? attribution) =>
    (attribution ?? '').trimLeft().toLowerCase().startsWith('draft');

/// A translation's [name], followed by "Draft" when it is one: "OAT · Draft". A name that says
/// draft itself ("TL-DRAFT") is not told twice.
String nameWithDraft(
  String name, {
  required bool isDraft,
  required AppLocalizations l10n,
}) => isDraft && !name.toLowerCase().contains('draft')
    ? '$name · ${l10n.tagDraft}'
    : name;

/// A translation of the Bible in one language, and how far its current round of voices has come.
/// When every verse has a voice that Bible is finished and a new round starts at Genesis 1:1.
class Edition {
  const Edition({
    required this.id,
    required this.language,
    required this.languageCode,
    required this.translation,
    required this.name,
    this.attribution = '',
    this.voicedVerses = 0,
    this.totalVerses = defaultTotalVerses,
    this.finished = 0,
    this.textDirection = TextDirection.ltr,
    this.offlineVoices = false,
  });

  /// `/v1/bible/versions` row, with the voiced count from `/progress` when known.
  factory Edition.fromJson(
    Map<String, dynamic> json, {
    int voicedVerses = 0,
    int? totalVerses,
  }) => Edition(
    id: json['id'] as String,
    language: json['language'] as String,
    languageCode: json['languageCode'] as String? ?? '',
    translation: json['abbreviation'] as String? ?? json['id'] as String,
    name: json['name'] as String,
    attribution: json['attribution'] as String? ?? '',
    textDirection: json['textDirection'] == 'rtl'
        ? TextDirection.rtl
        : TextDirection.ltr,
    voicedVerses: voicedVerses,
    totalVerses: totalVerses ?? defaultTotalVerses,
    offlineVoices: json['offlineVoices'] == true,
  );

  static const defaultTotalVerses = 31102;

  /// The API's version id, such as `en-asv`.
  final String id;

  /// "English", "Deutsch".
  final String language;
  final String languageCode;

  /// The short name: "ASV".
  final String translation;

  /// "American Standard Version (1901)".
  final String name;
  final String attribution;

  /// Which way the scripture runs: right to left for Arabic.
  final TextDirection textDirection;

  /// Whether this translation's voices can be downloaded with a book for offline listening. The
  /// server keeps it off until the translation's rights are checked.
  final bool offlineVoices;

  final int voicedVerses;
  final int totalVerses;

  /// Rounds completed. Counted by the server once rounds exist; 0 until then.
  final int finished;

  /// Not approved by a reviewer yet.
  bool get isDraft => isDraftAttribution(attribution);

  /// "ASV", or "OAT · Draft" while the translation is a draft.
  String shortName(AppLocalizations l10n) =>
      nameWithDraft(translation, isDraft: isDraft, l10n: l10n);

  /// "Bible: OAT · Draft": the full name, marked the same way.
  String fullName(AppLocalizations l10n) =>
      nameWithDraft(name, isDraft: isDraft, l10n: l10n);

  /// "English · ASV": how a screen names the chosen translation.
  String label(AppLocalizations l10n) => '$language · ${shortName(l10n)}';

  int get round => finished + 1;
  int get percentVoiced =>
      totalVerses == 0 ? 0 : (voicedVerses / totalVerses * 100).round();

  /// Show a complete attribution verbatim; prefix shorter catalogue credits with the edition name.
  String get citation => attribution.startsWith(name)
      ? attribution
      : '$name. $attribution';

  Edition withVoiced(int voiced) => Edition(
    id: id,
    language: language,
    languageCode: languageCode,
    translation: translation,
    name: name,
    attribution: attribution,
    voicedVerses: voiced,
    totalVerses: totalVerses,
    finished: finished,
    textDirection: textDirection,
    offlineVoices: offlineVoices,
  );
}
