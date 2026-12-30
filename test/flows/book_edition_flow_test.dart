import 'dart:async';

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';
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
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;

import 'helpers.dart';

/// The example Bible plus a second English translation and a Korean one that only has Genesis,
/// with switches for slow and failing book lists.
class _Catalogue extends MockBibleRepository {
  _Catalogue() : super(latency: Duration.zero);

  bool booksFail = false;

  /// The translation whose chapters cannot load.
  String? chaptersFail;
  Completer<void>? hold;

  @override
  Future<List<Edition>> fetchEditions() async => [
    ...await super.fetchEditions(),
    const Edition(id: 'en-draft', language: 'English', languageCode: 'en', translation: 'Draft', name: 'English draft'),
    const Edition(id: 'kor-korean', language: '한국어', languageCode: 'ko', translation: 'KRV', name: '개역한글판'),
  ];

  @override
  Future<Chapter> fetchChapter(String version, String bookId, int chapter) {
    if (version == chaptersFail) throw const NetworkError('offline');
    return super.fetchChapter(version, bookId, chapter);
  }

  @override
  Future<List<Book>> fetchBooks(String version) async {
    await hold?.future;
    if (booksFail) throw const NetworkError('offline');
    return switch (version) {
      'kor-korean' => const [Book(id: 'genesis', name: '창세기', order: 1, chapters: 50, totalVerses: 1533)],
      'en-draft' => await super.fetchBooks('en-asv'),
      _ => await super.fetchBooks(version),
    };
  }
}

Services _services(_Catalogue bible) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: bible,
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

const _selector = Key('book-edition-selector');

Future<void> _openBook(WidgetTester tester, String id) async {
  await tapKey(tester, 'nav-bible');
  await tapKey(tester, 'book-$id');
}

Future<void> _choose(WidgetTester tester, String version) async {
  await tapKey(tester, 'book-edition-selector');
  await tapKey(tester, 'edition-$version');
}

Future<void> _chooseInChapter(WidgetTester tester, String version) async {
  await tapKey(tester, 'chapter-edition-selector');
  await tapKey(tester, 'edition-$version');
}

Finder _onChapterSelector(String label) =>
    find.descendant(of: find.byKey(const Key('chapter-edition-selector')), matching: find.text(label));

Finder _onSelector(String label) => find.descendant(of: find.byKey(_selector), matching: find.text(label));

