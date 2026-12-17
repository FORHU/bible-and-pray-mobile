import 'dart:ui' show TextDirection;

import '../../../shared/people.dart';
import '../models/edition.dart';
import '../models/progress.dart';

/// Example data in the shape the API sends: three translations (one right to left), 66 books, a
/// few chapters with real text and their voice-overs. Used by tests and `Services.mock`.
///
/// Text: American Standard Version (1901) and the Textbibel von Kautzsch und Weizsäcker, both in
/// the public domain, and Ketab El Hayat (CC BY-SA 4.0), as served by wldeh/bible-api.
abstract final class MockBibleData {
  static const english = Edition(
    id: 'en-asv',
    language: 'English',
    languageCode: 'en',
    translation: 'ASV',
    name: 'American Standard Version (1901)',
    attribution: 'Public domain. Source: wldeh/bible-api.',
    voicedVerses: 8398,
    offlineVoices: true,
  );

  static const german = Edition(
    id: 'de-tkw',
    language: 'Deutsch',
    languageCode: 'de',
    translation: 'TKW',
    name: 'Textbibel von Kautzsch und Weizsäcker',
    attribution: 'Public domain. Source: wldeh/bible-api.',
    voicedVerses: 2140,
  );

  /// Ketab El Hayat (New Arabic Version), © 1988, 1997, 2012 Biblica, Inc., CC BY-SA 4.0, as
  /// served by wldeh/bible-api. Right to left.
  static const arabic = Edition(
    id: 'arb-kehm',
    language: 'العربية',
    languageCode: 'ar',
    translation: 'KEHM',
    name: 'Ketab El Hayat (New Arabic Version)',
    attribution: '© 1988, 1997, 2012 Biblica, Inc. CC BY-SA 4.0 (creativecommons.org/licenses/by-sa/4.0). '
        'Source: eBible.org via wldeh/bible-api.',
    textDirection: TextDirection.rtl,
  );

  static const editions = [english, arabic, german];

  /// The 66 books: English name, German name, chapters (English numbering) and verses.
  static const canon = <(String, String, int, int)>[
    ('Genesis', '1. Mose', 50, 1533),
    ('Exodus', '2. Mose', 40, 1213),
    ('Leviticus', '3. Mose', 27, 859),
    ('Numbers', '4. Mose', 36, 1288),
    ('Deuteronomy', '5. Mose', 34, 959),
    ('Joshua', 'Josua', 24, 658),
    ('Judges', 'Richter', 21, 618),
    ('Ruth', 'Ruth', 4, 85),
    ('1 Samuel', '1. Samuel', 31, 810),
    ('2 Samuel', '2. Samuel', 24, 695),
    ('1 Kings', '1. Könige', 22, 816),
    ('2 Kings', '2. Könige', 25, 719),
    ('1 Chronicles', '1. Chronik', 29, 942),
    ('2 Chronicles', '2. Chronik', 36, 822),
    ('Ezra', 'Esra', 10, 280),
    ('Nehemiah', 'Nehemia', 13, 406),
    ('Esther', 'Esther', 10, 167),
    ('Job', 'Hiob', 42, 1070),
    ('Psalms', 'Psalmen', 150, 2461),
    ('Proverbs', 'Sprüche', 31, 915),
    ('Ecclesiastes', 'Prediger', 12, 222),
    ('Song of Solomon', 'Hohelied', 8, 117),
    ('Isaiah', 'Jesaja', 66, 1292),
    ('Jeremiah', 'Jeremia', 52, 1364),
    ('Lamentations', 'Klagelieder', 5, 154),
    ('Ezekiel', 'Hesekiel', 48, 1273),
    ('Daniel', 'Daniel', 12, 357),
    ('Hosea', 'Hosea', 14, 197),
    ('Joel', 'Joel', 3, 73),
    ('Amos', 'Amos', 9, 146),
    ('Obadiah', 'Obadja', 1, 21),
    ('Jonah', 'Jona', 4, 48),
    ('Micah', 'Micha', 7, 105),
    ('Nahum', 'Nahum', 3, 47),
    ('Habakkuk', 'Habakuk', 3, 56),
    ('Zephaniah', 'Zephanja', 3, 53),
    ('Haggai', 'Haggai', 2, 38),
    ('Zechariah', 'Sacharja', 14, 211),
    ('Malachi', 'Maleachi', 4, 55),
    ('Matthew', 'Matthäus', 28, 1071),
    ('Mark', 'Markus', 16, 678),
    ('Luke', 'Lukas', 24, 1151),
    ('John', 'Johannes', 21, 879),
    ('Acts', 'Apostelgeschichte', 28, 1007),
    ('Romans', 'Römer', 16, 433),
    ('1 Corinthians', '1. Korinther', 16, 437),
    ('2 Corinthians', '2. Korinther', 13, 257),
    ('Galatians', 'Galater', 6, 149),
    ('Ephesians', 'Epheser', 6, 155),
    ('Philippians', 'Philipper', 4, 104),
    ('Colossians', 'Kolosser', 4, 95),
    ('1 Thessalonians', '1. Thessalonicher', 5, 89),
    ('2 Thessalonians', '2. Thessalonicher', 3, 47),
    ('1 Timothy', '1. Timotheus', 6, 113),
    ('2 Timothy', '2. Timotheus', 4, 83),
    ('Titus', 'Titus', 3, 46),
    ('Philemon', 'Philemon', 1, 25),
    ('Hebrews', 'Hebräer', 13, 303),
    ('James', 'Jakobus', 5, 108),
    ('1 Peter', '1. Petrus', 5, 105),
    ('2 Peter', '2. Petrus', 3, 61),
    ('1 John', '1. Johannes', 5, 105),
    ('2 John', '2. Johannes', 1, 13),
    ('3 John', '3. Johannes', 1, 14),
    ('Jude', 'Judas', 1, 25),
    ('Revelation', 'Offenbarung', 22, 404),
  ];

