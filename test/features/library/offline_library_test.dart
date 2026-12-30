import 'dart:convert';
import 'dart:io';
import 'dart:ui' show TextDirection;

import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/device_offline_library_io.dart';
import 'package:biblenprayer/features/library/offline/device_offline_library_web.dart' show PrefsOfflineLibrary;
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The API's download of Ruth in the ASV, two chapters long.
Map<String, dynamic> ruthBundle() => {
  'format': 'biblenprayer.book.v1',
  'translation': {'id': 'en-asv', 'abbreviation': 'ASV', 'name': 'American Standard Version (1901)', 'language': 'English'},
  'book': {'id': 'ruth', 'name': 'Ruth', 'order': 8, 'chapters': 2},
  'chapters': [
    {
      'chapter': 1,
      'verses': [
        {'verse': 1, 'text': 'And it came to pass in the days when the judges judged.'},
        {'verse': 2, 'text': 'And the name of the man was Elimelech.'},
      ],
    },
    {
      'chapter': 2,
      'verses': [
        {'verse': 1, 'text': 'And Naomi had a kinsman of her husband’s.'},
      ],
    },
  ],
  'generatedAt': '2026-12-03T10:00:00.000Z',
};

void main() {
  test('a downloaded book reads like any chapter', () {
    final book = OfflineBook.fromBundle(ruthBundle());

    final chapter = book.chapter(1)!;
    expect(chapter.verses.map((v) => v.reference), ['Ruth 1:1', 'Ruth 1:2']);
    expect(book.chapter(3), isNull);
    expect(book.info.chapterCount, 2);
  });

  test('a downloaded book keeps the way its text runs, also once saved on the device', () {
    final bundle = ruthBundle();
    (bundle['translation'] as Map<String, dynamic>)['textDirection'] = 'rtl';

    final book = OfflineBook.fromBundle(bundle);

    expect(book.textDirection, TextDirection.rtl);
    expect(OfflineBook.fromJson(book.toJson()).textDirection, TextDirection.rtl);
  });

  test('a book downloaded before the API said reads left to right', () {
    expect(OfflineBook.fromBundle(ruthBundle()).textDirection, TextDirection.ltr);
  });

  for (final (name, make) in <(String, Future<OfflineLibrary> Function())>[
    ('memory', () async => MemoryOfflineLibrary()),
    ('files', () async {
      final dir = await Directory.systemTemp.createTemp('offline-books-');
      addTearDown(() => dir.delete(recursive: true));
      return FileOfflineLibrary(root: () async => dir);
    }),
  ]) {
    group('$name library', () {
      test('saves, lists, reads and removes a book, keeping the others', () async {
        final library = await make();
        final ruth = OfflineBook.fromBundle(ruthBundle());
        final german = OfflineBook.fromBundle({...ruthBundle(), 'translation': {'id': 'de-tkw', 'abbreviation': 'TKW'}});

        await library.save(ruth);
        await library.save(german);
        await library.save(ruth); // saving again replaces it

        expect((await library.list()).map((i) => '${i.version}/${i.bookId}'), unorderedEquals(['en-asv/ruth', 'de-tkw/ruth']));
        final read = await library.read('en-asv', 'ruth');
        expect(read!.chapter(2)!.verses.single.text, 'And Naomi had a kinsman of her husband’s.');

        await library.remove('en-asv', 'ruth');

        expect(await library.read('en-asv', 'ruth'), isNull);
        expect((await library.list()).map((i) => i.version), ['de-tkw']);
      });
    });
  }

  test('files survive a new library instance (an app restart)', () async {
    final dir = await Directory.systemTemp.createTemp('offline-books-');
    addTearDown(() => dir.delete(recursive: true));
    await FileOfflineLibrary(root: () async => dir).save(OfflineBook.fromBundle(ruthBundle()));

    final reopened = FileOfflineLibrary(root: () async => dir);

    expect((await reopened.list()).single.bookName, 'Ruth');
    expect((await reopened.read('en-asv', 'ruth'))!.chapters.length, 2);
  });

  group('files on the device', () {
    late Directory dir;
    String? account;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('offline-books-');
      addTearDown(() => dir.delete(recursive: true));
      account = 'ana';
    });

    FileOfflineLibrary open({bool perAccount = true}) =>
        FileOfflineLibrary(root: () async => dir, account: perAccount ? () => account : null);

    OfflineBook book(String version, String bookId) => OfflineBook.fromBundle({
      ...ruthBundle(),
      'translation': {'id': version, 'abbreviation': version.toUpperCase()},
      'book': {'id': bookId, 'name': bookId, 'order': 1, 'chapters': 2},
    });

    test('two downloads finishing together both stay listed', () async {
      final library = open();

      await Future.wait([library.save(book('en-asv', 'ruth')), library.save(book('en-asv', 'jonah')), library.save(book('de-tkw', 'ruth'))]);

      expect((await library.list()).map((i) => '${i.version}/${i.bookId}'), unorderedEquals(['en-asv/ruth', 'en-asv/jonah', 'de-tkw/ruth']));
    });

    test('a missing or damaged list is rebuilt from the books themselves', () async {
      final library = open();
      await library.save(book('en-asv', 'ruth'));
      await library.save(book('en-asv', 'jonah'));
      final index = File('${dir.path}/offline_books/ana/index.json');

      await index.writeAsString('{not json');
      expect((await open().list()).map((i) => i.bookId), unorderedEquals(['ruth', 'jonah']));

      await index.delete();
      expect((await open().list()).map((i) => i.bookId), unorderedEquals(['ruth', 'jonah']));
    });

    test('each account sees only its own books, and no one sees any while signed out', () async {
      final library = open();
      await library.save(book('en-asv', 'ruth'));

      account = 'ben';
      expect(await library.list(), isEmpty);
      expect(await library.read('en-asv', 'ruth'), isNull);
      await library.save(book('en-asv', 'jonah'));

      account = null;
      expect(await library.list(), isEmpty);
      await expectLater(library.save(book('en-asv', 'mark')), throwsStateError);

      account = 'ana';
      expect((await library.list()).map((i) => i.bookId), ['ruth']);
    });

    test('books saved before accounts had folders move to the first account that opens them', () async {
      await open(perAccount: false).save(book('en-asv', 'ruth'));

      expect((await open().list()).map((i) => i.bookId), ['ruth']);
      account = 'ben';
      expect(await open().list(), isEmpty);
    });
  });

  group('whether a copy is of a draft', () {
    OfflineBook copy(String version, String abbreviation, String? attribution) => OfflineBook.fromBundle({
      ...ruthBundle(),
      'translation': {'id': version, 'abbreviation': abbreviation, 'attribution': ?attribution},
    });
    final oat = copy('ko-oat', 'OAT', 'Draft — not yet human-approved. Open AI Translation (ko-oat).');
    final krv = copy('kor-korean', 'KRV', 'Korean Revised Version (개역한글판), Korean Bible Society, 1961.');
    // Saved before the app kept the credit line.
    final asv = copy('en-asv', 'ASV', null);

    Map<String, bool> drafts(List<OfflineBookInfo> infos) => {for (final i in infos) i.version: i.isDraft};
    const expected = {'ko-oat': true, 'kor-korean': false, 'en-asv': false};

    /// The list as the app wrote it before it kept whether a translation is a draft.
    String earlier(String index) => jsonEncode([
      for (final e in jsonDecode(index) as List<dynamic>) {...e as Map<String, dynamic>}..remove('isDraft'),
    ]);

    test('comes from the credit saved with it', () {
      expect(drafts([oat.info, krv.info, asv.info]), expected);
      expect(OfflineBookInfo.fromJson(oat.info.toJson()).isDraft, isTrue);
    });

    group('in files', () {
      late Directory dir;
      late File index;
      FileOfflineLibrary open() => FileOfflineLibrary(root: () async => dir);

      setUp(() async {
        dir = await Directory.systemTemp.createTemp('offline-books-');
        addTearDown(() => dir.delete(recursive: true));
        index = File('${dir.path}/offline_books/index.json');
        for (final book in [oat, krv, asv]) {
          await open().save(book);
        }
      });

      test('is listed for a new download', () async => expect(drafts(await open().list()), expected));

      test('is found for books downloaded before the list said, and then kept', () async {
        await index.writeAsString(earlier(await index.readAsString()));

        final listed = await open().list();

        expect(drafts(listed), expected);
        expect(listed.map((i) => i.version), ['ko-oat', 'kor-korean', 'en-asv'], reason: 'the order stays');
        expect(jsonDecode(await index.readAsString()), everyElement(contains('isDraft')));
      });

      test('a book that does not read stays listed', () async {
        await index.writeAsString(earlier(await index.readAsString()));
        await File('${dir.path}/offline_books/ko-oat__ruth.json').writeAsString('{not json');

        expect((await open().list()).map((i) => i.version), ['ko-oat', 'kor-korean', 'en-asv']);
      });

      test('saving or removing another book also completes an earlier list', () async {
        await index.writeAsString(earlier(await index.readAsString()));

        await open().remove('en-asv', 'ruth');

        expect(drafts(await open().list()), {'ko-oat': true, 'kor-korean': false});
      });
    });

    test('is found in the browser’s storage too, for new and earlier downloads', () async {
      SharedPreferences.setMockInitialValues({});
      final library = PrefsOfflineLibrary();
      for (final book in [oat, krv, asv]) {
        await library.save(book);
      }
      expect(drafts(await library.list()), expected);

      const key = 'offline_books.index';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, earlier(prefs.getString(key)!));

      expect(drafts(await library.list()), expected);
      expect(prefs.getString(key), contains('isDraft'));
    });
  });
}
