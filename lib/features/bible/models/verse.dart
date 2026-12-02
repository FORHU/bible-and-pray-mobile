import '../../../shared/scene.dart';

class Verse {
  const Verse({required this.book, required this.chapter, required this.number, required this.text});

  final String book;
  final int chapter;
  final int number;
  final String text;

  String get reference => '$book $chapter:$number';
}

class Chapter {
  const Chapter({
    required this.book,
    required this.number,
    required this.title,
    required this.verses,
    required this.artwork,
  });

  final String book;
  final int number;
  final String title;
  final List<Verse> verses;
  final Scene artwork;

  Verse verse(int number) => verses.firstWhere((v) => v.number == number);
}

class VerseOfTheDay {
  const VerseOfTheDay({required this.verse, required this.readerId});

  final Verse verse;

  /// The person whose reading plays.
  final String readerId;
}
