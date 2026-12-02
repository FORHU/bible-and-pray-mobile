import '../../../shared/scene.dart';

/// How a request was shared: in the asker's own voice, or written. Prayers back are always voice.
enum RequestKind { voice, text }

/// A short voice prayer someone recorded.
class VoicePrayer {
  const VoicePrayer({required this.personId, required this.seconds, required this.transcript});

  final String personId;
  final int seconds;

  /// What the prayer says (the simulated audio reads this).
  final String transcript;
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

  /// What the request says: the recording's words, or the written text.
  final String transcript;

  /// The prayers loaded so far, newest first; [prayedCount] can be larger.
  final List<VoicePrayer> voices;

  /// Length of the request recording (voice requests).
  final int requestSeconds;
  final RequestKind kind;

  /// Reposted requests ("Pray again") count up from 1.
  final int round;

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
    this.text,
    this.answered = false,
    this.gifted = false,
  });

  final String id;
  final RequestKind kind;
  final String title;
  final bool anonymous;

  /// The written request, for text requests.
  final String? text;
  final int prayedCount;

  /// The first [newCount] of [voices] are new to you.
  final int newCount;
  final int hoursLeft;

  /// The voices loaded so far (up to 8, newest first); [prayedCount] can be larger.
  final List<VoicePrayer> voices;

  /// You marked it "God answered".
  final bool answered;

  /// You already sent a love gift to everyone who prayed.
  final bool gifted;
  final Scene artwork;

  bool get isFull => prayedCount >= PrayerRequest.maxPrayers;
  bool isNew(int voiceIndex) => voiceIndex < newCount;

  MyRequest copyWith({int? newCount, bool? answered, bool? gifted}) => MyRequest(
    id: id,
    kind: kind,
    title: title,
    anonymous: anonymous,
    text: text,
    prayedCount: prayedCount,
    newCount: newCount ?? this.newCount,
    hoursLeft: hoursLeft,
    voices: voices,
    artwork: artwork,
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

  HistoryEntry copyWith({
    String? title,
    bool? answered,
    int? round,
    String? lastPosted,
    bool? gifted,
    bool? postedToday,
  }) => HistoryEntry(
    id: id,
    title: title ?? this.title,
    answered: answered ?? this.answered,
    round: round ?? this.round,
    people: people,
    since: since,
    lastPosted: lastPosted ?? this.lastPosted,
    prayerIds: prayerIds,
    gifted: gifted ?? this.gifted,
    postedToday: postedToday ?? this.postedToday,
  );
}

/// Who a love gift thanks: everyone who prayed for one request, in all its rounds.
class GiftTarget {
  const GiftTarget({required this.id, required this.title, required this.people, required this.rounds});

  final String id;
  final String title;
  final int people;
  final int rounds;
}
