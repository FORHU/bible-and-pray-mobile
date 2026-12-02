import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/shared/people.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockBibleRepository', () {
    final bible = MockBibleRepository(latency: Duration.zero);

    test('Genesis 1 has the 14 NIV verses from the prototype', () async {
      final chapter = await bible.fetchChapter('English', 'Genesis', 1);
      expect(chapter.verses, hasLength(14));
      expect(chapter.verses.first.text, 'In the beginning God created the heavens and the earth.');
      expect(chapter.verses.last.reference, 'Genesis 1:14');
    });

    test('each verse has at most one reading, seeded like the prototype', () async {
      final readings = await bible.fetchReadings('English', 'Genesis', 1);
      expect(readings[12], isNull);
      expect(readings[14], isNull);
      expect(readings, hasLength(12));
      expect(readings[1]!.readerId, mockPeople[0].id);
      expect(readings[1]!.seconds, 6);
      expect(personById(readings[2]!.readerId!).name, 'Joshua Reyes');
      expect(readings[2]!.seconds, 7);
    });

    test('only Genesis 1 is in the mock data', () {
      expect(bible.fetchChapter('English', 'Exodus', 1), throwsA(isA<ChapterNotAvailable>()));
    });

    test('has 8 books; you read a verse in Psalms, Matthew and John', () async {
      final books = await bible.fetchBooks('English');
      expect(books, hasLength(8));
      expect(books.firstWhere((b) => b.name == 'Psalms').myVerse, 'Psalm 23:4');
      expect(books.firstWhere((b) => b.name == 'Genesis').myVerse, isNull);
      expect(books.where((b) => b.myVerse != null).map((b) => b.name), ['Psalms', 'Matthew', 'John']);
      expect(await bible.fetchMyBooksVoiced(), 11);
    });

    test('five editions race; English is the NIV, finished 200 times, round 201 at 27%', () async {
      final editions = await bible.fetchEditions();
      expect(editions.map((e) => e.language), ['Korean', 'English', 'Español', 'Tagalog', '日本語']);
      final english = editions[1];
      expect(english.translation, 'NIV');
      expect(english.finished, 200);
      expect(english.round, 201);
      expect(english.percentVoiced, 27);
      expect(english.voicedVerses, 8398);
      expect(editions.first.finished, 2565);
    });

    test('the report queue has 4 recordings, Genesis 1:7 with 5 reports first', () async {
      final queue = await bible.fetchReportQueue();
      expect(queue.items, hasLength(4));
      final first = queue.items.first;
      expect(first.reference, 'Genesis 1:7');
      expect(first.verse, 7);
      expect(first.reports, 5);
      expect(first.reasons, {'Not the Bible verse': 3, 'Cursing or insults': 2});
      expect(first.status, ReportStatus.open);
      expect(queue.removedThisWeek, 12);
    });

    test('verse of the day is Psalm 23:1 read by Kim Ji-hoon', () async {
      final votd = await bible.fetchVerseOfTheDay('English');
      expect(votd.verse.reference, 'Psalm 23:1');
      expect(votd.verse.text, 'The Lord is my shepherd, I lack nothing.');
      expect(personById(votd.readerId).name, 'Kim Ji-hoon');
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
      final history = await prayers.fetchHistory();
      expect(history.map((h) => h.title), [
        'Pray for Billy to get married',
        'Lose weight this year',
        'A new job for my husband',
      ]);
      expect(history[2].gifted, isTrue);
    });
  });

  group('MockPointsRepository', () {
    test('starts with 1,240 points, Matthew saved and 3 activity rows', () async {
      final wallet = await MockPointsRepository(latency: Duration.zero).fetchWallet();
      expect(wallet.balance, 1240);
      expect(wallet.downloadedBooks, {'Matthew'});
      expect(wallet.activity, hasLength(3));
      expect(wallet.packs.map((p) => p.points), [500, 1000, 2500]);
    });
  });
}
