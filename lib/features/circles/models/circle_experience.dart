import '../../../shared/scene.dart';

/// One book's collective progress within a Circle's current round: how many of its verses the
/// circle has voiced, out of its total. Mock data only; a Circle loaded from the API tracks no
/// per-book progress at all (see [Circle.percent]).
class CircleBookProgress {
  const CircleBookProgress({
    required this.bookId,
    required this.name,
    required this.order,
    required this.chapters,
    required this.totalVerses,
    required this.versesRead,
  });

  final String bookId;
  final String name;

  /// 1 to 66, the same ordering `MockBibleData.canon` uses.
  final int order;
  final int chapters;
  final int totalVerses;
  final int versesRead;

  int get percent => totalVerses == 0 ? 0 : (versesRead / totalVerses * 100).round();

  /// Stand-in cover, the same deterministic choice [Book.artwork]/[Book.artworkSeed] make.
  Scene get scene => Scene.values[order % Scene.values.length];
  int get seed => order + 1;
}

/// What a Circle's Updates tab shows besides its members' own verse-readings (those come straight
/// from [BibleStore.recentReadings], filtered to this Circle's members): someone in the circle
/// asking for prayer, or someone praying for one of its requests. Mock data only; the live API has
/// no per-Circle activity feed yet.
enum CircleUpdateKind { prayerAsked, prayerAnswered }

class CircleUpdate {
  const CircleUpdate({
    required this.kind,
    required this.personName,
    required this.message,
    required this.occurredAt,
  });

  final CircleUpdateKind kind;
  final String personName;

  /// The request's title (asked) or who it was for (answered).
  final String message;
  final DateTime occurredAt;
}

/// Whether a Circle's own prayer request is still open or has run its course. Mock data only; see
/// the class note on [CirclePrayerRequest].
enum CirclePrayerStatus { open, answered }

/// A prayer request scoped to one Circle: its own wall, separate from the app's global Prayer Wall.
/// Deliberately a distinct, Circle-only type rather than a `circleId` added to [PrayerRequest]: the
/// two walls are not meant to merge, and a Circle's requests have no daily cap the way personal
/// ones do. Mock data only; the live API has no per-Circle prayer board yet.
class CirclePrayerRequest {
  const CirclePrayerRequest({
    required this.id,
    required this.circleId,
    required this.authorName,
    required this.place,
    required this.title,
    this.hasVoice = false,
    this.voiceSeconds = 0,
    required this.createdAt,
    required this.day,
    required this.hoursLeft,
    this.prayedCount = 0,
    this.prayedByMe = false,
    this.savedByMe = false,
    this.status = CirclePrayerStatus.open,
  });

  final String id;
  final String circleId;
  final String authorName;
  final String place;
  final String title;
  final bool hasVoice;
  final int voiceSeconds;
  final DateTime createdAt;

  /// Which day of its round this request is on ("Day 1"), the same idea as [PrayerRequest.round].
  final int day;
  final int hoursLeft;
  final int prayedCount;
  final bool prayedByMe;
  final bool savedByMe;
  final CirclePrayerStatus status;

  CirclePrayerRequest copyWith({
    int? prayedCount,
    bool? prayedByMe,
    bool? savedByMe,
    CirclePrayerStatus? status,
  }) => CirclePrayerRequest(
    id: id,
    circleId: circleId,
    authorName: authorName,
    place: place,
    title: title,
    hasVoice: hasVoice,
    voiceSeconds: voiceSeconds,
    createdAt: createdAt,
    day: day,
    hoursLeft: hoursLeft,
    prayedCount: prayedCount ?? this.prayedCount,
    prayedByMe: prayedByMe ?? this.prayedByMe,
    savedByMe: savedByMe ?? this.savedByMe,
    status: status ?? this.status,
  );
}
