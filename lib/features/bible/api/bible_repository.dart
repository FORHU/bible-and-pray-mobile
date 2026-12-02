import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/report.dart';
import '../models/verse.dart';

/// Everything the Bible screens need from the backend. `MockBibleRepository` stands in until the
/// API exists; a real implementation only has to satisfy this interface.
abstract interface class BibleRepository {
  /// One edition per language, in race order (most Bibles finished first).
  Future<List<Edition>> fetchEditions();
  Future<List<Book>> fetchBooks(String language);
  Future<VerseOfTheDay> fetchVerseOfTheDay(String language);

  /// Throws [ChapterNotAvailable] when the chapter has no text yet.
  Future<Chapter> fetchChapter(String language, String book, int chapter);

  /// The one reading of each voiced verse, by verse number. Open verses are missing.
  Future<Map<int, Reading>> fetchReadings(String language, String book, int chapter);

  Future<List<ChurchStanding>> fetchChurchRace();

  /// In how many books the signed-in reader has read a verse.
  Future<int> fetchMyBooksVoiced();

  /// Uploads your reading of an open verse and returns it as stored.
  Future<Reading> uploadReading(Verse verse, Duration length);

  Future<void> reportRecording(Verse verse, String reason);

  // Admin

  Future<ReportQueue> fetchReportQueue();

  /// Removes the recording (its verse opens for the next person) or keeps it.
  Future<void> resolveReport(String reportId, {required bool remove});
}

class ChapterNotAvailable implements Exception {
  const ChapterNotAvailable(this.book, this.chapter);

  final String book;
  final int chapter;

  @override
  String toString() => '$book $chapter is not available yet';
}
