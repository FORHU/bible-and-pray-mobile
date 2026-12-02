import '../../../shared/scene.dart';

class Book {
  const Book({
    required this.name,
    required this.totalVerses,
    required this.voicedVerses,
    required this.artwork,
    required this.artworkSeed,
    this.myVerse,
  });

  final String name;
  final int totalVerses;

  /// Verses in the current round that already have a voice.
  final int voicedVerses;

  /// The verse you read in this book ("Psalm 23:4"), or null. One verse per book.
  final String? myVerse;

  /// Stand-in cover until the API supplies images.
  final Scene artwork;
  final int artworkSeed;

  int get percentVoiced => (voicedVerses / totalVerses * 100).round();
  bool get isFinished => percentVoiced >= 100;

  /// Listening time for the whole book, at about six seconds a verse.
  int get listenMinutes => (totalVerses * 6 / 60).round();

  Book copyWith({int? voicedVerses, String? myVerse}) => Book(
    name: name,
    totalVerses: totalVerses,
    voicedVerses: voicedVerses ?? this.voicedVerses,
    myVerse: myVerse ?? this.myVerse,
    artwork: artwork,
    artworkSeed: artworkSeed,
  );
}