  /// Chapters the German text divides differently (Hebrew numbering).
  static const germanChapters = {'joel': 4, 'malachi': 3};

  static String idOf(String englishName) => englishName.toLowerCase().replaceAll(' ', '');

  static const genesis1Asv = [
    "In the beginning God created the heavens and the earth.",
    "And the earth was waste and void; and darkness was upon the face of the deep: and the Spirit of God moved upon the face of the waters.",
    "And God said, Let there be light: and there was light.",
    "And God saw the light, that it was good: and God divided the light from the darkness.",
    "And God called the light Day, and the darkness he called Night. And there was evening and there was morning, one day.",
    "And God said, Let there be a firmament in the midst of the waters, and let it divide the waters from the waters.",
    "And God made the firmament, and divided the waters which were under the firmament from the waters which were above the firmament: and it was so.",
    "And God called the firmament Heaven. And there was evening and there was morning, a second day.",
    "And God said, Let the waters under the heavens be gathered together unto one place, and let the dry land appear: and it was so.",
    "And God called the dry land Earth; and the gathering together of the waters called he Seas: and God saw that it was good.",
    "And God said, Let the earth put forth grass, herbs yielding seed, and fruit-trees bearing fruit after their kind, wherein is the seed thereof, upon the earth: and it was so.",
    "And the earth brought forth grass, herbs yielding seed after their kind, and trees bearing fruit, wherein is the seed thereof, after their kind: and God saw that it was good.",
    "And there was evening and there was morning, a third day.",
    "And God said, Let there be lights in the firmament of heaven to divide the day from the night; and let them be for signs, and for seasons, and for days and years:",
    "and let them be for lights in the firmament of heaven to give light upon the earth: and it was so.",
    "And God made the two great lights; the greater light to rule the day, and the lesser light to rule the night: he made the stars also.",
    "And God set them in the firmament of heaven to give light upon the earth,",
    "and to rule over the day and over the night, and to divide the light from the darkness: and God saw that it was good.",
    "And there was evening and there was morning, a fourth day.",
    "And God said, Let the waters swarm with swarms of living creatures, and let birds fly above the earth in the open firmament of heaven.",
    "And God created the great sea-monsters, and every living creature that moveth, wherewith the waters swarmed, after their kind, and every winged bird after its kind: and God saw that it was good.",
    "And God blessed them, saying, Be fruitful, and multiply, and fill the waters in the seas, and let birds multiply on the earth.",
    "And there was evening and there was morning, a fifth day.",
    "And God said, Let the earth bring forth living creatures after their kind, cattle, and creeping things, and beasts of the earth after their kind: and it was so.",
    "And God made the beasts of the earth after their kind, and the cattle after their kind, and everything that creepeth upon the ground after its kind: and God saw that it was good.",
    "And God said, Let us make man in our image, after our likeness: and let them have dominion over the fish of the sea, and over the birds of the heavens, and over the cattle, and over all the earth, and over every creeping thing that creepeth upon the earth.",
    "And God created man in his own image, in the image of God created he him; male and female created he them.",
    "And God blessed them: and God said unto them, Be fruitful, and multiply, and replenish the earth, and subdue it; and have dominion over the fish of the sea, and over the birds of the heavens, and over every living thing that moveth upon the earth.",
    "And God said, Behold, I have given you every herb yielding seed, which is upon the face of all the earth, and every tree, in which is the fruit of a tree yielding seed; to you it shall be for food:",
    "and to every beast of the earth, and to every bird of the heavens, and to everything that creepeth upon the earth, wherein there is life, I have given every green herb for food: and it was so.",
    "And God saw everything that he had made, and, behold, it was very good. And there was evening and there was morning, the sixth day.",
  ];

