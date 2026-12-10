import '../../../shared/scene.dart';

/// How a request was shared: in the asker's own voice, or written. Prayers back are always voice.
enum RequestKind { voice, text }

/// The fixed set of categories offered when asking for prayer, matching the artifact's `CATS`.
/// The wall's filter chips are a separate, data-derived list (only categories already in use),
/// but a new request always offers the full set, used or not.
const kPrayerCategories = ['Health', 'Family', 'Work', 'Exams', 'Faith', 'Other'];

/// A short voice prayer someone recorded.
class VoicePrayer {
  const VoicePrayer({
    required this.personId,
    required this.seconds,
    required this.transcript,
    this.name,
    this.city,
    this.audioUrl,
    this.audioAsset,
    this.localPath,
    this.createdAt,
    this.requiresAuthentication = true,
    this.audioExpiresAt,
    this.isExamplePerson = false,
  });

  final String personId;
  final int seconds;
  final String? name;
  final String? city;
  final String? audioUrl;
  final bool requiresAuthentication;
  final DateTime? audioExpiresAt;
  final DateTime? createdAt;

  /// A prayer recording kept on this device by the Prayer demo repository.
  final String? localPath;

  /// Whether [personId] intentionally refers to an entry in the bundled sample people list.
  final bool isExamplePerson;

  /// A clip bundled with the app, for example data that should actually be audible. Relative to the
  /// `assets/` folder. Only example prayers set it; prayers from the API carry an [audioUrl].
  final String? audioAsset;

  /// What the prayer says. With no audio source the simulated engine uses this for playback timing.
  final String transcript;

  /// The recorded profile name, trimmed; null when it was not provided.
  String? get displayName {
    final value = name?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}

/// A request on the prayer wall. It stays open for 24 hours and takes up to 100 voice prayers.
class PrayerRequest {
  const PrayerRequest({
    required this.id,
    required this.title,
    required this.author,
    required this.place,
    required this.hoursLeft,
    required this.prayedCount,
    required this.transcript,
    required this.voices,
    required this.requestSeconds,
    this.kind = RequestKind.voice,
    this.round = 1,
    this.category,
    this.day,
    this.createdAt,
    this.saved = false,
    this.prayedToday = false,
    this.requestAudioUrl,
    this.requestAudioRequiresAuthentication = false,
    this.requestAudioLocalPath,
    this.isMine = false,
    this.roundId,
    this.roundStartedAt,
    this.expiresAt,
    this.text,
  });

  static const openHours = 24;

  /// At this many prayers recording closes, to keep data costs down; listening stays open.
  static const maxPrayers = 100;

  final String id;
  final String title;

  /// "Anonymous" or the author's short name.
  final String author;
  final String place;
  final int hoursLeft;

  /// People who prayed before you opened the app.
  final int prayedCount;

  /// What the request says: the recording's words, or the written text. Never empty, falling
  /// back to the title: used for search and as the audio player's caption, not for display.
  final String transcript;

  /// The written request the author actually typed, independent of [kind]: null when they gave
  /// none. Unlike [transcript], this never falls back to the title, so it is safe to render as
  /// its own block only when present, alongside voice playback when [kind] is voice.
  final String? text;

  /// The response preview returned with Wall; More Prayers loads the complete round separately.
  final List<VoicePrayer> voices;

  /// Length of the request recording (voice requests).
  final int requestSeconds;
  final RequestKind kind;

  /// Reposted requests ("Pray again") count up from 1.
  final int round;
  final String? category;
  final DateTime? day;
  final DateTime? createdAt;
  final bool saved;
  final bool prayedToday;
  final String? requestAudioUrl;
  final bool requestAudioRequiresAuthentication;

  /// A recording kept locally by the Prayer demo repository.
  final String? requestAudioLocalPath;
  final bool isMine;
  final String? roundId;
  final DateTime? roundStartedAt;
  final DateTime? expiresAt;

  bool get isFull => prayedCount >= maxPrayers;
}

/// One of your own open requests, with the voices that prayed for it.
class MyRequest {
  const MyRequest({
    required this.id,
    required this.kind,
    required this.title,
    required this.anonymous,
    required this.prayedCount,
    required this.newCount,
    required this.hoursLeft,
    required this.voices,
    required this.artwork,
    this.originalRequest,
    this.text,
    this.category,
    this.createdAt,
    this.round = 1,
    this.roundId,
    this.roundStartedAt,
    this.expiresAt,
    this.answered = false,
    this.gifted = false,
  });

  final String id;
  final RequestKind kind;
  final String title;
  final bool anonymous;

  /// The written request, for text requests.
  final String? text;
  final PrayerRequest? originalRequest;
  final String? category;
  final DateTime? createdAt;
  final int round;
  final String? roundId;
  final DateTime? roundStartedAt;
  final DateTime? expiresAt;
  final int prayedCount;

  /// The number of loaded recordings still marked new during this app session.
  final int newCount;
  final int hoursLeft;

  /// The response preview returned with Mine; More Prayers loads the complete round separately.
  final List<VoicePrayer> voices;

  /// You marked it "God answered".
  final bool answered;

