/// Chapters read, by translation then book: `{'en-asv': {'ruth': {1, 2}}}`.
typedef ReadChapters = Map<String, Map<String, Set<int>>>;

/// A chapter marked (or unmarked) as read that the server has not confirmed yet.
class PendingMark {
  const PendingMark({required this.version, required this.bookId, required this.chapter, required this.read});

  factory PendingMark.fromJson(Map<String, dynamic> json) => PendingMark(
    version: json['version'] as String,
    bookId: json['bookId'] as String,
    chapter: json['chapter'] as int,
    read: json['read'] as bool,
  );

  final String version;
  final String bookId;
  final int chapter;

  /// True to mark the chapter read, false to unmark it.
  final bool read;

  /// The chapter it is about: a later mark of the same chapter replaces it.
  String get key => '$version/$bookId/$chapter';

  Map<String, Object> toJson() => {'version': version, 'bookId': bookId, 'chapter': chapter, 'read': read};
}

/// What this device remembers of one account's reading: the chapters the server last confirmed,
/// and the marks not sent yet (offline).
class ReadChaptersSnapshot {
  const ReadChaptersSnapshot({this.server = const {}, this.pending = const []});

  factory ReadChaptersSnapshot.fromJson(Map<String, dynamic> json) => ReadChaptersSnapshot(
    server: {
      for (final MapEntry(key: version, value: books) in (json['server'] as Map<String, dynamic>).entries)
        version: {
          for (final MapEntry(key: book, value: chapters) in (books as Map<String, dynamic>).entries)
            book: {for (final c in chapters as List<dynamic>) c as int},
        },
    },
    pending: [for (final p in json['pending'] as List<dynamic>) PendingMark.fromJson(p as Map<String, dynamic>)],
  );

  final ReadChapters server;
  final List<PendingMark> pending;

  Map<String, Object> toJson() => {
    'server': {
      for (final MapEntry(key: version, value: books) in server.entries)
        version: {for (final MapEntry(key: book, value: chapters) in books.entries) book: (chapters.toList()..sort())},
    },
    'pending': [for (final p in pending) p.toJson()],
  };
}
