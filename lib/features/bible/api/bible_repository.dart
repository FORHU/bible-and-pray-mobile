import '../../../shared/audio/recorder.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/recent_reading.dart';
import '../models/recording_agreement.dart';
import '../models/report.dart';
import '../models/verse.dart';

/// Everything the Bible screens need from the backend. `ApiBibleRepository` talks to
/// bible-and-pray-api; `MockBibleRepository` serves example data with the same rules.
///
/// Versions are the API's ids (`en-asv`), books are canonical ids (`genesis`). Methods throw an
/// `ApiException` when the server says no; its `message` is written for the user.
abstract interface class BibleRepository {
  /// Every translation, with its voiced-verse count.
  Future<List<Edition>> fetchEditions();

  /// The 66 books of [version], with their voiced counts.
  Future<List<Book>> fetchBooks(String version);

  Future<Chapter> fetchChapter(String version, String bookId, int chapter);

  /// The one voice-over of each voiced verse, by verse number. Open verses are missing.
  Future<Map<int, Reading>> fetchReadings(
    String version,
    String bookId,
    int chapter,
  );

  /// The signed-in reader's voice-overs, removed ones included.
  Future<List<MyVoiceOver>> fetchMyVoiceOvers();

  /// Uploads your reading of an open verse and returns it as stored. Throws `Conflict` when the
  /// verse was taken first (`verse_taken`) or you already voiced this book (`book_limit`).
  Future<Reading> uploadReading({
    required String version,
    required Verse verse,
    required RecordedClip clip,
  });

  /// The agreement a reader accepts before recording, and whether the signed-in reader has.
  Future<RecordingAgreement> fetchRecordingAgreement();

  /// Accepts [version] of the recording agreement and returns it, now accepted. Throws `Conflict`
  /// (`agreement_outdated`) when the wording changed since the reader was shown it.
  Future<RecordingAgreement> acceptRecordingAgreement(String version);

  /// Reports a voice-over once. Throws `Conflict` (`already_reported`) the second time.
  Future<ReportOutcome> reportRecording(
    Reading reading,
    ReportReason reason, {
    String? description,
  });

  Future<VerseOfTheDay> fetchVerseOfTheDay(String version);

  // Reading (your own progress, separate from voice-overs)

  /// The chapters the signed-in reader marked as read in [version], by book.
  Future<Map<String, Set<int>>> fetchReadChapters(String version);

  /// Marks [chapter] as read (or not) and returns the book's read chapters. Marking twice changes
  /// nothing. Throws `NotFound` for a chapter the translation does not have.
  Future<Set<int>> setChapterRead(
    String version,
    String bookId,
    int chapter, {
    required bool read,
  });

  Future<List<ChurchStanding>> fetchChurchRace();

  /// Recent community voice-overs across the Bible, newest first, for the Home feed's Voices tab.
  /// Mock data only for now: the live API has no such endpoint yet, so `ApiBibleRepository`
  /// returns none rather than guessing at one.
  Future<List<RecentReading>> fetchRecentReadings();

  // Moderators

  Future<ReportQueue> fetchReportQueue();

  Future<VoiceOverStatus> moderate(String voiceOverId, ModerationAction action);
}
