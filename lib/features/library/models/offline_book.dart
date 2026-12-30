import 'dart:ui' show TextDirection;

import '../../../l10n/gen/app_localizations.dart';
import '../../bible/models/edition.dart';
import '../../bible/models/verse.dart';

/// A downloaded book: the whole text of one book in one translation, readable offline.
class OfflineBook {
  const OfflineBook({
    required this.version,
    required this.bookId,
    required this.bookName,
    required this.translation,
    required this.chapters,
    required this.downloadedAt,
    this.textDirection = TextDirection.ltr,
    this.translationName,
    this.attribution,
  });

  /// The API's download (`format: biblenprayer.book.v1`).
  factory OfflineBook.fromBundle(Map<String, dynamic> json, {DateTime? at}) {
    final translation = json['translation'] as Map<String, dynamic>;
    final book = json['book'] as Map<String, dynamic>;
    return OfflineBook(
      version: translation['id'] as String,
      bookId: book['id'] as String,
      bookName: book['name'] as String,
      translation: translation['abbreviation'] as String? ?? translation['id'] as String,
      chapters: {
        for (final c in json['chapters'] as List<dynamic>)
          (c as Map<String, dynamic>)['chapter'] as int: [
            for (final v in c['verses'] as List<dynamic>) ((v as Map<String, dynamic>)['verse'] as int, v['text'] as String),
          ],
      },
      downloadedAt: at ?? DateTime.now(),
      textDirection: translation['textDirection'] == 'rtl' ? TextDirection.rtl : TextDirection.ltr,
      translationName: translation['name'] as String?,
      attribution: translation['attribution'] as String?,
    );
  }

  factory OfflineBook.fromJson(Map<String, dynamic> json) => OfflineBook.fromBundle(json, at: DateTime.tryParse(json['downloadedAt'] as String? ?? ''));

  final String version;
  final String bookId;
  final String bookName;
  final String translation;

  /// Chapter number → (verse number, text).
  final Map<int, List<(int, String)>> chapters;
  final DateTime downloadedAt;

  /// Which way the text runs (from the translation); left to right for books saved before the API said.
  final TextDirection textDirection;

  /// The translation's full name and its credit line, as the API sent them with the download.
  /// Missing on books saved before the app kept them.
  final String? translationName;
  final String? attribution;

  /// The credit line to show with the saved text, or null when the download did not carry one.
  String? get citation => creditLine(translationName, attribution);

  OfflineBookInfo get info => OfflineBookInfo(version: version, bookId: bookId, bookName: bookName, translation: translation, chapterCount: chapters.length, downloadedAt: downloadedAt, isDraft: isDraftAttribution(attribution));

  Chapter? chapter(int number) {
    final verses = chapters[number];
    if (verses == null) return null;
    return Chapter(
      book: bookName,
      bookId: bookId,
      number: number,
      verses: [for (final (n, text) in verses) Verse(book: bookName, bookId: bookId, chapter: number, number: n, text: text)],
    );
  }

  Map<String, dynamic> toJson() => {
    'format': 'biblenprayer.book.v1',
    'translation': {
      'id': version,
      'abbreviation': translation,
      'textDirection': textDirection.name,
      if (translationName != null) 'name': translationName,
      if (attribution != null) 'attribution': attribution,
    },
    'book': {'id': bookId, 'name': bookName},
    'chapters': [
      for (final MapEntry(key: chapter, value: verses) in chapters.entries)
        {
          'chapter': chapter,
          'verses': [for (final (n, text) in verses) {'verse': n, 'text': text}],
        },
    ],
    'downloadedAt': downloadedAt.toIso8601String(),
  };
}

/// A translation's credit line, shown with its text and its downloaded voices: the attribution
/// as is when it already names the translation, else the name first (as `Edition.citation` does).
/// Null when there is no attribution.
String? creditLine(String? name, String? attribution) {
  if (attribution == null || attribution.trim().isEmpty) return null;
  if (name == null || name.isEmpty || attribution.startsWith(name)) return attribution;
  return '$name. $attribution';
}

/// What the library lists without loading every verse.
class OfflineBookInfo {
  const OfflineBookInfo({required this.version, required this.bookId, required this.bookName, required this.translation, required this.chapterCount, required this.downloadedAt, this.isDraft = false});

  factory OfflineBookInfo.fromJson(Map<String, dynamic> json) => OfflineBookInfo(
    version: json['version'] as String,
    bookId: json['bookId'] as String,
    bookName: json['bookName'] as String,
    translation: json['translation'] as String,
    chapterCount: json['chapterCount'] as int,
    downloadedAt: DateTime.parse(json['downloadedAt'] as String),
    isDraft: json[draftKey] as bool? ?? false,
  );

  final String version;
  final String bookId;
  final String bookName;
  final String translation;
  final int chapterCount;
  final DateTime downloadedAt;

  /// Whether the translation was a draft when this copy was saved, from the credit kept with it.
  final bool isDraft;

  /// Missing from lists saved before the app kept it: see `readOfflineIndex`.
  static const draftKey = 'isDraft';

  /// "KRV", or "OAT · Draft" for a copy of a draft.
  String shortName(AppLocalizations l10n) => nameWithDraft(translation, isDraft: isDraft, l10n: l10n);

  /// "OAT · Draft · Downloaded": how a screen names the copy it shows.
  String downloadedLabel(AppLocalizations l10n) => '${shortName(l10n)} · ${l10n.tagDownloaded}';

  Map<String, dynamic> toJson() => {
    'version': version,
    'bookId': bookId,
    'bookName': bookName,
    'translation': translation,
    'chapterCount': chapterCount,
    'downloadedAt': downloadedAt.toIso8601String(),
    draftKey: isDraft,
  };
}
