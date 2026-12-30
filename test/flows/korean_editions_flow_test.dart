import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/bible_preferences.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _krv = 'kor-korean';
const _oat = 'ko-oat';

/// The example Bible plus both Korean translations, as the API lists them: KRV first.
class _KoreanCatalogue extends MockBibleRepository {
  _KoreanCatalogue() : super(latency: Duration.zero);

  final _read = <String, Map<String, Set<int>>>{_krv: {}, _oat: {}};

  @override
  Future<List<Edition>> fetchEditions() async => [
    ...await super.fetchEditions(),
    Edition.fromJson(const {
      'id': _krv,
      'name': 'Korean Revised Version',
      'abbreviation': 'KRV',
      'language': '한국어',
      'languageCode': 'ko',
      'attribution': 'Korean Revised Version (개역한글판), Korean Bible Society, 1961.',
    }),
    Edition.fromJson(const {
      'id': _oat,
      'name': 'Bible: OAT',
      'abbreviation': 'OAT',
      'language': '한국어',
      'languageCode': 'ko',
      'source': 'seeded',
      'attribution': 'Draft — not yet human-approved. Open AI Translation (ko-oat).',
    }),
  ];

  @override
  Future<List<Book>> fetchBooks(String version) async => _read.containsKey(version)
      ? const [Book(id: 'genesis', name: '창세기', order: 1, chapters: 50, totalVerses: 1533)]
      : await super.fetchBooks(version);

  @override
  Future<Chapter> fetchChapter(String version, String bookId, int chapter) async => _read.containsKey(version)
      ? Chapter(
          book: '창세기',
          bookId: bookId,
          number: chapter,
          verses: [Verse(book: '창세기', bookId: bookId, chapter: chapter, number: 1, text: '$version $chapter')],
        )
      : await super.fetchChapter(version, bookId, chapter);

  @override
  Future<Map<String, Set<int>>> fetchReadChapters(String version) async =>
      _read[version] ?? await super.fetchReadChapters(version);

  @override
  Future<Set<int>> setChapterRead(String version, String bookId, int chapter, {required bool read}) async {
    final books = _read[version];
    if (books == null) return super.setChapterRead(version, bookId, chapter, read: read);
    final chapters = books[bookId] ??= {};
    read ? chapters.add(chapter) : chapters.remove(chapter);
    return {...chapters};
  }
}

Services _services(_KoreanCatalogue bible, {BiblePreferences? preferences}) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: bible,
  biblePreferences: preferences,
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

Finder _in(String key, String text) => find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

Future<void> _openRegionPicker(WidgetTester tester) async {
  await tapKey(tester, 'top-bar-region');
  await tapKey(tester, 'region-bible-language-field');
}

void main() {
  testWidgets('the top-bar picker lists KRV and OAT apart and names the one in use', (tester) async {
    await startApp(tester, using: _services(_KoreanCatalogue()));
    await _openRegionPicker(tester);
    expect(_in('edition-$_krv', '한국어 · KRV'), findsOneWidget);
    expect(_in('edition-$_oat', '한국어 · OAT · Draft'), findsOneWidget);

    await tapKey(tester, 'edition-$_oat');
    expect(services.bible.version, _oat);
    expect(_in('region-bible-language-field', '한국어'), findsOneWidget);
    expect(_in('region-bible-language-field', 'Bible: OAT · Draft'), findsOneWidget);

    // The same language, so this used to be impossible: Korean was already chosen.
    await tapKey(tester, 'region-bible-language-field');
    await tapKey(tester, 'edition-$_krv');
    expect(services.bible.version, _krv);
    expect(_in('region-bible-language-field', 'Bible: KRV'), findsOneWidget);
  });

  testWidgets('the Bible tab says when the translation in use is a draft', (tester) async {
    await startApp(tester, using: _services(_KoreanCatalogue()));
    await tapKey(tester, 'nav-bible');
    await _openRegionPicker(tester);
    await tapKey(tester, 'edition-$_oat');
    await tapText(tester, 'Done');

    expect(find.text('한국어 · OAT · Draft · Round 1'), findsOneWidget);
  });

  testWidgets('a chapter switches between KRV and OAT and stays open', (tester) async {
    await startApp(tester, using: _services(_KoreanCatalogue()));
    await services.bible.setVersion(_krv);
    await goToRoute(tester, '/bible/genesis/3');
    expect(find.text('$_krv 3'), findsOneWidget);

    await tapKey(tester, 'chapter-edition-selector');
    await tapKey(tester, 'edition-$_oat');
    expect(find.text('$_oat 3'), findsOneWidget);
    expect(find.text('창세기 3'), findsOneWidget);
    expect(_in('chapter-edition-selector', '한국어 · OAT · Draft'), findsOneWidget);

    await tapKey(tester, 'chapter-edition-selector');
    await tapKey(tester, 'edition-$_krv');
    expect(find.text('$_krv 3'), findsOneWidget);
    expect(_in('chapter-edition-selector', '한국어 · KRV'), findsOneWidget);
  });

  testWidgets('KRV and OAT keep their own reading progress', (tester) async {
    await startApp(tester, using: _services(_KoreanCatalogue()));
    await services.bible.setVersion(_oat);
    await goToRoute(tester, '/bible/genesis/3');
    await tapKey(tester, 'mark-read');
    expect(find.text('Marked as read'), findsOneWidget);

    await tapKey(tester, 'chapter-edition-selector');
    await tapKey(tester, 'edition-$_krv');
    expect(find.text('Mark as read'), findsOneWidget);
    expect(services.bible.bookById('genesis')!.chaptersRead, 0);

    await tapKey(tester, 'chapter-edition-selector');
    await tapKey(tester, 'edition-$_oat');
    expect(find.text('Marked as read'), findsOneWidget);
    expect(services.bible.bookById('genesis')!.chaptersRead, 1);
  });

  testWidgets('OAT is still chosen after a restart, not the first Korean translation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await startApp(tester, using: _services(_KoreanCatalogue(), preferences: DeviceBiblePreferences()));
    await _openRegionPicker(tester);
    await tapKey(tester, 'edition-$_oat');

    await tester.pumpWidget(const SizedBox());
    await startApp(tester, using: _services(_KoreanCatalogue(), preferences: DeviceBiblePreferences()));

    expect(services.bible.version, _oat);
    await goToRoute(tester, '/bible/genesis');
    expect(_in('book-edition-selector', '한국어 · OAT · Draft'), findsOneWidget);
  });
}
