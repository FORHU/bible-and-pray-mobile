import 'dart:io';
import 'dart:ui' show TextDirection;

import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/device_offline_library_io.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