  static const psalm23Asv = [
    "Jehovah is my shepherd; I shall not want.",
    "He maketh me to lie down in green pastures;",
    "He restoreth my soul:",
    "Yea, though I walk through the valley of the shadow of death,",
    "Thou preparest a table before me in the presence of mine enemies:",
    "Surely goodness and lovingkindness shall follow me all the days of my life;",
  ];

  static const genesis1Tkw = [
    "Im Anfang schuf Gott den Himmel und die Erde.",
    "Es war aber die Erde wüste und leer und Finsternis lag auf dem Ozean und der Geist Gottes schwebte über dem Gewässer.",
    "Da sprach Gott: Es werde Licht! Und es ward Licht.",
    "Und Gott sah, daß das Licht gut war, und Gott trennte das Licht von der Finsternis.",
    "Und Gott nannte das Licht Tag, die Finsternis aber nannte er Nacht. Und es wurde Abend und wurde Morgen, der erste Tag.",
    "Da sprach Gott: Es werde ein Veste inmitten der Gewässer und bilde eine Scheidewand zwischen den verschiedenen Gewässern. Und es geschah so.",
    "Da machte Gott die Veste als eine Scheidewand zwischen den Gewässern unterhalb der Veste und den Gewässern oberhalb der Veste.",
    "Und Gott nannte die Veste Himmel. Und es wurde Abend und wurde Morgen, der zweite Tag.",
    "Da sprach Gott: Es sammle sich das Wasser unterhalb des Himmels an einen Ort, so daß das Trockene sichtbar wird. Und es geschah so.",
    "Und Gott nannte das Trockene Erde, die Ansammlung der Gewässer aber nannte er Meer. Und Gott sah, daß es gut war.",
    "Da sprach Gott: Die Erde lasse junges Grün sprossen, samentragende Pflanzen und Fruchtbäume, welche je nach ihrer Art Früchte auf Erden erzeugen, in denen sich Same zu ihnen befindet. Und es geschah so.",
    "Da ließ die Erde junges Grün aufgehen, samentragende Pflanzen je nach ihrer Art und Bäume, welche Früchte trugen, in denen sich Same zu ihnen befand, je nach ihrer Art. Und Gott sah, daß es gut war.",
    "Und es wurde Abend und wurde Morgen, der dritte Tag.",
    "Da sprach Gott: Es sollen Leuchten entstehen an der Veste des Himmels, um den Tag und die Nacht von einander zu trennen, und sie sollen dienen zu Merkzeichen und zur Bestimmung von Zeiträumen und Tagen und Jahren.",
    "Und sie sollen dienen als Leuchten an der Veste des Himmels, um die Erde zu beleuchten. Und es geschah so.",
    "Da machte Gott die beiden großen Leuchten: die große Leuchte, damit sie bei Tage die Herrschaft führe, und die kleine Leuchte, damit sie bei Nacht die Herrschaft führe, dazu die Sterne.",
    "Und Gott setzte sie an die Veste des Himmels, damit sie die Erde beleuchteten",
    "und über den Tag und über die Nacht herrschten und das Licht und die Finsternis von einander trennten. Und Gott sah, daß es gut war.",
    "Und es wurde Abend und wurde Morgen, der vierte Tag.",
    "Da sprach Gott: Es wimmle das Wasser von Gewimmel lebendiger Wesen, und Vögel sollen über der Erde hinfliegen an der Veste des Himmels.",
    "Da schuf Gott die großen Seetiere und alle die lebenden Wesen, die sich herumtummeln, von denen das Wasser wimmelt, je nach ihrer Art, dazu alle geflügelten Tiere je nach ihrer Art. Und Gott sah, daß es gut war.",
    "Da segnete sie Gott und sprach: Seid fruchtbar und mehrt euch und bevölkert das Wasser im Meer, und auch die Vögel sollen sich mehren auf Erden.",
    "Und es wurde Abend und wurde Morgen, der fünfte Tag.",
    "Da sprach Gott: Die Erde bringe hervor lebendige Wesen je nach ihrer Art, Vieh und kriechende Tiere und wilde Tiere je nach ihrer Art. Und es geschah so.",
    "Da machte Gott die wilden Tiere je nach ihrer Art und das Vieh nach seiner Art und alle Tiere, die auf dem Boden kriechen, je nach ihrer Art. Und Gott sah, daß es gut war.",
    "Da sprach Gott: Laßt uns Menschen machen nach unserem Bilde, uns ähnlich, und sie sollen herrschen über die Fische im Meer und über die Vögel am Himmel und über das Vieh und über alle wilden Tiere und über alles Gewürm, das auf der Erde umherkriecht.",
    "Und Gott schuf den Menschen nach seinem Bilde - nach dem Bilde Gottes schuf er ihn; als Mann und Weib schuf er sie.",
    "Da segnete sie Gott, und Gott sprach zu ihnen: Seid fruchtbar und mehrt euch und bevölkert die Erde und macht sie euch unterthan und herrscht über die Fische im Meer und die Vögel am Himmel und über alles Getier, das sich auf Erden tummelt!",
    "Und Gott sprach: Hiermit weise ich euch alle samentragenden Pflanzen an, die allenthalben auf Erden wachsen, dazu alle Bäume mit samenhaltigen Früchten - das sei eure Nahrung!",
    "Dagegen allen Tieren auf der Erde und allen Vögeln am Himmel und allem, was auf Erden kriecht, was da beseelt ist, bestimme ich alles Gras und Kraut zur Nahrung. Und es geschah so.",
    "Und Gott sah, daß alles, was er gemacht, sehr gut sei. Und es wurde Abend und wurde Morgen, der sechste Tag.",
  ];

