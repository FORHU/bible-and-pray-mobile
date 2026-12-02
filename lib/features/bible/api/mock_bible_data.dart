import '../../../shared/people.dart';
import '../../../shared/scene.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/report.dart';

/// Example data from the BibleNPrayer V3 prototype.
///
/// Bible text: Genesis 1:1–14 and Psalm 23:1 from the Holy Bible, New International Version®
/// (NIV®), © 1973, 1978, 1984, 2011 by Biblica, Inc.™, as in the prototype; well under Biblica's
/// 500-verse quotation allowance. A full audio Bible needs a license from Biblica (or a free
/// translation such as KJV or WEB).
abstract final class MockBibleData {
  static const editions = [
    Edition(language: 'Korean', translation: '개역개정', finished: 2565, percentVoiced: 61),
    Edition(language: 'English', translation: 'NIV', finished: 200, percentVoiced: 27),
    Edition(language: 'Español', translation: 'RVR1960', finished: 112, percentVoiced: 44),
    Edition(language: 'Tagalog', translation: 'MBBTAG', finished: 48, percentVoiced: 83),
    Edition(language: '日本語', translation: '新改訳', finished: 9, percentVoiced: 35),
  ];

  static const genesis1 = [
    'In the beginning God created the heavens and the earth.',
    'Now the earth was formless and empty, darkness was over the surface of the deep, and the Spirit of God was hovering over the waters.',
    'And God said, “Let there be light,” and there was light.',
    'God saw that the light was good, and he separated the light from the darkness.',
    'God called the light “day,” and the darkness he called “night.” And there was evening, and there was morning—the first day.',
    'And God said, “Let there be a vault between the waters to separate water from water.”',
    'So God made the vault and separated the water under the vault from the water above it. And it was so.',
    'God called the vault “sky.” And there was evening, and there was morning—the second day.',
    'And God said, “Let the water under the sky be gathered to one place, and let dry ground appear.” And it was so.',
    'God called the dry ground “land,” and the gathered waters he called “seas.” And God saw that it was good.',
    'Then God said, “Let the land produce vegetation: seed-bearing plants and trees on the land that bear fruit with seed in it, according to their various kinds.” And it was so.',
    'The land produced vegetation: plants bearing seed according to their kinds and trees bearing fruit with seed in it according to their kinds. And God saw that it was good.',
    'And there was evening, and there was morning—the third day.',
    'And God said, “Let there be lights in the vault of the sky to separate the day from the night, and let them serve as signs to mark sacred times, and days and years,',
  ];

  static const psalm23v1 = 'The Lord is my shepherd, I lack nothing.';

  /// Kim Ji-hoon reads the verse of the day.
  static const verseOfTheDayReader = 'p1';

  static const books = [
    Book(name: 'Genesis', totalVerses: 1533, voicedVerses: 1247, artwork: Scene.dawn, artworkSeed: 2),
    Book(name: 'Exodus', totalVerses: 1213, voicedVerses: 688, artwork: Scene.olive, artworkSeed: 3),
    Book(
      name: 'Psalms',
      totalVerses: 2461,
      voicedVerses: 1902,
      artwork: Scene.meadow,
      artworkSeed: 4,
      myVerse: 'Psalm 23:4',
    ),
    Book(name: 'Proverbs', totalVerses: 915, voicedVerses: 540, artwork: Scene.lake, artworkSeed: 5),
    Book(
      name: 'Matthew',
      totalVerses: 1071,
      voicedVerses: 1071,
      artwork: Scene.dusk,
      artworkSeed: 6,
      myVerse: 'Matthew 5:9',
    ),
    Book(name: 'John', totalVerses: 879, voicedVerses: 812, artwork: Scene.lake, artworkSeed: 7, myVerse: 'John 3:16'),
    Book(name: 'Romans', totalVerses: 433, voicedVerses: 205, artwork: Scene.olive, artworkSeed: 8),
    Book(name: 'Revelation', totalVerses: 404, voicedVerses: 96, artwork: Scene.dusk, artworkSeed: 9),
  ];

  static const churchRace = [
    ChurchStanding(name: 'Onnuri Church', city: 'Seoul', verses: 2318),
    ChurchStanding(name: 'Davao Victory Church', verses: 1204, isMine: true),
    ChurchStanding(name: 'Baguio Cathedral', verses: 987),
  ];

  /// You start with a verse read in 11 books: level 3, Faithful Reader.
  static const myBooksVoiced = 11;

  /// Readings for Genesis 1, seeded exactly like the prototype: verses 12 and 14 are open, every
  /// other verse has one reader.
  static Map<int, Reading> genesis1Readings() => {
    for (var i = 0; i < genesis1.length; i++)
      if (i != 11 && i != 13) i + 1: Reading(readerId: mockPeople[(i * 3) % mockPeople.length].id, seconds: 6 + i % 7),
  };

  static ReportQueue reportQueue() => const ReportQueue(
    removedThisWeek: 12,
    items: [
      ReportedRecording(
        id: 'q1',
        reference: 'Genesis 1:7',
        verse: 7,
        readerId: 'p6',
        reasons: {'Not the Bible verse': 3, 'Cursing or insults': 2},
      ),
      ReportedRecording(
        id: 'q2',
        reference: 'Psalm 51:3',
        readerId: 'p7',
        reasons: {'Not the Bible verse': 2, 'Sexual content': 1},
      ),
      ReportedRecording(id: 'q3', reference: 'John 3:8', readerId: 'p3', reasons: {'Politics or ads': 2}),
      ReportedRecording(id: 'q4', reference: 'Exodus 20:2', readerId: 'p1', reasons: {'Other': 1}),
    ],
  );
}
