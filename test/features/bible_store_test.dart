import 'dart:async';

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/bible/api/bible_preferences.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/bible/stores/bible_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// The example data, with switches to make parts of it fail.
class FlakyBibleRepository extends MockBibleRepository {
  FlakyBibleRepository() : super(latency: Duration.zero);

  bool booksFail = false;
  bool signedOut = false;

  @override
  Future<List<Book>> fetchBooks(String version) async {
    if (booksFail) throw const NetworkError('offline');
    return super.fetchBooks(version);
  }

  @override
  Future<List<MyVoiceOver>> fetchMyVoiceOvers() async {
    if (signedOut) throw const Unauthorized('Unauthorized');
    return super.fetchMyVoiceOvers();
  }
}

class KoreanCatalogueRepository extends FlakyBibleRepository {
  @override
  Future<List<Edition>> fetchEditions() async => [
    ...await super.fetchEditions(),
    const Edition(
      id: 'kor-korean',
      language: '한국어',
      languageCode: 'ko',
      translation: 'KRV',
      name: 'Korean Revised Version (개역한글판)',
      attribution:
          'Korean Revised Version (개역한글판), Korean Bible Society, 1961.',
    ),
  ];

  @override
  Future<List<Book>> fetchBooks(String version) async {
    if (version == 'kor-korean') {
      return const [
        Book(
          id: 'genesis',
          name: '창세기',
          order: 1,
          chapters: 50,
          totalVerses: 1533,
        ),
      ];
    }
    return super.fetchBooks(version);
  }
}

/// Book lists that wait for the test to let them through.
class _SlowBooksRepository extends FlakyBibleRepository {
  final holds = <String, Completer<void>>{};

  @override
  Future<List<Book>> fetchBooks(String version) async {
    await holds[version]?.future;
    return super.fetchBooks(version);
  }
}

