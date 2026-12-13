import '../../../shared/scene.dart';

/// Verses in the whole Bible, the denominator the prototype uses for a circle's progress.
const versesInTheBible = 31102;

/// Who can find a circle. Public ones are listed; private ones are joined with an invite code.
enum CircleVisibility {
  public('Public'),
  private('Private');

  const CircleVisibility(this.label);

  final String label;
}

/// A Circle's lifecycle, as the backend persists it. Phase 1 only ever hands back `active`; the
/// other two are read here so a member who already belongs to an archived Circle does not see a
/// broken screen, even though nothing in this phase can create one.
enum CircleStatus { active, archived, suspended }

/// Your standing in a circle. Null on [Circle.role] means you are not (or no longer) a member, as
/// on a Discover result you have not joined.
enum CircleRole { member, admin, owner }

/// Marks an argument as "leave this field as it is" in [Circle.copyWith], distinct from an
/// explicit null.
const _unset = Object();

/// A church, a fellowship or a group of friends, reading the Bible and praying together.
///
/// Mirrors the V3 prototype's circle, extended to carry what the live Circles API actually
/// returns (see bible-and-pray-api's `docs/CIRCLES_API.md`). Note what is *not* here on purpose: a
/// circle is never described by how many people are in it. The prototype is explicit that member
/// counts are never shown, so that a large church and three friends stand as equals, and circles
/// are compared only by how many times they have finished the Bible. [memberIds] exists for the
/// prototype's example data; the live API never reports a member list this way, so it is empty for
/// a Circle loaded from the API. [versesVoiced] and [timesFinished] are null for a Circle loaded
/// from the API: Phase 1 does not track Circle Bible progress at all.
class Circle {
  const Circle({
    required this.id,
    required this.name,
    required this.visibility,
    required this.language,
    required this.country,
    required this.scene,
    this.description,
    this.status = CircleStatus.active,
    this.versesVoiced,
    this.timesFinished,
    this.place,
    this.role = CircleRole.member,
    this.joined = true,
    this.memberIds = const [],
    this.newCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String? description;
  final CircleVisibility visibility;
  final CircleStatus status;
  final String language;
  final String country;

  /// Where the circle meets. Shown on the circle's own page, not in the list. Carried from the
  /// prototype's example data; the live API has no equivalent field, so it is always null there.
  final String? place;

  /// Your role, or null when you are not a member (a Discover result you have not joined).
  final CircleRole? role;

  /// Whether you currently belong to this Circle. Always true for the prototype's example data.
  final bool joined;

  /// The artwork behind the circle's thumbnail. Picked deterministically from [sceneForId] for a
  /// Circle loaded from the API, since the API supplies no artwork.
  final Scene scene;

  /// Verses this circle has voiced in the round it is on, or null when progress is not tracked
  /// (always null for a Circle loaded from the API; see the class note).
  final int? versesVoiced;

  /// How many times the circle has finished the whole Bible, or null; see [versesVoiced].
  final int? timesFinished;

  /// Ids into `mockPeople`. Deliberately never counted on screen; see the class note. Empty for a
  /// Circle loaded from the API.
  final List<String> memberIds;

  /// Unread prayer activity, shown as a warm badge. Not part of the live API; always 0 there.
  final int newCount;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// How far through the current round, as a percentage. At least 1, as in the prototype, so a
  /// circle that has barely started still shows a sliver rather than nothing. Null when progress
  /// is not tracked.
  int? get percent {
    final voiced = versesVoiced;
    if (voiced == null) return null;
    final value = (voiced / versesInTheBible * 100).round();
    return value < 1 ? 1 : value;
  }

  /// Which round the circle is reading now: finishing the Bible once starts the next. Null when
  /// progress is not tracked.
  int? get round {
    final finished = timesFinished;
    return finished == null ? null : finished + 1;
  }

  /// "English · Philippines", with "· owner" or "· admin" when you run the circle.
  String get kind {
    final suffix = switch (role) {
      CircleRole.owner => ' · owner',
      CircleRole.admin => ' · admin',
      CircleRole.member || null => '',
    };
    return '$language · $country$suffix';
  }

  /// "Bible finished 3× · round 4 at 36%", or null when progress is not tracked.
  String? get progressLabel {
    final finished = timesFinished;
    final pct = percent;
    if (finished == null || pct == null) return null;
    return 'Bible finished $finished× · round $round at $pct%';
  }

  /// Parses one `CircleSummary` from bible-and-pray-api (see `docs/CIRCLES_API.md`): id, name,
  /// description, visibility, status, language, country, role, joined, createdAt and updatedAt.
  /// Progress, place and member ids are not part of that contract, so they are left at their
  /// defaults (null, null, empty).
  factory Circle.fromApi(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final visibility = json['visibility'];
    if (id is! String || name is! String || visibility is! String) {
      throw const FormatException('Circle is missing its id, name or visibility.');
    }
    return Circle(
      id: id,
      name: name,
      description: json['description'] as String?,
      visibility: visibility == 'private' ? CircleVisibility.private : CircleVisibility.public,
      status: switch (json['status']) {
        'archived' => CircleStatus.archived,
        'suspended' => CircleStatus.suspended,
        _ => CircleStatus.active,
      },
      language: (json['language'] as String?) ?? '',
      country: (json['country'] as String?) ?? '',
      scene: sceneForId(id),
      role: switch (json['role']) {
        'owner' => CircleRole.owner,
        'admin' => CircleRole.admin,
        'member' => CircleRole.member,
        _ => null,
      },
      joined: json['joined'] == true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  Circle copyWith({
    String? name,
    Object? description = _unset,
    CircleVisibility? visibility,
    CircleStatus? status,
    String? language,
    String? country,
    Object? role = _unset,
    bool? joined,
    List<String>? memberIds,
  }) {
    return Circle(
      id: id,
      name: name ?? this.name,
      description: identical(description, _unset) ? this.description : description as String?,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      language: language ?? this.language,
      country: country ?? this.country,
      place: place,
      scene: scene,
      role: identical(role, _unset) ? this.role : role as CircleRole?,
      joined: joined ?? this.joined,
      versesVoiced: versesVoiced,
      timesFinished: timesFinished,
      memberIds: memberIds ?? this.memberIds,
      newCount: newCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// Picks one of [Scene.values] deterministically from [id], so a Circle the API returns (which
/// carries no artwork of its own) still gets a stable thumbnail instead of a random one that
/// changes on every reload.
Scene sceneForId(String id) {
  final hash = id.codeUnits.fold<int>(0, (acc, unit) => (acc * 31 + unit) & 0x7fffffff);
  return Scene.values[hash % Scene.values.length];
}
