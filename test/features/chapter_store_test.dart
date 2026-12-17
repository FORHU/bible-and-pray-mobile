import 'dart:typed_data';
import 'dart:ui' show TextDirection;

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/bible/stores/bible_store.dart';
import 'package:biblenprayer/features/bible/stores/chapter_store.dart';
import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/library/stores/offline_voices_store.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';

/// The example data, able to lose its connection.
class OfflineableRepository extends MockBibleRepository {
  OfflineableRepository() : super(latency: Duration.zero);

  bool offline = false;
  Object? chapterFailure;
  Object? readingsFailure;

  /// When set, the chapter's voices online.
  Map<int, Reading>? readings;

  @override
  Future<Chapter> fetchChapter(
    String version,
    String bookId,
    int chapter,
  ) async {
    if (chapterFailure != null) throw chapterFailure!;
    if (offline) throw const NetworkError('offline');
    return super.fetchChapter(version, bookId, chapter);
  }

  @override
  Future<Map<int, Reading>> fetchReadings(
    String version,
    String bookId,
    int chapter,
  ) async {
    if (readingsFailure != null) throw readingsFailure!;
    if (offline) throw const NetworkError('offline');
    final online = readings;
    if (online != null) return online;
    return super.fetchReadings(version, bookId, chapter);
  }
}

/// Voices downloaded with a book, as the chapter screen asks for them.
class SavedVoices implements OfflineVoiceSource {
  SavedVoices(this.readings);

  final Map<int, Reading> readings;
  final asked = <String>[];

  @override
  Future<Map<int, Reading>> offlineReadings(String version, String bookId, int chapter) async {
    asked.add('$version/$bookId/$chapter');
    return readings;
  }
}

final clip = RecordedClip(
  length: const Duration(seconds: 4),
  read: () async => Uint8List(8),
);