void main() {
  testWidgets('the book page names its translation and switches it in place', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'genesis');
    expect(_onSelector('English · ASV'), findsOneWidget);
    expect(tester.getSize(find.byKey(_selector)).height, greaterThanOrEqualTo(48));

    await _choose(tester, 'de-tkw');

    expect(_onSelector('Deutsch · TKW'), findsOneWidget);
    expect(find.text('1. Mose'), findsOneWidget, reason: 'still the same book, in German');
    expect(find.byKey(const Key('chapter-50')), findsOneWidget);
    expect(services.bible.version, 'de-tkw');
  });

  testWidgets('chapters open in the chosen translation, and back returns to the same book', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'genesis');
    await _choose(tester, 'arb-kehm');

    await tapKey(tester, 'chapter-1');
    expect(find.text(MockBibleData.genesis1Kehm.first), findsOneWidget);
    await tapKey(tester, 'next-chapter');
    expect(find.byKey(const Key('previous-chapter')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(_onSelector('العربية · KEHM'), findsOneWidget);
  });

  group('the chapter title', () {
    testWidgets('names the book as the chosen translation does, from chapter to chapter and back', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-1');
      expect(find.text('Genesis 1'), findsOneWidget);
      await tapKey(tester, 'chapter-back');

      await _choose(tester, 'de-tkw');
      await tapKey(tester, 'chapter-1');
      expect(find.text('1. Mose 1'), findsOneWidget);
      expect(find.text('Genesis 1'), findsNothing);

      await tapKey(tester, 'next-chapter');
      expect(find.text('1. Mose 2'), findsOneWidget);
      await tapKey(tester, 'previous-chapter');
      expect(find.text('1. Mose 1'), findsOneWidget);

      await tapKey(tester, 'chapter-back');
      expect(find.text('1. Mose'), findsOneWidget);

      await _choose(tester, 'en-asv');
      await tapKey(tester, 'chapter-1');
      expect(find.text('Genesis 1'), findsOneWidget);
    });

    testWidgets('changes with the translation while the chapter is open, on the same chapter', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-2');
      expect(find.text('Genesis 2'), findsOneWidget);

      unawaited(services.bible.setVersion('de-tkw'));
      await settle(tester);

      expect(find.text('1. Mose 2'), findsOneWidget);
      expect(find.text('Genesis 2'), findsNothing);
      expect(find.text('Chapter 2 of 50'), findsOneWidget);
    });

    testWidgets('of a downloaded copy is in that copy’s translation', (tester) async {
      await startApp(tester);
      await services.bible.setVersion('de-tkw');
      await services.library.download('genesis', 'de-tkw');
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-1');

      expect(find.text('1. Mose 1'), findsOneWidget);
    });
  });

  group('changing the translation inside a chapter', () {
    testWidgets('keeps the book and chapter, with the new text, titles and pager', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-1');
      expect(_onChapterSelector('English · ASV'), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('chapter-edition-selector'))).height, greaterThanOrEqualTo(48));

      await _chooseInChapter(tester, 'de-tkw');

      expect(_onChapterSelector('Deutsch · TKW'), findsOneWidget);
      expect(find.text('1. Mose 1'), findsOneWidget);
      expect(find.text(MockBibleData.genesis1Asv.first), findsNothing);
      expect(find.text(MockBibleData.genesis1Tkw.first), findsOneWidget);

      await tapKey(tester, 'next-chapter');
      expect(find.text('1. Mose 2'), findsOneWidget);
      await tapKey(tester, 'chapter-back');
      expect(find.text('1. Mose'), findsOneWidget);
      expect(_onSelector('Deutsch · TKW'), findsOneWidget);
    });

    testWidgets('closing the list keeps the chapter as it was', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-2');
      await tapKey(tester, 'chapter-edition-selector');
      await tester.binding.handlePopRoute();
      await settle(tester);

      expect(find.text('Genesis 2'), findsOneWidget);
      expect(services.bible.version, 'en-asv');
    });

    testWidgets('chapters marked read stay with their translation', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-2');
      await services.bible.reading.setRead('en-asv', 'genesis', 2, read: true);
      await settle(tester);
      expect(find.text('Marked as read'), findsOneWidget);

      await _chooseInChapter(tester, 'de-tkw');
      expect(find.text('Mark as read'), findsOneWidget);

      await _chooseInChapter(tester, 'en-asv');
      expect(find.text('Marked as read'), findsOneWidget);
    });

    testWidgets('past the end of the book in the new one, shows its last chapter', (tester) async {
      await startApp(tester);
      await _openBook(tester, 'malachi');
      await tapKey(tester, 'chapter-4');

      await _chooseInChapter(tester, 'de-tkw');
      expect(find.text('Chapter 3 of 3'), findsOneWidget);
      expect(find.byKey(const Key('next-chapter')), findsNothing);

      await _chooseInChapter(tester, 'en-asv');
      expect(find.text('Chapter 4 of 4'), findsOneWidget);
    });

    testWidgets('opened over Home, back still returns to Home', (tester) async {
      await startApp(tester);
      unawaited(GoRouter.of(tester.element(find.byKey(const Key('nav-home')))).push('/bible/genesis/1'));
      await settle(tester);

      await _chooseInChapter(tester, 'de-tkw');
      expect(find.text('1. Mose 1'), findsOneWidget);
      await tapKey(tester, 'chapter-back');

      expect(find.text('Happening today'), findsOneWidget);
    });

    testWidgets('a version in the address gives way to the one chosen', (tester) async {
      await startApp(tester);
      await goToRoute(tester, '/bible/genesis/2?version=en-asv');

      await _chooseInChapter(tester, 'de-tkw');

      expect(find.text('1. Mose 2'), findsOneWidget);
    });

    testWidgets('in a circle’s reading, back and paging still belong to the circle', (tester) async {
      await startApp(tester);
      final router = GoRouter.of(tester.element(find.byKey(const Key('nav-home'))));
      var returned = false;
      unawaited(router.push<void>('/bible/genesis/1?version=en-asv&from=circle').then((_) => returned = true));
      await settle(tester);

      await _chooseInChapter(tester, 'de-tkw');
      expect(find.text('1. Mose 1'), findsOneWidget);
      await tapKey(tester, 'next-chapter');
      expect(find.text('1. Mose 2'), findsOneWidget);
      expect(returned, isFalse);

      await tapKey(tester, 'chapter-back');
      expect(find.text('Happening today'), findsOneWidget, reason: 'where the reading was opened from');
      expect(returned, isTrue, reason: 'the circle hears back, to sync the reading');
    });

    testWidgets('when the chapter cannot load, another can be chosen or the same tried again', (tester) async {
      final bible = _Catalogue()..chaptersFail = 'de-tkw';
      await startApp(tester, using: _services(bible));
      await _openBook(tester, 'genesis');
      await tapKey(tester, 'chapter-2');

      await _chooseInChapter(tester, 'de-tkw');
      expect(find.text('Could not load this screen'), findsOneWidget);
      expect(find.text('1. Mose 2'), findsOneWidget);

      await _chooseInChapter(tester, 'en-asv');
      expect(find.text('Genesis 2'), findsOneWidget);
      expect(find.text('Could not load this screen'), findsNothing);

      await _chooseInChapter(tester, 'de-tkw');
      bible.chaptersFail = null;
      await tapKey(tester, 'chapter-retry');
      expect(find.text('Could not load this screen'), findsNothing);
      expect(find.byKey(const Key('verse-1')), findsOneWidget);
    });
  });

  testWidgets('a book with a different number of chapters shows those of the translation', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'malachi');
    expect(find.byKey(const Key('chapter-4')), findsOneWidget);

    await _choose(tester, 'de-tkw');

    expect(find.byKey(const Key('chapter-3')), findsOneWidget);
    expect(find.byKey(const Key('chapter-4')), findsNothing);
  });

  testWidgets('reading progress is kept per translation and comes back', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'ruth');
    expect(find.bySemanticsLabel(RegExp('^Chapter 1, read')), findsOneWidget);

    await _choose(tester, 'de-tkw');
    expect(find.bySemanticsLabel(RegExp('^Chapter 1, read')), findsNothing);

    await _choose(tester, 'en-asv');
    expect(find.bySemanticsLabel(RegExp('^Chapter 1, read')), findsOneWidget);
  });

  testWidgets('closing the list without choosing changes nothing', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'genesis');
    await tapKey(tester, 'book-edition-selector');
    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(_onSelector('English · ASV'), findsOneWidget);
  });

  testWidgets('a language with two translations offers both', (tester) async {
    await startApp(tester, using: _services(_Catalogue()));
    await _openBook(tester, 'genesis');

    await _choose(tester, 'en-draft');

    expect(services.bible.version, 'en-draft');
    expect(_onSelector('English · Draft'), findsOneWidget);
    expect(find.text('Genesis'), findsOneWidget);
  });

  testWidgets('a translation without this book says so, and another can be chosen', (tester) async {
    await startApp(tester, using: _services(_Catalogue()));
    await _openBook(tester, 'ruth');

    await _choose(tester, 'kor-korean');
    expect(find.text('This book is not available'), findsOneWidget);
    expect(_onSelector('한국어 · KRV'), findsOneWidget);

    await _choose(tester, 'en-asv');
    expect(find.text('Ruth'), findsOneWidget);
  });

  testWidgets('while the books load the page waits, with the new translation named', (tester) async {
    final bible = _Catalogue();
    await startApp(tester, using: _services(bible));
    await _openBook(tester, 'genesis');
    bible.hold = Completer();

    await _choose(tester, 'de-tkw');
    expect(_onSelector('Deutsch · TKW'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('This book is not available'), findsNothing);

    bible.hold!.complete();
    await settle(tester);
    expect(find.text('1. Mose'), findsOneWidget);
  });

  testWidgets('when the books cannot load, the page can try again or go back to a loaded one', (tester) async {
    final bible = _Catalogue();
    await startApp(tester, using: _services(bible));
    await _openBook(tester, 'genesis');
    bible.booksFail = true;

    await _choose(tester, 'de-tkw');
    expect(find.text('The Deutsch books could not load'), findsOneWidget);

    await _choose(tester, 'en-asv');
    expect(find.text('Genesis'), findsOneWidget);
    expect(services.bible.booksError, isNull, reason: 'the English books are loaded');

    await _choose(tester, 'de-tkw');
    bible.booksFail = false;
    await tapKey(tester, 'book-retry');
    expect(find.text('1. Mose'), findsOneWidget);
  });

  testWidgets('a version in the address gives way to the translation chosen', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await goToRoute(tester, '/bible/genesis?version=en-asv');

    await _choose(tester, 'de-tkw');

    expect(find.text('1. Mose'), findsOneWidget);
    expect(_onSelector('Deutsch · TKW'), findsOneWidget);
  });

  testWidgets('a downloaded copy in another translation can be left for the chosen one', (tester) async {
    await startApp(tester);
    await services.library.download('ruth', 'en-asv');
    await services.bible.setVersion('de-tkw');
    await tapKey(tester, 'nav-bible');
    await goToRoute(tester, '/bible/ruth?version=en-asv');
    expect(_onSelector('ASV · Downloaded'), findsOneWidget);

    // Already the app's translation, but not the one on screen.
    await _choose(tester, 'de-tkw');

    expect(_onSelector('Deutsch · TKW'), findsOneWidget);
  });

  testWidgets('the selector and its list fit a narrow phone with large text', (tester) async {
    await startApp(tester, using: _services(_Catalogue()));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    // Only the book page is under test here: drop anything Home reported at this size.
    tester.takeException();
    await goToRoute(tester, '/bible/genesis');
    tester.takeException();
    await tapKey(tester, 'book-edition-selector');
    expect(tester.takeException(), isNull);
    await tapKey(tester, 'edition-kor-korean');
    expect(tester.takeException(), isNull);
    expect(find.text('창세기'), findsOneWidget);
  });
}
