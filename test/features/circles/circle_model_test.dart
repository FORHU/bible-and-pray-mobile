import 'package:biblenprayer/features/circles/models/circle.dart';
import 'package:biblenprayer/shared/scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Circle.fromApi', () {
    test('parses a full CircleSummary, deriving artwork from the id', () {
      final circle = Circle.fromApi({
        'id': 'abc-123',
        'name': 'Tuesday Bible Study',
        'description': 'Weekly reading',
        'visibility': 'private',
        'status': 'active',
        'language': 'English',
        'country': 'Philippines',
        'role': 'admin',
        'joined': true,
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-02T00:00:00.000Z',
      });

      expect(circle.id, 'abc-123');
      expect(circle.name, 'Tuesday Bible Study');
      expect(circle.description, 'Weekly reading');
      expect(circle.visibility, CircleVisibility.private);
      expect(circle.language, 'English');
      expect(circle.country, 'Philippines');
      expect(circle.role, CircleRole.admin);
      expect(circle.joined, isTrue);
      expect(circle.createdAt, DateTime.parse('2026-01-01T00:00:00.000Z'));
      expect(circle.scene, sceneForId('abc-123'));
      // The live API tracks no Circle Bible progress.
      expect(circle.versesVoiced, isNull);
      expect(circle.timesFinished, isNull);
      expect(circle.percent, isNull);
      expect(circle.progressLabel, isNull);
      // The live API has no member-count or member-id field.
      expect(circle.memberIds, isEmpty);
      expect(circle.newCount, 0);
    });

    test('a null role and false joined mean "not a member", as Discover returns', () {
      final circle = Circle.fromApi({
        'id': 'c1',
        'name': 'Davao Victory Church',
        'visibility': 'public',
        'role': null,
        'joined': false,
      });

      expect(circle.role, isNull);
      expect(circle.joined, isFalse);
    });

    test('missing language, country and description default to blank, not null crashes', () {
      final circle = Circle.fromApi({'id': 'c1', 'name': 'A circle', 'visibility': 'public'});

      expect(circle.language, '');
      expect(circle.country, '');
      expect(circle.description, isNull);
      expect(circle.kind, ' · ');
    });

    test('an unknown status falls back to active', () {
      final circle = Circle.fromApi({
        'id': 'c1',
        'name': 'A circle',
        'visibility': 'public',
        'status': 'archived',
      });
      expect(circle.status, CircleStatus.archived);

      final fallback = Circle.fromApi({'id': 'c2', 'name': 'B circle', 'visibility': 'public'});
      expect(fallback.status, CircleStatus.active);
    });

    test('throws FormatException when id, name or visibility is missing', () {
      expect(() => Circle.fromApi({'name': 'x', 'visibility': 'public'}), throwsFormatException);
      expect(() => Circle.fromApi({'id': 'x', 'visibility': 'public'}), throwsFormatException);
      expect(() => Circle.fromApi({'id': 'x', 'name': 'y'}), throwsFormatException);
    });
  });

  group('progress', () {
    test('percent is at least 1 once anything has been voiced, and tracks round correctly', () {
      const barelyStarted = Circle(
        id: 'c1',
        name: 'A',
        visibility: CircleVisibility.public,
        language: 'English',
        country: 'US',
        scene: Scene.lake,
        versesVoiced: 1,
        timesFinished: 0,
      );
      expect(barelyStarted.percent, 1);
      expect(barelyStarted.round, 1);
      expect(barelyStarted.progressLabel, 'Bible finished 0× · round 1 at 1%');

      const midway = Circle(
        id: 'c2',
        name: 'B',
        visibility: CircleVisibility.public,
        language: 'English',
        country: 'US',
        scene: Scene.lake,
        versesVoiced: 15551,
        timesFinished: 2,
      );
      expect(midway.percent, 50);
      expect(midway.round, 3);
    });

    test('percent, round and progressLabel are null when progress is not tracked', () {
      const circle = Circle(
        id: 'c1',
        name: 'A',
        visibility: CircleVisibility.public,
        language: 'English',
        country: 'US',
        scene: Scene.lake,
      );
      expect(circle.percent, isNull);
      expect(circle.round, isNull);
      expect(circle.progressLabel, isNull);
    });
  });

  group('kind', () {
    test('adds "· owner" or "· admin" only for those roles', () {
      Circle withRole(CircleRole? role) => Circle(
        id: 'c1',
        name: 'A',
        visibility: CircleVisibility.public,
        language: 'English',
        country: 'US',
        scene: Scene.lake,
        role: role,
      );

      expect(withRole(CircleRole.owner).kind, 'English · US · owner');
      expect(withRole(CircleRole.admin).kind, 'English · US · admin');
      expect(withRole(CircleRole.member).kind, 'English · US');
      expect(withRole(null).kind, 'English · US');
    });
  });

  group('Circle.copyWith', () {
    const base = Circle(
      id: 'c1',
      name: 'A',
      description: 'Original',
      visibility: CircleVisibility.private,
      language: 'English',
      country: 'US',
      scene: Scene.lake,
      role: CircleRole.owner,
      joined: true,
    );

    test('omitted fields keep their value', () {
      final copy = base.copyWith(name: 'B');
      expect(copy.name, 'B');
      expect(copy.description, 'Original');
      expect(copy.role, CircleRole.owner);
      expect(copy.joined, isTrue);
    });

    test('role can be explicitly cleared to null, as leaving a Circle does', () {
      final left = base.copyWith(joined: false, role: null);
      expect(left.role, isNull);
      expect(left.joined, isFalse);
    });

    test('description can be explicitly cleared to null', () {
      final cleared = base.copyWith(description: null);
      expect(cleared.description, isNull);
    });
  });

  test('sceneForId is stable for the same id', () {
    expect(sceneForId('same-id'), sceneForId('same-id'));
  });
}
