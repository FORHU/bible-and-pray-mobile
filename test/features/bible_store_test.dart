import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:biblenprayer/features/bible/models/progress.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/bible/stores/bible_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _FlakyBibleRepository extends MockBibleRepository {
  _FlakyBibleRepository() : super(latency: Duration.zero);
  bool _failed = false;

  @override
  Future<List<Book>> fetchBooks(String language) async {
    if (!_failed) {
      _failed = true;
      throw Exception('offline');
    }
    return super.fetchBooks(language);
  }
}

void main() {
  late BibleStore store;

  setUp(() async {
    store = BibleStore(MockBibleRepository(latency: Duration.zero));
    await store.load();
  });

  Book genesis() => store.books.firstWhere((b) => b.name == 'Genesis');

  group('levels count books', () {
    test('you start at level 3, Faithful Reader, with 11 books and 14 to the next level', () {
      expect(store.booksVoiced, 11);
      expect(store.level.number, 3);
      expect(store.level.name, 'Faithful Reader');
      expect(store.booksToNextLevel, 14);
    });

    test('Psalmist is the last level', () {
      expect(Level.forBooks(50).name, 'Psalmist');
      expect(Level.booksToNext(50), isNull);
      expect(Level.forBooks(0).name, 'Listener');
    });
  });

  group('one voice per verse', () {
    test('Genesis 1:12 is next in line, then 1:14', () async {
      expect(store.nextOpenVerse, 12);
      expect(store.readingOf(12), isNull);
      expect(store.readingOf(1)!.readerId, 'p0');
    });

    test('reading Genesis 1:12 makes it yours and counts everywhere', () async {
      await store.upload(12, const Duration(seconds: 4));
      expect(store.readingOf(12)!.isMine, isTrue);
      expect(store.myVerse, 12);
      expect(store.nextOpenVerse, 14);
      expect(store.booksVoiced, 12);
      expect(store.booksToNextLevel, 13);
      expect(genesis().voicedVerses, 1248);
      expect(genesis().myVerse, 'Genesis 1:12');
      expect(store.editionVoiced, 8399);
      expect(store.churchRace.firstWhere((c) => c.isMine).verses, 1205);
    });

    test('opening an open verse hands you the first one in line; a voiced verse stays itself', () {
      expect(store.verseToRead(14), 12);
      expect(store.verseToRead(2), 2);
    });

    test('one verse per book: after reading one in Genesis you cannot read another', () async {
      expect(store.canRead, isTrue);
      await store.upload(12, const Duration(seconds: 4));
      expect(store.canRead, isFalse);
      expect(store.verseToRead(14), 14);
    });

    test('a reading is at least 3 seconds long', () async {
      await store.upload(12, const Duration(milliseconds: 800));
      expect(store.readingOf(12)!.seconds, 3);
    });
  });

  group('reports and the admin queue', () {
    test('4 recordings wait for review, most reports first; 11 reports, 12 removed this week', () {
      expect(store.openReports, 4);
      expect(store.totalReports, 11);
      expect(store.removedThisWeek, 12);
      expect(store.reportQueue.map((r) => r.reports), [5, 3, 2, 1]);
    });

    test('reporting Genesis 1:7 adds to its existing report', () async {
      final item = await store.report(7, 'Sexual content');
      expect(item.id, 'q1');
      expect(item.reports, 6);
      expect(item.reasons['Sexual content'], 1);
      expect(store.hasReported(7), isTrue);
      expect(store.openReports, 4);
    });

    test('reporting Genesis 1:3 starts a new item for its reader', () async {
      final item = await store.report(3, 'Cursing or insults');
      expect(item.reference, 'Genesis 1:3');
      expect(item.reports, 1);
      expect(item.readerId, store.readingOf(3)!.readerId);
      expect(store.openReports, 5);
    });

    test('removing a recording reopens its verse and counts as removed', () async {
      await store.removeRecording('q1');
      expect(store.readingOf(7), isNull);
      expect(store.removedThisWeek, 13);
      expect(store.openReports, 3);
      expect(store.reportQueue.last.status, ReportStatus.removed);
      expect(store.nextOpenVerse, 7);
    });

    test('removing your own recording lets you read in Genesis again', () async {
      await store.upload(12, const Duration(seconds: 4));
      final item = await store.report(12, 'Other');
      await store.removeRecording(item.id);
      expect(store.myVerse, isNull);
      expect(store.canRead, isTrue);
      expect(store.booksVoiced, 11);
    });

    test('keeping a recording closes its report and leaves the verse', () async {
      await store.keepRecording('q1');
      expect(store.readingOf(7), isNotNull);
      expect(store.reportQueue.last.status, ReportStatus.kept);
      expect(store.openReports, 3);
      expect(store.removedThisWeek, 12);
    });
  });

  group('editions', () {
    test('English NIV is round 201 with 8,398 verses voiced', () {
      expect(store.edition.translation, 'NIV');
      expect(store.edition.round, 201);
      expect(store.editionVoiced, 8398);
    });

    test('switching to Korean shows its own round and counter', () {
      store.setLanguage('Korean');
      expect(store.language, 'Korean');
      expect(store.edition.translation, '개역개정');
      expect(store.edition.round, 2566);
      expect(store.editionVoiced, 18972);
    });
  });

  test('verse text is medium (19 px) until you choose another size', () {
    expect(store.textSize, TextSize.medium);
    expect(store.textSize.verse, 19);
    store.setTextSize(TextSize.large);
    expect(store.textSize.verse, 24);
  });

  test('a failed load shows the error and can be retried', () async {
    final flaky = BibleStore(_FlakyBibleRepository());
    await flaky.load();
    expect(flaky.error, isNotNull);
    expect(flaky.isLoaded, isFalse);
    await flaky.load(force: true);
    expect(flaky.error, isNull);
    expect(flaky.isLoaded, isTrue);
  });
}
