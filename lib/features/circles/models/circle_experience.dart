import '../../../shared/scene.dart';

typedef CircleReadingReference = ({String version, String bookId, int chapter});

class CircleReadingSelection {
  const CircleReadingSelection({
    required this.reference,
    required this.setterId,
    required this.setterName,
    required this.setAt,
    required this.readCount,
  });

  final CircleReadingReference reference;
  final String setterId;
  final String setterName;
  final DateTime setAt;
  final int readCount;

  factory CircleReadingSelection.fromApi(Map<String, dynamic> json) {
    if (json case {
      'version': final String version, 'bookId': final String book, 'chapter': final int chapter,
      'setBy': {'userId': final String id, 'displayName': final String name},
      'setAt': final String timestamp, 'readCount': final int count,
    }) {
      final at = DateTime.tryParse(timestamp);
      if (at != null && version.isNotEmpty && book.isNotEmpty && chapter > 0 && id.isNotEmpty && count >= 0) {
        return CircleReadingSelection(reference: (version: version, bookId: book, chapter: chapter),
            setterId: id, setterName: name, setAt: at, readCount: count);
      }
    }
    throw const FormatException('Invalid Circle reading selection.');
  }
}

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
/// from [BibleStore.recentReadings], filtered to this Circle's members).
///
/// These are the four `kind` values `GET /v1/circles/:id/updates` sends (see
/// bible-and-pray-api's `docs/CIRCLES_API.md`). Note that [prayerAnswered] and
/// [prayerRequestAnswered] are deliberately different events: the first is somebody *praying for*
/// a request, the second is the request's own author marking it answered.
enum CircleUpdateKind {
  /// Someone asked the Circle for prayer. `message` is the new request's title.
  prayerAsked,

  /// Someone prayed for one of the Circle's requests. `message` is `"<author>'s request"`; the actor
  /// is whoever prayed, not the author.
  prayerAnswered,

  /// A request's own author marked it answered. `message` is that request's title.
  prayerRequestAnswered,

  /// The Circle's shared reading selection changed. `message` is `"<book name> <chapter>"`, and
  /// [CircleUpdate.requestId] is always null.
  readingChanged;

  /// Maps one API `kind` string, or null when the backend sends a value this build does not know.
  ///
  /// Null rather than a throw on purpose: a newer API adding a fifth kind must not break the whole
  /// feed, so [CircleUpdate.fromApi]'s caller drops what it cannot render (see
  /// `ApiCircleRepository.fetchPrayerUpdates`).
  static CircleUpdateKind? tryParse(String? raw) => switch (raw) {
    'prayer_asked' => CircleUpdateKind.prayerAsked,
    'prayer_answered' => CircleUpdateKind.prayerAnswered,
    'prayer_request_answered' => CircleUpdateKind.prayerRequestAnswered,
    'reading_changed' => CircleUpdateKind.readingChanged,
    _ => null,
  };
}

class CircleUpdate {
  const CircleUpdate({
    this.id = '',
    this.circleId,
    required this.kind,
    this.actorId,
    required this.personName,
    this.requestId,
    required this.message,
    required this.occurredAt,
  });

  /// The activity row's own id. Empty for the prototype's example data, which has no ids.
  final String id;

  final String? circleId;
  final CircleUpdateKind kind;

  /// Who did it, when the API says. Null for the prototype's example data, which names people
  /// rather than identifying them.
  final String? actorId;

  final String personName;

  /// The prayer request this activity is about. Always null for [CircleUpdateKind.readingChanged],
  /// whose message is self-contained, and null for the prototype's example data.
  final String? requestId;

  /// The request's title (asked, author-answered), who it was for (prayed), or the new
  /// `"<book> <chapter>"` reference (reading changed).
  final String message;

  final DateTime occurredAt;

  /// Parses one Circle activity from `GET /v1/circles/:id/updates`. Returns null when its `kind`
  /// is one this build does not know (see [CircleUpdateKind.tryParse]).
  static CircleUpdate? tryFromApi(Map<String, dynamic> json) {
    final kind = CircleUpdateKind.tryParse(json['kind'] as String?);
    if (kind == null) return null;
    final id = json['id'];
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id is! String || id.isEmpty || createdAt == null) {
      throw const FormatException('Circle activity is missing its id or createdAt.');
    }
    return CircleUpdate(
      id: id,
      kind: kind,
      circleId: json['circleId'] as String?,
      actorId: json['actorId'] as String?,
      personName: (json['actorName'] as String?) ?? 'Member',
      requestId: json['requestId'] as String?,
      message: (json['message'] as String?) ?? '',
      occurredAt: createdAt,
    );
  }
}

/// One page of a Circle's activity feed, as `GET /v1/circles/:id/updates` returns it. Mirrors
/// [CirclePage]. Use the server's page boundaries even when a page includes unknown activity kinds.
class CircleUpdatePage {
  const CircleUpdatePage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  const CircleUpdatePage.empty() : items = const [], total = 0, page = 1, pageSize = 20;

  final List<CircleUpdate> items;
  final int total;
  final int page;
  final int pageSize;
}

