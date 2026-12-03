import '../../../shared/bidi.dart';
import '../../../shared/scene.dart';
import 'reading.dart';

class Verse {
  const Verse({required this.book, required this.bookId, required this.chapter, required this.number, required this.text});

  /// The book's name in its translation ("Genesis", "1. Mose").
  final String book;
  final String bookId;
  final int chapter;
  final int number;
  final String text;

  /// "Psalms 23:1". A right-to-left book name is isolated so it stays before its numbers.
  String get reference => '${isolateDirection(book)} $chapter:$number';
}

class Chapter {
  const Chapter({required this.book, required this.bookId, required this.number, required this.verses, this.artwork = Scene.dawn});

  final String book;
  final String bookId;
  final int number;
  final List<Verse> verses;
  final Scene artwork;

  Verse? verse(int number) {
    for (final v in verses) {
      if (v.number == number) return v;
    }
    return null;
  }
}

class VerseOfTheDay {
  const VerseOfTheDay({required this.verse, this.reading});

  final Verse verse;

  /// Its voice, or null while the verse is still open.
  final Reading? reading;
}
