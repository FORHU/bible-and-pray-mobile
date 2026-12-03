import '../models/prayer_request.dart';

/// Everything the prayer screens need from the backend. `MockPrayerRepository` stands in until
/// the API exists.
abstract interface class PrayerRepository {
  Future<List<PrayerRequest>> fetchOpenRequests();

  /// Your open requests (at most three).
  Future<List<MyRequest>> fetchMyRequests();
  Future<List<HistoryEntry>> fetchHistory();

  /// Sends your recorded prayer to the person who asked.
  Future<void> sendPrayer(String requestId, Duration length);

  /// Posts a request: a voice recording of [length], or written [text]. Returns it as it shows on
  /// the wall; your own list uses the same id.
  Future<PrayerRequest> postRequest({
    required String title,
    required RequestKind kind,
    required bool anonymous,
    required String authorName,
    required String place,
    String? text,
    Duration? length,
  });

  /// Marks one of your requests (open or in history) "God answered".
  Future<void> markAnswered(String requestId);

  /// Reposts a past request for another 24 hours, with an optional voice update.
  Future<PrayerRequest> prayAgain(
    String historyId, {
    required String title,
    required int round,
    required String authorName,
    required String place,
    Duration? update,
  });
}
