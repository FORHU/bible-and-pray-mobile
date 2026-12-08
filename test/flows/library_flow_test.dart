import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// No connection: every call to the API fails.
class OfflineBibleRepository extends MockBibleRepository {
  OfflineBibleRepository() : super(latency: Duration.zero);

  @override
  Future<List<Edition>> fetchEditions() async => throw const NetworkError('offline');

  @override
  Future<Chapter> fetchChapter(String version, String bookId, int chapter) async => throw const NetworkError('offline');

  @override
  Future<Map<int, Reading>> fetchReadings(String version, String bookId, int chapter) async => throw const NetworkError('offline');

  @override
  Future<Map<String, Set<int>>> fetchReadChapters(String version) async => throw const NetworkError('offline');

  @override
  Future<Set<int>> setChapterRead(String version, String bookId, int chapter, {required bool read}) async => throw const NetworkError('offline');
}

Future<void> _openBook(WidgetTester tester, String id) async {
  await tapKey(tester, 'nav-bible');
  await tapKey(tester, 'book-$id');
}

void main() {
  testWidgets('offline sandbox action requires an opted-in local build and saves the selected book', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'ruth');
    await tapKey(tester, 'buy-book');

    final action = find.text('Test download (no charge)');
    // The local sandbox test command in the README supplies both of these defines.
    const enabled = bool.fromEnvironment('OFFLINE_SANDBOX');
    const url = String.fromEnvironment('API_BASE_URL');
    if (enabled && Uri.tryParse(url)?.host == '127.0.0.1') {
      expect(find.byKey(const Key('purchase-continue')), findsNothing);
      await tapText(tester, 'Test download (no charge)');
      expect(services.library.owns('ruth'), isTrue);
      expect(services.library.isDownloaded('ruth', 'en-asv'), isTrue);
      expect(find.text('Downloaded'), findsOneWidget);
    } else {
      expect(action, findsNothing);
      expect(find.byKey(const Key('purchase-continue')), findsOneWidget);
      expect(services.library.owns('ruth'), isFalse);
    }
  });

  testWidgets('buying a book, downloading it, and removing the copy keeps it yours', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'ruth');
    expect(find.text(r'Buy for $0.99'), findsOneWidget);

    await tapKey(tester, 'buy-book');
    await tapKey(tester, 'purchase-continue');
    expect(find.textContaining('Test payment (sandbox)'), findsOneWidget);
    await tapKey(tester, 'sandbox-pay');

    expect(find.text('Ruth is yours'), findsOneWidget);
    await tapText(tester, 'Done');

    await tapKey(tester, 'download-book');
    expect(find.text('Ruth saved for offline reading'), findsOneWidget);
    expect(find.text('Downloaded'), findsOneWidget);
    expect(services.library.isDownloaded('ruth', 'en-asv'), isTrue);

    await tapKey(tester, 'remove-download');
    expect(find.text('Ruth removed from this device. You still own it.'), findsOneWidget);
    expect(find.byKey(const Key('download-book')), findsOneWidget);
    expect(find.byKey(const Key('buy-book')), findsNothing);
  });

  testWidgets('a declined payment charges nothing and leaves the book to buy', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'ruth');

    await tapKey(tester, 'buy-book');
    await tapKey(tester, 'purchase-continue');
    await tapKey(tester, 'sandbox-decline');

    expect(find.textContaining('The payment was declined'), findsOneWidget);
    expect(services.library.owns('ruth'), isFalse);
  });

  testWidgets('a book you own downloads without buying again', (tester) async {
    await startApp(tester);
    await _openBook(tester, 'matthew');

    expect(find.byKey(const Key('buy-book')), findsNothing);
    expect(find.textContaining('You own this book'), findsOneWidget);
    await tapKey(tester, 'download-book');

    expect(services.library.isDownloaded('matthew', 'en-asv'), isTrue);
  });

  testWidgets('offline, the downloaded books still open and read', (tester) async {
    final offline = MemoryOfflineLibrary();
    await offline.save(
      OfflineBook.fromBundle({
        'translation': {'id': 'en-asv', 'abbreviation': 'ASV'},
        'book': {'id': 'ruth', 'name': 'Ruth'},
        'chapters': [
          {
            'chapter': 1,
            'verses': [
              {'verse': 1, 'text': 'And it came to pass in the days when the judges judged, that there was a famine in the land.'},
            ],
          },
          for (var chapter = 2; chapter <= 4; chapter++)
            {
              'chapter': chapter,
              'verses': [
                {'verse': 1, 'text': 'Text from downloaded chapter $chapter.'},
              ],
            },
        ],
      }),
    );
    final using = Services(
      authRepository: MockAuthRepository(),
      tokenStore: MemoryTokenStore(),
      bibleRepository: OfflineBibleRepository(),
      libraryRepository: MockLibraryRepository(latency: Duration.zero),
      offlineLibrary: offline,
      prayerRepository: MockPrayerRepository(latency: Duration.zero),
      circleRepository: MockCircleRepository(latency: Duration.zero),
      pointsRepository: MockPointsRepository(latency: Duration.zero),
      playback: SimulatedPlaybackEngine(),
      newRecorder: SimulatedRecorder.new,
    );
    await startApp(tester, using: using);

    await tapKey(tester, 'nav-bible');
    expect(find.text('Your downloaded books'), findsOneWidget);
    await tapKey(tester, 'offline-en-asv-ruth');
    await tapKey(tester, 'chapter-1');

    expect(find.textContaining('there was a famine in the land'), findsOneWidget);
    expect(find.textContaining('You are offline'), findsOneWidget);

    await tapKey(tester, 'mark-read');
    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('Saved on this device. It reaches your account when you are back online.'), findsOneWidget);
    expect(services.bible.reading.hasPending, isTrue);

    for (var chapter = 2; chapter <= 4; chapter++) {
      await tapKey(tester, 'next-chapter');
      expect(find.text('Text from downloaded chapter $chapter.'), findsOneWidget);
    }
    expect(find.byKey(const Key('next-chapter')), findsNothing);
    await tapKey(tester, 'previous-chapter');
    expect(find.text('Text from downloaded chapter 3.'), findsOneWidget);
  });
}