  /// You already sent a love gift to everyone who prayed.
  final bool gifted;
  final Scene artwork;

  bool get isFull => prayedCount >= PrayerRequest.maxPrayers;

  MyRequest copyWith({int? newCount, bool? answered, bool? gifted}) =>
      MyRequest(
        id: id,
        kind: kind,
        title: title,
        anonymous: anonymous,
        text: text,
        originalRequest: originalRequest,
        prayedCount: prayedCount,
        newCount: newCount ?? this.newCount,
        hoursLeft: hoursLeft,
        voices: voices,
        artwork: artwork,
        category: category,
        createdAt: createdAt,
        round: round,
        roundId: roundId,
        roundStartedAt: roundStartedAt,
        expiresAt: expiresAt,
        answered: answered ?? this.answered,
        gifted: gifted ?? this.gifted,
      );
}

/// A past request. Its voices were deleted after 24 hours; the text, its status and the names of
/// everyone who prayed, across every round, are kept.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.title,
    required this.answered,
    required this.round,
    required this.people,
    required this.since,
    required this.lastPosted,
    required this.prayerIds,
    this.gifted = false,
    this.postedToday = false,
    this.rounds = const [],
    this.hasActiveRound = false,
    this.category,
    this.kind = RequestKind.voice,
    this.text,
    this.anonymous = false,
    this.isExample = false,
  });

  final String id;
  final String title;
  final bool answered;

  /// How many times it has been posted.
  final int round;

  /// Everyone who prayed, in every round.
  final int people;

  /// "Mar 2".
  final String since;
  final String lastPosted;

  /// A few of the people who prayed, for the faces row.
  final List<String> prayerIds;
  final bool gifted;

  /// "Pray again" works once a day.
  final bool postedToday;
  final List<HistoryRound> rounds;
  final bool hasActiveRound;
  final String? category;
  final RequestKind kind;
  final String? text;
  final bool anonymous;

  /// Marks bundled history fixtures whose IDs intentionally refer to sample people.
  final bool isExample;

  HistoryRound? get latestRound => rounds.isEmpty
      ? null
      : rounds.reduce((a, b) => a.roundNumber >= b.roundNumber ? a : b);

  // A cancelled round is withdrawn by its owner's own choice, so (mirroring the server's own
  // reopen guard) it must stay excluded here too, never just falling out of "not active".
  bool get canPrayAgain =>
      !postedToday &&
      !hasActiveRound &&
      latestRound?.status != PrayerRoundStatus.active &&
      latestRound?.status != PrayerRoundStatus.cancelled;

  HistoryEntry copyWith({
    String? title,
    bool? answered,
    int? round,
    String? lastPosted,
    bool? gifted,
    bool? postedToday,
    List<HistoryRound>? rounds,
    bool? hasActiveRound,
    int? people,
    List<String>? prayerIds,
    bool? isExample,
  }) => HistoryEntry(
    id: id,
    title: title ?? this.title,
    answered: answered ?? this.answered,
    round: round ?? this.round,
    people: people ?? this.people,
    since: since,
    lastPosted: lastPosted ?? this.lastPosted,
    prayerIds: prayerIds ?? this.prayerIds,
    gifted: gifted ?? this.gifted,
    postedToday: postedToday ?? this.postedToday,
    rounds: rounds ?? this.rounds,
    hasActiveRound: hasActiveRound ?? this.hasActiveRound,
    category: category,
    kind: kind,
    text: text,
    anonymous: anonymous,
    isExample: isExample ?? this.isExample,
  );
}

/// `cancelled` is permanent: unlike `expired`, a cancelled round can never be reopened, even once
/// its own expiry time has passed.
enum PrayerRoundStatus { active, answered, expired, cancelled }

/// One historical round. Names remain after expired response audio is removed.
class HistoryRound {
  const HistoryRound({
    required this.id,
    required this.roundNumber,
    required this.startedAt,
    required this.expiresAt,
    required this.prayerCount,
    required this.answeredAt,
    required this.status,
    required this.prayers,
  });

  final String id;
  final int roundNumber;
  final DateTime startedAt;
  final DateTime expiresAt;
  final int prayerCount;
  final DateTime? answeredAt;
  final PrayerRoundStatus status;
  final List<VoicePrayer> prayers;

  bool get canPlayAudio =>
      status != PrayerRoundStatus.expired && expiresAt.isAfter(DateTime.now());

  HistoryRound copyWith({
    DateTime? answeredAt,
    PrayerRoundStatus? status,
    int? prayerCount,
  }) => HistoryRound(
    id: id,
    roundNumber: roundNumber,
    startedAt: startedAt,
    expiresAt: expiresAt,
    prayerCount: prayerCount ?? this.prayerCount,
    answeredAt: answeredAt ?? this.answeredAt,
    status: status ?? this.status,
    prayers: prayers,
  );
}

/// Who a love gift thanks: everyone who prayed for one request, in all its rounds.
class GiftTarget {
  const GiftTarget({
    required this.id,
    required this.title,
    required this.people,
    required this.rounds,
  });

  final String id;
  final String title;
  final int people;
  final int rounds;
}
