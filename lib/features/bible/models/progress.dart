class ChurchStanding {
  const ChurchStanding({required this.name, required this.verses, this.city, this.isMine = false});

  final String name;
  final String? city;
  final int verses;

  /// Your church, highlighted with "You".
  final bool isMine;

  String get label => city == null ? name : '$name, $city';

  ChurchStanding copyWith({int? verses}) =>
      ChurchStanding(name: name, city: city, verses: verses ?? this.verses, isMine: isMine);
}

/// Reader levels: you move up by reading a verse in more of the 66 books.
class Level {
  const Level(this.number, this.name, this.threshold);

  static const books = 66;

  final int number;
  final String name;

  /// Books voiced to reach this level.
  final int threshold;

  static const all = [
    Level(1, 'Listener', 0),
    Level(2, 'Reader', 5),
    Level(3, 'Faithful Reader', 10),
    Level(4, 'Voice of the Word', 25),
    Level(5, 'Psalmist', 50),
  ];

  static Level forBooks(int books) => all.lastWhere((l) => books >= l.threshold);

  /// Books still to voice for the next level, or null at the top.
  static int? booksToNext(int books) {
    for (final l in all) {
      if (l.threshold > books) return l.threshold - books;
    }
    return null;
  }
}
