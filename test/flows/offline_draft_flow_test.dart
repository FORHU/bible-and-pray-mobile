import 'dart:convert';

import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/device_offline_library_web.dart' show PrefsOfflineLibrary;
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';
import 'library_flow_test.dart' show OfflineBibleRepository;

const _krv = {
  'id': 'kor-korean',
  'name': 'Korean Revised Version',
  'abbreviation': 'KRV',
  'language': '한국어',
  'attribution': 'Korean Revised Version (개역한글판), Korean Bible Society, 1961.',
};
const _oat = {
  'id': 'ko-oat',
  'name': 'Bible: OAT',
  'abbreviation': 'OAT',
  'language': '한국어',
  'attribution': 'Draft — not yet human-approved. Open AI Translation (ko-oat).',
};

OfflineBook _genesis(Map<String, String> translation) => OfflineBook.fromBundle({
  'translation': translation,
  'book': {'id': 'genesis', 'name': '창세기'},
  'chapters': [
    {
      'chapter': 1,
      'verses': [
        {'verse': 1, 'text': '${translation['abbreviation']} 1:1'},
      ],
    },
  ],
});

/// Genesis on this device in KRV and OAT. [earlier] is as the app saved it before its list said
/// which translations are drafts.
Future<OfflineLibrary> _onDevice({required bool earlier}) async {
  SharedPreferences.setMockInitialValues({});
  final library = PrefsOfflineLibrary();
  await library.save(_genesis(_krv));
  await library.save(_genesis(_oat));
  if (earlier) {
    const key = 'offline_books.index';
    final prefs = await SharedPreferences.getInstance();
    final entries = jsonDecode(prefs.getString(key)!) as List<dynamic>;
    await prefs.setString(
      key,
      jsonEncode([for (final e in entries) {...e as Map<String, dynamic>}..remove('isDraft')]),
    );
  }
  return library;
}

/// The example Bible plus both Korean translations.
class _KoreanCatalogue extends MockBibleRepository {
  _KoreanCatalogue({this.offlineVoices = false}) : super(latency: Duration.zero);

  final bool offlineVoices;

  @override
  Future<List<Edition>> fetchEditions() async => [
    ...await super.fetchEditions(),
    for (final row in [_krv, _oat]) Edition.fromJson({...row, 'offlineVoices': offlineVoices}),
  ];

  @override
  Future<List<Book>> fetchBooks(String version) async => version == _krv['id'] || version == _oat['id']
      ? const [Book(id: 'genesis', name: '창세기', order: 1, chapters: 1, totalVerses: 1)]
      : await super.fetchBooks(version);
}

Services _services(BibleRepository bible, OfflineLibrary offline) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: bible,
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: offline,
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

Finder _in(String key, String text) => find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

void main() {
  for (final (saved, earlier) in [('a new download', false), ('a download from an earlier version of the app', true)]) {
    group(saved, () {
      for (final (id, name) in [('ko-oat', 'OAT · Draft'), ('kor-korean', 'KRV')]) {
        testWidgets('of $id reads as "$name" on every offline screen', (tester) async {
          await startApp(tester, using: _services(OfflineBibleRepository(), await _onDevice(earlier: earlier)));
          await tapKey(tester, 'nav-bible');

          expect(_in('offline-$id-genesis', '$name · 1 chapter'), findsOneWidget);

          await tapKey(tester, 'offline-$id-genesis');
          expect(find.text('$name · Downloaded'), findsOneWidget, reason: 'the book page');

          await tapKey(tester, 'chapter-1');
          expect(find.text('$name · Downloaded'), findsOneWidget, reason: 'the chapter');

          await tester.tap(find.textContaining('1:1', findRichText: true).last);
          await settle(tester);
          expect(find.text('창세기 1:1 · $name'), findsOneWidget, reason: 'the verse sheet');
        });

        testWidgets('of $id is named "$name" in the offline panel and your offline books', (tester) async {
          await startApp(tester, using: _services(_KoreanCatalogue(), await _onDevice(earlier: earlier)));
          await services.bible.setVersion(id);
          await goToRoute(tester, '/bible/genesis');

          expect(find.text('창세기 ($name) is on this device and reads without internet.'), findsOneWidget);

          await goToRoute(tester, '/points');
          expect(_in('offline-genesis', '1 chapter · KRV, OAT · Draft'), findsOneWidget);
        });
      }
    });
  }

  testWidgets('your offline books name the copy on this device, not the translation in use', (tester) async {
    final offline = MemoryOfflineLibrary();
    await offline.save(_genesis(_oat));
    await startApp(tester, using: _services(_KoreanCatalogue(), offline));
    await services.bible.setVersion('kor-korean');
    await goToRoute(tester, '/points');

    expect(_in('offline-genesis', '1 chapter · OAT · Draft'), findsOneWidget);
  });

  for (final (id, title) in [('ko-oat', '창세기 (OAT · Draft)'), ('kor-korean', '창세기')]) {
    testWidgets('with its voices downloaded, the panel names $id as $title', (tester) async {
      final offline = await _onDevice(earlier: false);
      await startApp(tester, using: _services(_KoreanCatalogue(offlineVoices: true), offline));
      await services.bible.setVersion(id);
      await goToRoute(tester, '/bible/genesis');
      await tapKey(tester, 'download-voices');

      expect(find.text('The voices of $title are on this device and play without internet.'), findsOneWidget);
    });
  }

  testWidgets('the longer label fits a narrow phone with large text', (tester) async {
    await startApp(tester, using: _services(OfflineBibleRepository(), await _onDevice(earlier: false)));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    // Only the downloaded book's screens are under test: drop anything Home reported at this size.
    tester.takeException();

    await goToRoute(tester, '/bible/genesis?version=ko-oat');
    expect(tester.takeException(), isNull);
    expect(find.text('OAT · Draft · Downloaded'), findsOneWidget);
    await goToRoute(tester, '/bible/genesis/1?version=ko-oat');
    expect(tester.takeException(), isNull);
    expect(find.text('OAT · Draft · Downloaded'), findsOneWidget);
  });
}
