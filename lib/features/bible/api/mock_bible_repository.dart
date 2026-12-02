import '../../../shared/scene.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'bible_repository.dart';
import 'mock_bible_data.dart';

export 'bible_repository.dart';

/// Serves the prototype's example data with a short delay, like a network would.
/// Every language returns the same English text for now, as in the prototype.
class MockBibleRepository implements BibleRepository {
  MockBibleRepository({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  @override
  Future<List<Edition>> fetchEditions() => _respond(() => MockBibleData.editions);

  @override
  Future<List<Book>> fetchBooks(String language) => _respond(() => MockBibleData.books);

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String language) => _respond(
    () => const VerseOfTheDay(
      verse: Verse(book: 'Psalm', chapter: 23, number: 1, text: MockBibleData.psalm23v1),
      readerId: MockBibleData.verseOfTheDayReader,
    ),
  );

  @override
  Future<Chapter> fetchChapter(String language, String book, int chapter) => _respond(() {
    if (book != 'Genesis' || chapter != 1) throw ChapterNotAvailable(book, chapter);
    return Chapter(
      book: 'Genesis',
      number: 1,
      title: 'In the beginning',
      artwork: Scene.dawn,
      verses: [
        for (var i = 0; i < MockBibleData.genesis1.length; i++)
          Verse(book: 'Genesis', chapter: 1, number: i + 1, text: MockBibleData.genesis1[i]),
      ],
    );
  });

  @override
  Future<Map<int, Reading>> fetchReadings(String language, String book, int chapter) => _respond(() {
    if (book != 'Genesis' || chapter != 1) throw ChapterNotAvailable(book, chapter);
    return MockBibleData.genesis1Readings();
  });

  @override
  Future<List<ChurchStanding>> fetchChurchRace() => _respond(() => MockBibleData.churchRace);

  @override
  Future<int> fetchMyBooksVoiced() => _respond(() => MockBibleData.myBooksVoiced);

  @override
  Future<Reading> uploadReading(Verse verse, Duration length) => _respond(
    () => Reading(readerId: null, seconds: length.inMilliseconds < 3000 ? 3 : (length.inMilliseconds / 1000).round()),
  );

  @override
  Future<void> reportRecording(Verse verse, String reason) => _respond(() {});

  @override
  Future<ReportQueue> fetchReportQueue() => _respond(MockBibleData.reportQueue);

  @override
  Future<void> resolveReport(String reportId, {required bool remove}) => _respond(() {});
}
