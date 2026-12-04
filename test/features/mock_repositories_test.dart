import 'dart:ui' show TextDirection;

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/shared/people.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockBibleRepository', () {
    final bible = MockBibleRepository(latency: Duration.zero);

    test('offers English (ASV), Arabic (KEHM) and German (TKW), in the API order', () async {
      final editions = await bible.fetchEditions();
      expect(editions.map((e) => [e.id, e.language, e.translation]), [
        ['en-asv', 'English', 'ASV'],
        ['arb-kehm', 'العربية', 'KEHM'],
        ['de-tkw', 'Deutsch', 'TKW'],
      ]);
      expect(editions.first.voicedVerses, 8398);
      expect(editions.map((e) => e.textDirection), [TextDirection.ltr, TextDirection.rtl, TextDirection.ltr]);
    });

    test('Arabic Genesis 1 opens with the real text', () async {
      final chapter = await bible.fetchChapter('arb-kehm', 'genesis', 1);
      expect(chapter.verses.first.text, MockBibleData.genesis1Kehm.first);
      expect(chapter.verses, hasLength(5));
    });

    test('has the 66 books in each translation, named and divided as it does', () async {
      final english = await bible.fetchBooks('en-asv');
      final german = await bible.fetchBooks('de-tkw');
      expect(english, hasLength(66));
      expect(english.first.name, 'Genesis');
      expect(german.first.name, '1. Mose');
      expect(english.firstWhere((b) => b.id == 'malachi').chapters, 4);
      expect(german.firstWhere((b) => b.id == 'malachi').chapters, 3);
      expect(english.fold(0, (sum, b) => sum + b.totalVerses), 31102);
    });

    test('Genesis 1 is the public-domain ASV text, all 31 verses', () async {
      final chapter = await bible.fetchChapter('en-asv', 'genesis', 1);
      expect(chapter.verses, hasLength(31));
      expect(chapter.verses.first.text, 'In the beginning God created the heavens and the earth.');
      expect(chapter.verses.last.reference, 'Genesis 1:31');
    });

    test('a chapter past the end of a book is not found', () {
      expect(bible.fetchChapter('de-tkw', 'malachi', 4), throwsA(isA<NotFound>()));
    });

    test('each verse has at most one voice, seeded like the prototype', () async {
      final readings = await bible.fetchReadings('en-asv', 'genesis', 1);
      expect(readings[12], isNull);
      expect(readings[14], isNull);
      expect(readings, hasLength(12));
      expect(readings[1]!.readerName, mockPeople[0].name);
      expect(readings[2]!.readerName, 'Joshua Reyes');
    });

    test('you start with a voice-over in 11 books, Genesis and Exodus still open', () async {
      final mine = await bible.fetchMyVoiceOvers();
      expect(mine, hasLength(11));
      expect(mine.map((m) => m.bookId), containsAll(['psalms', 'matthew', 'john']));
      expect(mine.map((m) => m.bookId), isNot(contains('genesis')));
    });

    test('the moderation queue holds Psalm 51:3, Genesis 1:7 and John 3:8', () async {
      final queue = await bible.fetchReportQueue();
      expect(queue.items.map((i) => i.reference), ['Psalms 51:3', 'Genesis 1:7', 'John 3:8']);
      final genesis = queue.items[1];
      expect(genesis.reports, 6);
      expect(genesis.reasons, {ReportReason.unclear: 3, ReportReason.wrongVerse: 2, ReportReason.other: 1});
      expect(genesis.notes, ['Music plays over the reading']);
      expect(genesis.status, VoiceOverStatus.flagged);
    });

    test('you have read Ruth, half of Jonah and the first chapters of Psalms and Matthew', () async {
      final read = await MockBibleRepository(latency: Duration.zero).fetchReadChapters('en-asv');
      expect(read.map((book, chapters) => MapEntry(book, chapters.length)), {'ruth': 4, 'jonah': 2, 'psalms': 23, 'matthew': 7});
      expect(read['genesis'], isNull);
    });

    test('keeps the chapters you mark read, per translation, within each book', () async {
      final mine = MockBibleRepository(latency: Duration.zero);

      expect(await mine.setChapterRead('en-asv', 'genesis', 2, read: true), {2});
      expect(await mine.setChapterRead('en-asv', 'genesis', 1, read: true), {1, 2});
      expect(await mine.setChapterRead('en-asv', 'genesis', 1, read: true), {1, 2});
      expect(await mine.setChapterRead('en-asv', 'genesis', 2, read: false), {1});
      expect((await mine.fetchReadChapters('en-asv'))['genesis'], {1});
      expect(await mine.fetchReadChapters('de-tkw'), isEmpty);
      await expectLater(mine.setChapterRead('en-asv', 'genesis', 51, read: true), throwsA(isA<NotFound>()));
      // German Joel has four chapters, English Joel three.
      await expectLater(mine.setChapterRead('en-asv', 'joel', 4, read: true), throwsA(isA<NotFound>()));
      expect(await mine.setChapterRead('de-tkw', 'joel', 4, read: true), {4});
    });

    test('verse of the day is Psalm 23:1 read by Kim Ji-hoon', () async {
      final votd = await bible.fetchVerseOfTheDay('en-asv');
      expect(votd.verse.reference, 'Psalms 23:1');
      expect(votd.verse.text, 'Jehovah is my shepherd; I shall not want.');
      expect(votd.reading!.readerName, 'Kim Ji-hoon');
    });
  });

  group('MockPrayerRepository', () {
    final prayers = MockPrayerRepository(latency: Duration.zero);

    test('has 5 open requests: voice or written, one full at 100', () async {
      final requests = await prayers.fetchOpenRequests();
      expect(requests, hasLength(5));
      expect(requests.first.title, 'Healing for my 6-year-old daughter');
      expect(requests.first.hoursLeft, 18);
      expect(requests.first.prayedCount, 23);
      expect(requests.first.voices, hasLength(7));
      expect(requests.first.voices[1].seconds, 17);
      expect(requests.map((r) => r.kind), [
        RequestKind.voice,
        RequestKind.text,
        RequestKind.voice,
        RequestKind.voice,
        RequestKind.text,
      ]);
      expect(requests[2].prayedCount, 100);
    });

    test('you have 3 open requests; the first has 8 voices, 3 of them new', () async {
      final mine = await prayers.fetchMyRequests();
      expect(mine, hasLength(3));
      expect(mine.first.voices, hasLength(8));
      expect(mine.first.newCount, 3);
      expect(mine.first.prayedCount, 23);
      expect(mine[1].kind, RequestKind.text);
      expect(mine[1].text, startsWith('We are moving the whole family'));
      expect(mine[2].voices, hasLength(4));
    });

    test('history keeps 3 past requests', () async {
      final history = (await prayers.fetchHistoryPage(page: 1)).items;
      expect(history.map((h) => h.title), [
        'Pray for Billy to get married',
        'Lose weight this year',
        'A new job for my husband',
      ]);
      expect(history[2].gifted, isTrue);
    });
  });

  group('MockPointsRepository', () {
    test('starts with 1,240 points and 3 activity rows', () async {
      final wallet = await MockPointsRepository(latency: Duration.zero).fetchWallet();
      expect(wallet.balance, 1240);
      expect(wallet.activity, hasLength(3));
      expect(wallet.packs.map((p) => p.points), [500, 1000, 2500]);
    });
  });
}