void main() {
  late OfflineableRepository repo;
  late BibleStore bible;
  late MemoryOfflineLibrary offline;

  setUp(() async {
    repo = OfflineableRepository();
    offline = MemoryOfflineLibrary();
    bible = BibleStore(repo);
    await bible.load();
  });

  Future<ChapterStore> open(
    String bookId,
    int chapter, {
    String version = 'en-asv',
    OfflineVoiceSource? voices,
  }) async {
    final store = ChapterStore(
      repository: repo,
      bible: bible,
      offline: offline,
      voices: voices,
      version: version,
      bookId: bookId,
      number: chapter,
    );
    await store.load();
    return store;
  }

  group('text direction', () {
    test('a chapter runs the way its translation does', () async {
      expect((await open('genesis', 1)).textDirection, TextDirection.ltr);
      expect(
        (await open('genesis', 1, version: 'arb-kehm')).textDirection,
        TextDirection.rtl,
      );
    });

    test(
      'a downloaded book keeps its direction when the Bible could not load',
      () async {
        await offline.save(
          OfflineBook(
            version: 'arb-kehm',
            bookId: 'ruth',
            bookName: 'راعوث',
            translation: 'KEHM',
            textDirection: TextDirection.rtl,
            chapters: const {
              1: [(1, 'وَحَدَثَ فِي أَيَّامِ حُكْمِ الْقُضَاةِ')],
            },
            downloadedAt: DateTime(2026, 12, 3),
          ),
        );
        repo.offline = true;
        final neverLoaded = BibleStore(repo);

        final store = ChapterStore(
          repository: repo,
          bible: neverLoaded,
          offline: offline,
          version: 'arb-kehm',
          bookId: 'ruth',
          number: 1,
        );
        await store.load();

        expect(
          store.chapter.verses.single.text,
          'وَحَدَثَ فِي أَيَّامِ حُكْمِ الْقُضَاةِ',
        );
        expect(store.textDirection, TextDirection.rtl);
      },
    );
  });

  test(
    'a chapter has its verses and each voiced verse its one voice',
    () async {
      final store = await open('genesis', 1);

      expect(store.error, isNull);
      expect(store.chapter.verses, hasLength(31));
      expect(
        store.chapter.verses.first.text,
        'In the beginning God created the heavens and the earth.',
      );
      expect(store.readingOf(1)!.readerName, 'Maria Santos');
      expect(store.readingOf(12), isNull);
      expect(store.nextOpenVerse, 12);
      expect(store.canRead, isTrue);
    },
  );

  test(
    'Bible text remains readable when the optional voice-over request fails',
    () async {
      repo.readingsFailure = const ServerError('Voice service unavailable.');

      final store = await open('genesis', 1);

      expect(store.error, isNull);
      expect(
        store.chapter.verses.first.text,
        'In the beginning God created the heavens and the earth.',
      );
      expect(store.readingOf(1), isNull);
      expect(store.voiceServiceUnavailable, isTrue);
      expect(store.voiceUnavailable, isTrue);
    },
  );

  test(
    'a Bible text failure remains visible when voice-over lookup also fails',
    () async {
      repo.chapterFailure = const ServerError('Korean corpus unavailable.');
      repo.readingsFailure = const ServerError('Voice service unavailable.');

      final store = await open('genesis', 1);

      expect(store.error, isA<ServerError>());
      expect(
        (store.error as ServerError).message,
        'Korean corpus unavailable.',
      );
    },
  );

  test(
    'uploading your reading makes it yours and closes the book for you',
    () async {
      final store = await open('genesis', 1);

      final reading = await store.upload(12, clip);

      expect(reading.mine, isTrue);
      expect(store.readingOf(12)!.mine, isTrue);
      expect(store.canRead, isFalse);
      expect(bible.myVerseIn('genesis'), 'Genesis 1:12');
      expect(store.nextOpenVerse, 14);
    },
  );

  test(
    'when someone took the verse first, says so and shows their voice',
    () async {
      final store = await open('genesis', 1);
      // While you were recording, Pastor Ben voiced Genesis 1:12.
      repo.addExampleVoice('en-asv', 'genesis', 1, 12, 'p5');

      await expectLater(
        store.upload(12, clip),
        throwsA(isA<Conflict>().having((e) => e.code, 'code', 'verse_taken')),
      );

      expect(store.readingOf(12)!.readerName, 'Pastor Ben');
      expect(store.canRead, isTrue);
    },
  );

  test(
    'a second book reading is refused even when this screen did not know',
    () async {
      final first = await open('genesis', 1);
      final second = await open('genesis', 1);
      await first.upload(12, clip);

      await expectLater(
        second.upload(14, clip),
        throwsA(isA<Conflict>().having((e) => e.code, 'code', 'book_limit')),
      );
      expect(second.canRead, isFalse);
    },
  );

  test(
    'reporting a voice-over counts once and remembers you reported it',
    () async {
      final store = await open('genesis', 1);

      final outcome = await store.report(2, ReportReason.unclear);

      expect(outcome.reportCount, 1);
      expect(store.readingOf(2)!.reportedByMe, isTrue);
      await expectLater(
        store.report(2, ReportReason.profanity),
        throwsA(isA<Conflict>()),
      );
      expect(store.readingOf(2)!.reportedByMe, isTrue);
    },
  );

  test(
    'the sixth report sends it to the moderators, and it keeps playing',
    () async {
      final store = await open('genesis', 1);
      // Five listeners reported Genesis 1:3 before you.
      final mock = repo;
      for (var i = 0; i < 5; i++) {
        await mock.addExampleReport(
          store.readingOf(3)!.id,
          ReportReason.wrongVerse,
        );
      }

      final outcome = await store.report(3, ReportReason.wrongVerse);

      expect(
        [outcome.reportCount, outcome.status],
        [6, VoiceOverStatus.flagged],
      );
      expect(store.readingOf(3)!.status, VoiceOverStatus.flagged);
    },
  );

  test(
    'a downloaded book reads offline; voices wait for the connection',
    () async {
      await offline.save(
        OfflineBook.fromBundle({
          'translation': {'id': 'en-asv', 'abbreviation': 'ASV'},
          'book': {'id': 'ruth', 'name': 'Ruth'},
          'chapters': [
            {
              'chapter': 1,
              'verses': [
                {
                  'verse': 1,
                  'text':
                      'And it came to pass in the days when the judges judged.',
                },
              ],
            },
          ],
        }),
      );
      repo.offline = true;

      final store = await open('ruth', 1);

      expect(store.error, isNull);
      expect(store.isFromDownload, isTrue);
      expect(store.voicesUnavailable, isTrue);
      expect(store.chapter.verses.single.reference, 'Ruth 1:1');
    },
  );

  test('offline without a download, the chapter fails so the screen can offer to retry', () async {
    repo.offline = true;
    final store = await open('exodus', 1);
    expect(store.error, isA<NetworkError>());
  });

  group('voices downloaded with the book', () {
    Future<void> saveRuth() => offline.save(
      OfflineBook.fromBundle({
        'translation': {'id': 'en-asv', 'abbreviation': 'ASV'},
        'book': {'id': 'ruth', 'name': 'Ruth'},
        'chapters': [
          {
            'chapter': 1,
            'verses': [
              {'verse': 1, 'text': 'And it came to pass in the days when the judges judged.'},
              {'verse': 2, 'text': 'And the name of the man was Elimelech.'},
            ],
          },
        ],
      }),
    );

    test('offline, the chapter plays the downloaded voices from the device', () async {
      await saveRuth();
      repo.offline = true;
      final voices = SavedVoices({
        1: const Reading(id: 'v1', readerName: 'Ana', seconds: 4, localPath: '/voices/v1.m4a'),
      });

      final store = await open('ruth', 1, voices: voices);

      expect(store.error, isNull);
      expect(store.voicesFromDownload, isTrue);
      expect(store.voicesUnavailable, isFalse);
      expect(store.voiceUnavailable, isFalse);
      expect(store.readingOf(1)!.localPath, '/voices/v1.m4a');
      expect(store.readingOf(2), isNull);
      expect(voices.asked, ['en-asv/ruth/1']);
    });

    test('offline without downloaded voices, voices stay unavailable', () async {
      await saveRuth();
      repo.offline = true;

      final store = await open('ruth', 1, voices: SavedVoices(const {}));

      expect(store.voicesFromDownload, isFalse);
      expect(store.voicesUnavailable, isTrue);
    });

    test('online, a voice that is also downloaded plays from the device; a replaced one streams', () async {
      repo.readings = {
        1: const Reading(id: 'v1', readerName: 'Ana', seconds: 4, audioUrl: 'https://api.example/v1/voice-overs/v1/audio'),
        2: const Reading(id: 'v2-new', readerName: 'Ben', seconds: 5, audioUrl: 'https://api.example/v1/voice-overs/v2-new/audio'),
      };
      final voices = SavedVoices({
        1: const Reading(id: 'v1', readerName: 'Ana', seconds: 4, localPath: '/voices/v1.m4a'),
        2: const Reading(id: 'v2-old', readerName: 'Cy', seconds: 3, localPath: '/voices/v2-old.m4a'),
      });

      final store = await open('ruth', 1, voices: voices);

      expect(store.voicesFromDownload, isFalse);
      expect(store.readingOf(1)!.localPath, '/voices/v1.m4a');
      expect(store.readingOf(1)!.audioUrl, isNotNull);
      expect(store.readingOf(2)!.localPath, isNull);
      expect(store.readingOf(2)!.readerName, 'Ben');
    });
  });
}