/// Whether a Circle's own prayer request is still open or has been marked answered by its author.
enum CirclePrayerStatus { open, answered }

/// The longest title `POST /v1/circles/:id/prayers` accepts, matching bible-and-pray-api's own
/// `CIRCLE_PRAYER_TITLE_MAX`. Kept here so the composer can stop at the same point the API would,
/// rather than letting a request make a round trip only to come back a 400.
const circlePrayerTitleMax = 400;

/// A prayer request scoped to one Circle: its own wall, separate from the app's global Prayer Wall.
/// Deliberately a distinct, Circle-only type rather than a `circleId` added to [PrayerRequest]: the
/// two walls are not meant to merge, and a Circle's requests have no daily cap the way personal
/// ones do.
///
/// Four fields exist only for the prototype's example data and are null for a request loaded from
/// the API, because `GET /v1/circles/:id/prayers` has no equivalent to offer (see
/// bible-and-pray-api's `docs/CIRCLES_API.md` and its Mobile integration note): [place] (a Circle
/// request has no location), [day] and [hoursLeft] (a Circle request has no 24-hour round and no
/// expiry at all — it simply stays open until its author answers it), and voice ([hasVoice] stays
/// false, [voiceSeconds] zero, since Circle requests carry no recording). Anything rendering them
/// must check first rather than assume a value.
class CirclePrayerRequest {
  const CirclePrayerRequest({
    required this.id,
    required this.circleId,
    this.authorId,
    required this.authorName,
    this.place,
    required this.title,
    this.hasVoice = false,
    this.voiceSeconds = 0,
    required this.createdAt,
    this.day,
    this.hoursLeft,
    this.prayedCount = 0,
    this.prayedByMe = false,
    this.savedByMe = false,
    this.mine = false,
    this.answeredAt,
    this.status = CirclePrayerStatus.open,
  });

  final String id;
  final String circleId;

  /// Who asked, when the API says. Null for the prototype's example data, which names its people
  /// rather than identifying them; use [mine] to decide author-only actions.
  final String? authorId;

  final String authorName;

  /// Where the author is. Null for a request loaded from the API; see the class note.
  final String? place;

  final String title;
  final bool hasVoice;
  final int voiceSeconds;
  final DateTime createdAt;

  /// Which day of its round this request is on ("Day 1"). Null for a request loaded from the API,
  /// which has no rounds; see the class note.
  final int? day;

  /// Hours before this request's round ends. Null for a request loaded from the API, which never
  /// expires; see the class note.
  final int? hoursLeft;

  final int prayedCount;
  final bool prayedByMe;
  final bool savedByMe;

  /// Whether you are this request's author, as the API reports it. Only the author may mark a
  /// request answered, so this is what gates that action.
  final bool mine;

  /// When its author marked it answered, or null while it is still open.
  final DateTime? answeredAt;

  final CirclePrayerStatus status;

  /// Parses one Circle prayer request from `GET`/`POST /v1/circles/:id/prayers` (and from
  /// `POST .../answer`, which returns the same shape). The four prototype-only fields above are
  /// left null, so nothing invents a location, a round or a recording the API never sent.
  factory CirclePrayerRequest.fromApi(Map<String, dynamic> json) {
    final id = json['id'];
    final circleId = json['circleId'];
    final title = json['title'];
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id is! String || circleId is! String || title is! String || createdAt == null) {
      throw const FormatException(
        'Circle prayer request is missing its id, circleId, title or createdAt.',
      );
    }
    return CirclePrayerRequest(
      id: id,
      circleId: circleId,
      authorId: json['authorId'] as String?,
      authorName: (json['authorName'] as String?) ?? 'Member',
      title: title,
      createdAt: createdAt,
      prayedCount: json['prayedCount'] is num ? (json['prayedCount'] as num).toInt() : 0,
      prayedByMe: json['prayedByMe'] == true,
      savedByMe: json['savedByMe'] == true,
      mine: json['mine'] == true,
      answeredAt: DateTime.tryParse(json['answeredAt'] as String? ?? ''),
      status: json['status'] == 'answered'
          ? CirclePrayerStatus.answered
          : CirclePrayerStatus.open,
    );
  }

  CirclePrayerRequest copyWith({
    int? prayedCount,
    bool? prayedByMe,
    bool? savedByMe,
    bool? mine,
    DateTime? answeredAt,
    CirclePrayerStatus? status,
  }) => CirclePrayerRequest(
    id: id,
    circleId: circleId,
    authorId: authorId,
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
    mine: mine ?? this.mine,
    answeredAt: answeredAt ?? this.answeredAt,
    status: status ?? this.status,
  );
}

/// One page of a Circle's own prayer board, as `GET /v1/circles/:id/prayers` returns it. Mirrors
/// [CirclePage]; see [CircleUpdatePage].
class CirclePrayerPage {
  const CirclePrayerPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  const CirclePrayerPage.empty() : items = const [], total = 0, page = 1, pageSize = 20;

  final List<CirclePrayerRequest> items;
  final int total;
  final int page;
  final int pageSize;
}
