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

/// Your standing in a circle.
enum CircleRole { member, admin }

/// A church, a fellowship or a group of friends, reading the Bible and praying together.
///
/// Mirrors the V3 prototype's circle. Note what is *not* here on purpose: a circle is never
/// described by how many people are in it. The prototype is explicit that member counts are never
/// shown, so that a large church and three friends stand as equals, and circles are compared only
/// by how many times they have finished the Bible. [memberIds] exists because the prototype carries
/// it for the per-circle member list, which is not part of this screen.
class Circle {
  const Circle({
    required this.id,
    required this.name,
    required this.visibility,
    required this.language,
    required this.country,
    required this.scene,
    required this.versesVoiced,
    required this.timesFinished,
    this.place,
    this.role = CircleRole.member,
    this.memberIds = const [],
    this.newCount = 0,
  });

  final String id;
  final String name;
  final CircleVisibility visibility;
  final String language;
  final String country;

  /// Where the circle meets. Shown on the circle's own page, not in the list.
  final String? place;
  final CircleRole role;

  /// The artwork behind the circle's thumbnail.
  final Scene scene;

  /// Verses this circle has voiced in the round it is on.
  final int versesVoiced;

  /// How many times the circle has finished the whole Bible. This is the only ranking.
  final int timesFinished;

  /// Ids into `mockPeople`. Deliberately never counted on screen; see the class note.
  final List<String> memberIds;

  /// Unread prayer activity, shown as a warm badge.
  final int newCount;

  /// How far through the current round, as a percentage. At least 1, as in the prototype, so a
  /// circle that has barely started still shows a sliver rather than nothing.
  int get percent {
    final value = (versesVoiced / versesInTheBible * 100).round();
    return value < 1 ? 1 : value;
  }

  /// Which round the circle is reading now: finishing the Bible once starts the next.
  int get round => timesFinished + 1;

  /// "English · Philippines", with "· admin" when you run the circle.
  String get kind {
    final suffix = role == CircleRole.admin ? ' · admin' : '';
    return '$language · $country$suffix';
  }

  /// "Bible finished 3× · round 4 at 36%".
  String get progressLabel => 'Bible finished $timesFinished× · round $round at $percent%';
}