void main() {
  late FlakyBibleRepository repo;
  late MemoryBiblePreferences prefs;
  late BibleStore store;

  Future<BibleStore> loaded({bool staff = false}) async {
    store = BibleStore(repo, preferences: prefs, isStaff: () => staff);
    await store.load();
    expect(store.error, isNull);
    return store;
  }

  Book book(String id) => store.books.firstWhere((b) => b.id == id);

  setUp(() {
    repo = FlakyBibleRepository();
    prefs = MemoryBiblePreferences();
  });

  group('language', () {
    test(
      'the API catalogue makes KRV selectable by its Korean language metadata',
      () async {
        repo = KoreanCatalogueRepository();
        await loaded();

        expect(store.languages, contains('한국어'));
        await store.setLanguage('한국어');

        expect(store.version, 'kor-korean');
        expect(store.edition.translation, 'KRV');
        expect(book('genesis').name, '창세기');
        expect(await prefs.readVersion(), 'kor-korean');
      },
    );

    test('English is selected by default', () async {
      await loaded();

      expect(store.version, 'en-asv');
      expect(store.language, 'English');
      expect(store.languages, ['English', 'العربية', 'Deutsch']);
      expect(store.books, hasLength(66));
      expect(book('genesis').name, 'Genesis');
    });

    test('choosing a language loads its books and is remembered', () async {
      await loaded();

      await store.setLanguage('Deutsch');

      expect(store.version, 'de-tkw');
      expect(store.edition.translation, 'TKW');
      expect(book('genesis').name, '1. Mose');
      expect(book('malachi').chapters, 3);
      expect(await prefs.readVersion(), 'de-tkw');
    });

    test('the remembered choice is restored at the next launch', () async {
      await prefs.writeVersion('de-tkw');

      await loaded();

      expect(store.language, 'Deutsch');
    });

    test(
      'a remembered translation the API no longer offers falls back to English',
      () async {
        await prefs.writeVersion('xx-gone');
        await loaded();
        expect(store.version, 'en-asv');
      },
    );

    test('when a language’s books cannot load, the store says so and can try again', () async {
      await loaded();
      repo.booksFail = true;

      await store.setLanguage('Deutsch');

      expect(store.booksError, isA<NetworkError>());
      expect(store.books, isEmpty);
      repo.booksFail = false;
      await store.retryBooks();
      expect(store.booksError, isNull);
      expect(book('genesis').name, '1. Mose');
    });

    test('a failed language does not leave its error on one already loaded', () async {
      await loaded();
      repo.booksFail = true;
      await store.setLanguage('Deutsch');
      expect(store.booksError, isA<NetworkError>());

      await store.setLanguage('English');

      expect(store.booksError, isNull);
      expect(store.books, hasLength(66));
    });

    test('a slow language left behind does not end the loading of the chosen one', () async {
      final slow = _SlowBooksRepository();
      repo = slow;
      await loaded();
      final german = slow.holds['de-tkw'] = Completer<void>();
      final arabic = slow.holds['arb-kehm'] = Completer<void>();

      final first = store.setVersion('de-tkw');
      final second = store.setVersion('arb-kehm');
      german.complete();
      await first;
      expect(store.booksLoading, isTrue, reason: 'Arabic is still on its way');

      arabic.complete();
      await second;
      expect(store.booksLoading, isFalse);
      expect(store.books, hasLength(66));
    });
  });

  group('one verse per book', () {
    test(
      'your 11 books show your verse, and you are a Faithful Reader',
      () async {
        await loaded();

        expect(store.booksVoiced, 11);
        expect(store.level.name, 'Faithful Reader');
        expect(store.booksToNextLevel, 14);
        expect(book('psalms').myVerse, 'Psalms 23:4');
        expect(store.canRead('psalms'), isFalse);
        expect(store.canRead('genesis'), isTrue);
        expect(store.nextBookToRead!.id, 'genesis');
      },
    );

    test(
      'a voice-over you just recorded counts at once: book, level, edition',
      () async {
        await loaded();
        final voicedBefore = book('genesis').voicedVerses;
        final editionBefore = store.edition.voicedVerses;

        store.recordMine(
          const MyVoiceOver(
            bookId: 'genesis',
            version: 'en-asv',
            chapter: 1,
            verse: 12,
          ),
        );

        expect(store.booksVoiced, 12);
        expect(store.canRead('genesis'), isFalse);
        expect(book('genesis').myVerse, 'Genesis 1:12');
        expect(book('genesis').voicedVerses, voicedBefore + 1);
        expect(store.edition.voicedVerses, editionBefore + 1);
        expect(store.nextBookToRead!.id, 'exodus');
      },
    );

    test('a removed voice-over frees its book', () async {
      repo = FlakyBibleRepository();
      await loaded();
      store.recordMine(
        const MyVoiceOver(
          bookId: 'genesis',
          version: 'en-asv',
          chapter: 1,
          verse: 12,
          status: VoiceOverStatus.removed,
        ),
      );
      expect(store.canRead('genesis'), isTrue);
    });

    test(
      'without an account you have voiced nothing, and the Bible still loads',
      () async {
        repo.signedOut = true;
        await loaded();
        expect(store.booksVoiced, 0);
      },
    );
  });

  group('chapters you read', () {
    test(
      'each book carries the chapters you marked read, not its voices',
      () async {
        await loaded();

        expect(
          [
            book('ruth').chaptersRead,
            book('ruth').percentRead,
            book('ruth').isRead,
          ],
          [4, 100, true],
        );
        expect(book('jonah').percentRead, 50);
        expect(book('genesis').percentRead, 0);
        expect(
          book('matthew').isFinished,
          isTrue,
          reason: 'Matthew is fully voiced',
        );
        expect(
          book('matthew').percentRead,
          25,
          reason: 'but you read 7 of its 28 chapters',
        );
      },
    );

    test('marking a chapter read moves its book along at once', () async {
      await loaded();
      var changes = 0;
      store.addListener(() => changes++);

      await store.reading.setRead('en-asv', 'genesis', 1, read: true);

      expect(book('genesis').chaptersRead, 1);
      expect(book('genesis').percentRead, 2);
      expect(changes, greaterThan(0));
    });

    test('each translation has its own reading', () async {
      await loaded();

      await store.setVersion('de-tkw');

      expect(book('ruth').chaptersRead, 0);
    });
  });

  group('moderation', () {
    test('only staff load the queue', () async {
      await loaded();
      expect(store.isStaff, isFalse);
      expect(store.reportQueue, isEmpty);

      await loaded(staff: true);
      expect(store.reportQueue.map((r) => r.reference), [
        'Psalms 51:3',
        'Genesis 1:7',
        'John 3:8',
      ]);
      expect(store.openReports, 3);
    });

    test('removing a voice-over closes it and counts it this week', () async {
      await loaded(staff: true);
      final removedBefore = store.removedThisWeek;
      final genesis = store.reportQueue.firstWhere(
        (r) => r.reference == 'Genesis 1:7',
      );

      await store.moderate(genesis.id, ModerationAction.remove);

      expect(
        store.reportQueue.firstWhere((r) => r.id == genesis.id).status,
        VoiceOverStatus.removed,
      );
      expect(store.openReports, 2);
      expect(store.removedThisWeek, removedBefore + 1);
    });

    test('decided items sort after the ones still waiting', () async {
      await loaded(staff: true);
      final first = store.reportQueue.first;

      await store.moderate(first.id, ModerationAction.approve);

      expect(store.reportQueue.last.id, first.id);
      expect(store.reportQueue.last.status, VoiceOverStatus.approved);
    });
  });

  test('the verse of the day is Psalm 23:1 with its reader', () async {
    await loaded();
    expect(store.verseOfTheDay!.verse.reference, 'Psalms 23:1');
    expect(store.verseOfTheDay!.reading!.readerName, 'Kim Ji-hoon');
  });
}
