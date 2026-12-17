import '../../../shared/scene.dart';

/// A book in one translation: its own name and chapter count, its voices this round, and how far
/// you have read it. Reading and voicing are different things: reading counts the chapters you
/// marked read, voicing counts the verses that have a voice-over.
class Book {
  const Book({
    required this.id,
    required this.name,
    required this.order,
    required this.chapters,
    required this.totalVerses,
    this.voicedVerses = 0,
    this.chaptersRead = 0,
    this.myVerse,
  });

  /// `/v1/bible/:version/books` row.
  factory Book.fromJson(Map<String, dynamic> json, {int voiced = 0}) => Book(
    id: json['id'] as String,
    name: json['name'] as String,
    order: json['order'] as int,
    chapters: json['chapters'] as int,
    totalVerses: json['verses'] as int? ?? 0,
    voicedVerses: voiced,
  );

  /// The same in every translation: `genesis`, `1kings`.
  final String id;
  final String name;

  /// 1 to 66.
  final int order;
  final int chapters;

  /// The API's existing canonical `verses` count. Korean `sourceVerses` is intentionally unused;
  /// reading progress is based on chapters, not verse totals.
  final int totalVerses;

  /// Verses in the current round that already have a voice.
  final int voicedVerses;

  /// Chapters you marked as read, in this translation.
  final int chaptersRead;

  /// The verse you voiced in this book ("Psalms 23:4"), or null. One verse per book.
  final String? myVerse;

  /// Stand-in cover until the API supplies images.
  Scene get artwork => Scene.values[order % Scene.values.length];
  int get artworkSeed => order + 1;

  int get percentVoiced =>
      totalVerses == 0 ? 0 : (voicedVerses / totalVerses * 100).round();
  bool get isFinished => totalVerses > 0 && voicedVerses >= totalVerses;

  /// How far you have read: chapters read of the chapters. A started book shows at least 1% and
  /// only a finished one 100%.
  int get percentRead {
    if (chapters == 0 || chaptersRead <= 0) return 0;
    if (isRead) return 100;
    return (chaptersRead / chapters * 100).round().clamp(1, 99);
  }

  bool get isRead => chapters > 0 && chaptersRead >= chapters;

  /// Listening time for the whole book, at about six seconds a verse.
  int get listenMinutes => (totalVerses * 6 / 60).round();

  Book copyWith({int? voicedVerses, int? chaptersRead, String? myVerse}) =>
      Book(
        id: id,
        name: name,
        order: order,
        chapters: chapters,
        totalVerses: totalVerses,
        voicedVerses: voicedVerses ?? this.voicedVerses,
        chaptersRead: chaptersRead ?? this.chaptersRead,
        myVerse: myVerse ?? this.myVerse,
      );
}