  /// The first five verses of Genesis 1 in Ketab El Hayat.
  static const genesis1Kehm = [
    'فِي الْبَدْءِ خَلَقَ اللهُ السَّمَاوَاتِ وَالأَرْضَ،',
    'وَإِذْ كَانَتِ الأَرْضُ مُشَوَّشَةً وَمُقْفِرَةً وَتَكْتَنِفُ الظُّلْمَةُ وَجْهَ الْمِيَاهِ، وَإِذْ كَانَ رُوحُ اللهِ يُرَفْرِفُ عَلَى سَطْحِ الْمِيَاهِ،',
    'أَمَرَ اللهُ: «لِيَكُنْ نُورٌ». فَصَارَ نُورٌ،',
    'وَرَأَى اللهُ النُّورَ فَاسْتَحْسَنَهُ وَفَصَلَ بَيْنَهُ وَبَيْنَ الظَّلامِ.',
    'وَسَمَّى اللهُ النُّورَ نَهَاراً، أَمَّا الظَّلامُ فَسَمَّاهُ لَيْلاً. وَهَكَذَا جَاءَ مَسَاءٌ أَعْقَبَهُ صَبَاحٌ، فَكَانَ الْيَوْمَ الأَوَّلَ.',
  ];
  static const churchRace = [
    ChurchStanding(name: 'Onnuri Church', city: 'Seoul', verses: 2318),
    ChurchStanding(name: 'Davao Victory Church', verses: 1204, isMine: true),
    ChurchStanding(name: 'Baguio Cathedral', verses: 987),
  ];

  /// Who read the voiced verses of Genesis 1 (English): every verse up to 14 except 12 and 14,
  /// as in the prototype. Verses 15 to 31 are open.
  static String genesisReader(int verse) => mockPeople[((verse - 1) * 3) % mockPeople.length].id;

  static bool genesisVoiced(int verse) => verse <= 14 && verse != 12 && verse != 14;

  /// Psalm 23:1 is the verse of the day, read by Kim Ji-hoon.
  static const verseOfTheDayReader = 'p1';

  /// Books you already voiced a verse in when the example starts: 11, level 3 (Faithful Reader).
  /// Genesis and Exodus are still open to you.
  static const myVoiceOvers = <(String, int, int)>[
    ('psalms', 23, 4),
    ('matthew', 5, 9),
    ('john', 3, 16),
    ('proverbs', 3, 5),
    ('romans', 8, 28),
    ('ruth', 1, 16),
    ('mark', 1, 1),
    ('luke', 2, 10),
    ('acts', 2, 4),
    ('james', 1, 5),
    ('jude', 1, 24),
  ];

  /// Chapters you marked read (English) when the example starts: all of Ruth, half of Jonah,
  /// Psalms 1–23 and Matthew 1–7. Genesis is still unread.
  static Map<String, Set<int>> myReading() => {
    'ruth': {1, 2, 3, 4},
    'jonah': {1, 2},
    'psalms': {for (var c = 1; c <= 23; c++) c},
    'matthew': {for (var c = 1; c <= 7; c++) c},
  };
}
