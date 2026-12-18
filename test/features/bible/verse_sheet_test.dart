import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/sheets/verse_sheet.dart';
import 'package:biblenprayer/features/bible/stores/chapter_store.dart';
import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/shared/components/recorder_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../flows/helpers.dart' show recordFor, tapKey;

class _VoiceLookupRepository extends MockBibleRepository {
  _VoiceLookupRepository() : super(latency: Duration.zero);

  ApiException? voiceFailure;

  @override
  Future<Map<int, Reading>> fetchReadings(
    String version,
    String bookId,
    int chapter,
  ) async {
    if (voiceFailure case final failure?) throw failure;
    return super.fetchReadings(version, bookId, chapter);
  }
}

void main() {
  late _VoiceLookupRepository repository;
  late MemoryOfflineLibrary offline;
  late ChapterStore store;

  setUp(() async {
    final previousServices = services;
    services = Services.mock(latency: Duration.zero);
    addTearDown(() => services = previousServices);
    await services.bible.load();
    repository = _VoiceLookupRepository();
    offline = MemoryOfflineLibrary();
    store = ChapterStore(
      repository: repository,
      bible: services.bible,
      offline: offline,
      version: 'en-asv',
      bookId: 'genesis',
      number: 1,
    );
    addTearDown(store.dispose);
  });

  Future<void> openSheet(WidgetTester tester) async {
    await store.load();
    expect(store.error, isNull);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: VerseSheet(store: store, verse: 12)),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectReadableWithoutRecorder() {
    expect(find.text(store.chapter.verse(12)!.text), findsOneWidget);
    expect(find.byType(RecorderPanel), findsNothing);
    expect(find.byKey(const Key('recorder-mic')), findsNothing);
    expect(find.byKey(const Key('upload-verse')), findsNothing);
    expect(find.text('This verse is yours to voice.'), findsNothing);
  }

  testWidgets(
    'failed voice lookup keeps Scripture readable without recording controls',
    (tester) async {
      repository.voiceFailure = const ServerError('Voice service unavailable.');

      await openSheet(tester);

      expectReadableWithoutRecorder();
      expect(
        find.text('Voice recordings are temporarily unavailable.'),
        findsOneWidget,
      );
      expect(find.text('You are offline.'), findsNothing);
    },
  );

  testWidgets('cached Scripture keeps the existing offline voice message', (
    tester,
  ) async {
    final chapter = await repository.fetchChapter('en-asv', 'genesis', 1);
    await offline.save(
      OfflineBook(
        version: 'en-asv',
        bookId: 'genesis',
        bookName: chapter.book,
        translation: 'ASV',
        chapters: {
          1: [for (final verse in chapter.verses) (verse.number, verse.text)],
        },
        downloadedAt: DateTime.utc(2026, 1, 1),
      ),
    );
    repository.voiceFailure = const NetworkError('offline');

    await openSheet(tester);

    expectReadableWithoutRecorder();
    expect(find.text('You are offline.'), findsOneWidget);
    expect(
      find.text(
        'You are offline. Voices and recording come back when you are connected.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Voice recordings are temporarily unavailable.'),
      findsNothing,
    );
  });

  testWidgets('available voice service retains recording and upload behavior', (
    tester,
  ) async {
    await openSheet(tester);

    expect(find.text(store.chapter.verse(12)!.text), findsOneWidget);
    expect(find.byType(RecorderPanel), findsOneWidget);
    expect(find.byKey(const Key('upload-verse')), findsOneWidget);
    expect(
      find.text('Voice recordings are temporarily unavailable.'),
      findsNothing,
    );

    await recordFor(tester, const Duration(seconds: 4));
    await tapKey(tester, 'upload-verse');

    expect(find.text('Uploaded'), findsOneWidget);
    expect(store.readingOf(12)!.isMine, isTrue);
  });

  group('recording agreement', () {
    testWidgets('a signed-in reader agrees before the recorder shows', (tester) async {
      services.session.signInAsExample();
      repository.agreedToRecording = false;

      await openSheet(tester);

      expect(find.byKey(const Key('recording-agreement')), findsOneWidget);
      expect(find.text('Before you record'), findsOneWidget);
      expect(find.byType(RecorderPanel), findsNothing);
      expect(find.byKey(const Key('upload-verse')), findsNothing);

      await tapKey(tester, 'accept-recording-agreement');

      expect(repository.agreedToRecording, isTrue);
      expect(find.byKey(const Key('recording-agreement')), findsNothing);
      expect(find.byType(RecorderPanel), findsOneWidget);

      await recordFor(tester, const Duration(seconds: 4));
      await tapKey(tester, 'upload-verse');

      expect(find.text('Uploaded'), findsOneWidget);
    });

    testWidgets('a reader who already agreed goes straight to the recorder', (tester) async {
      services.session.signInAsExample();

      await openSheet(tester);

      expect(find.byKey(const Key('recording-agreement')), findsNothing);
      expect(find.byType(RecorderPanel), findsOneWidget);
    });

    testWidgets('new wording while it is open is shown again to be agreed', (tester) async {
      services.session.signInAsExample();
      repository.agreedToRecording = false;
      await openSheet(tester);

      repository.recordingAgreementVersion = 'example-2';
      await tapKey(tester, 'accept-recording-agreement');

      expect(repository.agreedToRecording, isFalse);
      expect(find.text('The recording agreement has changed. Read the new one and agree again.'), findsOneWidget);
      expect(find.byType(RecorderPanel), findsNothing);

      await tapKey(tester, 'accept-recording-agreement');

      expect(repository.agreedToRecording, isTrue);
      expect(find.byType(RecorderPanel), findsOneWidget);
    });

    testWidgets('signed out, the recorder shows as before', (tester) async {
      repository.agreedToRecording = false;

      await openSheet(tester);

      expect(find.byKey(const Key('recording-agreement')), findsNothing);
      expect(find.byType(RecorderPanel), findsOneWidget);
    });
  });
}
