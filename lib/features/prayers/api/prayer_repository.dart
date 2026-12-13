import '../../../shared/audio/recorder.dart';
import '../models/prayer_request.dart';

enum PrayerWallSort { newest, endingSoon }

/// A thank-you message and love gift received for a request you prayed for, from its responder's
/// side — distinct from [MyRequest.gifted], which tracks the *requester* sending a gift out. For
/// the Home feed; mock data only for now (see [PrayerRepository.fetchRecentThankYous]).
class ThankYouNotice {
  const ThankYouNotice({
    required this.id,
    required this.requestTitle,
    required this.message,
    required this.points,
    required this.occurredAt,
  });

  final String id;
  final String requestTitle;
  final String message;
  final int points;
  final DateTime occurredAt;
}

class PrayerWallFilters {
  const PrayerWallFilters({
    this.search = '',
    this.sort = PrayerWallSort.newest,
    this.savedOnly = false,
    this.notPrayedToday = false,
    this.category,
    this.minimumPrayerCount,
    this.maximumPrayerCount,
    this.page = 1,
  });

  final String search;
  final PrayerWallSort sort;
  final bool savedOnly;
  final bool notPrayedToday;
  final String? category;
  final int? minimumPrayerCount;
  final int? maximumPrayerCount;
  final int page;

  PrayerWallFilters copyWith({
    String? search,
    PrayerWallSort? sort,
    bool? savedOnly,
    bool? notPrayedToday,
    String? category,
    bool clearCategory = false,
    int? minimumPrayerCount,
    int? maximumPrayerCount,
    bool clearPrayerCount = false,
    int? page,
  }) => PrayerWallFilters(
    search: search ?? this.search,
    sort: sort ?? this.sort,
    savedOnly: savedOnly ?? this.savedOnly,
    notPrayedToday: notPrayedToday ?? this.notPrayedToday,
    category: clearCategory ? null : category ?? this.category,
    minimumPrayerCount: clearPrayerCount
        ? null
        : minimumPrayerCount ?? this.minimumPrayerCount,
    maximumPrayerCount: clearPrayerCount
        ? null
        : maximumPrayerCount ?? this.maximumPrayerCount,
    page: page ?? this.page,
  );
}

class PrayerWallPage {
  const PrayerWallPage({
    required this.items,
    required this.categories,
    required this.total,
    this.page = 1,
    this.pageSize = 50,
  });

  final List<PrayerRequest> items;
  final List<String> categories;
  final int total;
  final int page;
  final int pageSize;
}

class PrayerHistoryPage {
  const PrayerHistoryPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<HistoryEntry> items;
  final int total;
  final int page;
  final int pageSize;
}

class PrayerVoicePage {
  const PrayerVoicePage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<VoicePrayer> items;
  final int total;
  final int page;
  final int pageSize;
}

/// Everything the prayer screens need from the Prayer API. Example mode uses
/// [MockPrayerRepository]; live mode uses [ApiPrayerRepository].
abstract interface class PrayerRepository {
  bool get supportsHistory;
  bool get supportsHistoryActions;

  /// Whether example mode should simulate playback when a voice request has no audio URL.
  bool get simulatesMissingRequestAudio;

  Future<List<PrayerRequest>> fetchOpenRequests();
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters);
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  });

  /// Your open requests (at most three).
  Future<List<MyRequest>> fetchMyRequests();
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  });

  /// Sends your recorded prayer to the person who asked.
  Future<void> sendPrayer(
    String requestId,
    Duration length, {
    String? roundId,
    RecordedClip? clip,
    String? responderId,
    String? responderName,
  });

  Future<bool> setSaved(String requestId, bool saved);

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
    RecordedClip? clip,
    String? category,
  });

  /// Marks one of your requests (open or in history) "God answered".
  Future<void> markAnswered(String requestId);

  /// Cancels one of your own active requests. Permanent: a cancelled request cannot be reopened,
  /// even once its original expiry time has passed; post a new request to ask again.
  Future<void> cancelRequest(String requestId);

  /// Reposts the original request for another 24 hours as its next round.
  Future<PrayerRequest> prayAgain(
    String historyId, {
    required int round,
    required String authorName,
    required String place,
  });

  /// Recent thank-you messages and love gifts received for requests you prayed for, newest first,
  /// for the Home feed. Mock data only for now; the live API returns none (see [ThankYouNotice]).
  Future<List<ThankYouNotice>> fetchRecentThankYous();
}
