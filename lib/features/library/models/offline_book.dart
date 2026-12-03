import 'dart:ui' show TextDirection;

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

  OfflineBookInfo get info => OfflineBookInfo(version: version, bookId: bookId, bookName: bookName, translation: translation, chapterCount: chapters.length, downloadedAt: downloadedAt);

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
    'translation': {'id': version, 'abbreviation': translation, 'textDirection': textDirection.name},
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

/// What the library lists without loading every verse.
class OfflineBookInfo {
  const OfflineBookInfo({required this.version, required this.bookId, required this.bookName, required this.translation, required this.chapterCount, required this.downloadedAt});

  factory OfflineBookInfo.fromJson(Map<String, dynamic> json) => OfflineBookInfo(
    version: json['version'] as String,
    bookId: json['bookId'] as String,
    bookName: json['bookName'] as String,
    translation: json['translation'] as String,
    chapterCount: json['chapterCount'] as int,
    downloadedAt: DateTime.parse(json['downloadedAt'] as String),
  );

  final String version;
  final String bookId;
  final String bookName;
  final String translation;
  final int chapterCount;
  final DateTime downloadedAt;

  Map<String, dynamic> toJson() => {
    'version': version,
    'bookId': bookId,
    'bookName': bookName,
    'translation': translation,
    'chapterCount': chapterCount,
    'downloadedAt': downloadedAt.toIso8601String(),
  };
}
