import 'package:biblenprayer/features/circles/models/circle.dart';
import 'package:biblenprayer/features/circles/models/circle_experience.dart';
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

  group('CirclePrayerRequest.fromApi', () {
    Map<String, dynamic> prayerJson({Object? status = 'open', Object? answeredAt}) => {
      'id': 'p1',
      'circleId': 'c1',
      'authorId': 'u7',
      'authorName': 'Maria Santos',
      'title': 'A safe trip home',
      'status': status,
      'createdAt': '2026-01-01T00:00:00.000Z',
      'answeredAt': answeredAt,
      'prayedCount': 4,
      'prayedByMe': true,
      'savedByMe': false,
      'mine': true,
    };

    test('parses every field the endpoint actually sends', () {
      final request = CirclePrayerRequest.fromApi(prayerJson());

      expect(request.id, 'p1');
      expect(request.circleId, 'c1');
      expect(request.authorId, 'u7');
      expect(request.authorName, 'Maria Santos');
      expect(request.title, 'A safe trip home');
      expect(request.status, CirclePrayerStatus.open);
      expect(request.createdAt, DateTime.parse('2026-01-01T00:00:00.000Z'));
      expect(request.prayedCount, 4);
      expect(request.prayedByMe, isTrue);
      expect(request.savedByMe, isFalse);
      expect(request.mine, isTrue);
    });

    test('leaves the four prototype-only fields null rather than inventing them', () {
      final request = CirclePrayerRequest.fromApi(prayerJson());

      expect(request.place, isNull, reason: 'a Circle request has no location');
      expect(request.day, isNull, reason: 'a Circle request has no 24-hour round');
      expect(request.hoursLeft, isNull, reason: 'a Circle request never expires');
      expect(request.hasVoice, isFalse);
      expect(request.voiceSeconds, 0);
    });

    test('an answered request carries its status and answeredAt', () {
      final request = CirclePrayerRequest.fromApi(
        prayerJson(status: 'answered', answeredAt: '2026-01-03T05:00:00.000Z'),
      );

      expect(request.status, CirclePrayerStatus.answered);
      expect(request.answeredAt, DateTime.parse('2026-01-03T05:00:00.000Z'));
    });

    test('an open request has no answeredAt', () {
      expect(CirclePrayerRequest.fromApi(prayerJson()).answeredAt, isNull);
    });

    test('absent counters and flags read as zero and false, not as a crash', () {
      final request = CirclePrayerRequest.fromApi({
        'id': 'p2',
        'circleId': 'c1',
        'title': 'Only the required fields',
        'createdAt': '2026-01-01T00:00:00.000Z',
      });

      expect(request.authorName, 'Member', reason: 'a placeholder, never an empty byline');
      expect(request.authorId, isNull);
      expect(request.prayedCount, 0);
      expect(request.prayedByMe, isFalse);
      expect(request.savedByMe, isFalse);
      expect(request.mine, isFalse);
      expect(request.status, CirclePrayerStatus.open);
    });

    test('a missing id, title or createdAt throws FormatException', () {
      for (final missing in ['id', 'circleId', 'title', 'createdAt']) {
        final json = prayerJson()..remove(missing);
        expect(
          () => CirclePrayerRequest.fromApi(json),
          throwsFormatException,
          reason: 'without $missing there is no request to show',
        );
      }
    });
  });

  group('CircleUpdate.tryFromApi', () {
    Map<String, dynamic> activityJson({String kind = 'prayer_asked', Object? requestId = 'p1'}) => {
      'id': 'a1',
      'circleId': 'c1',
      'kind': kind,
      'actorId': 'u7',
      'actorName': 'Maria Santos',
      'requestId': requestId,
      'message': 'A safe trip home',
      'createdAt': '2026-01-01T00:00:00.000Z',
    };

    test('parses an activity row in full', () {
      final update = CircleUpdate.tryFromApi(activityJson())!;

      expect(update.id, 'a1');
      expect(update.kind, CircleUpdateKind.prayerAsked);
      expect(update.actorId, 'u7');
      expect(update.personName, 'Maria Santos');
      expect(update.requestId, 'p1');
      expect(update.message, 'A safe trip home');
      expect(update.occurredAt, DateTime.parse('2026-01-01T00:00:00.000Z'));
    });

    test('maps all four kinds the API sends', () {
      expect(CircleUpdateKind.tryParse('prayer_asked'), CircleUpdateKind.prayerAsked);
      expect(CircleUpdateKind.tryParse('prayer_answered'), CircleUpdateKind.prayerAnswered);
      expect(
        CircleUpdateKind.tryParse('prayer_request_answered'),
        CircleUpdateKind.prayerRequestAnswered,
        reason: 'the author marking it answered, not somebody praying for it',
      );
      expect(CircleUpdateKind.tryParse('reading_changed'), CircleUpdateKind.readingChanged);
    });

    test('a reading_changed row has no request id', () {
      final update = CircleUpdate.tryFromApi(
        activityJson(kind: 'reading_changed', requestId: null),
      )!;

      expect(update.kind, CircleUpdateKind.readingChanged);
      expect(update.requestId, isNull);
    });

    test('an unknown kind is dropped, not thrown, so a newer API cannot break the feed', () {
      expect(CircleUpdateKind.tryParse('prayer_shouted'), isNull);
      expect(CircleUpdateKind.tryParse(null), isNull);
      expect(CircleUpdate.tryFromApi(activityJson(kind: 'prayer_shouted')), isNull);
    });

    test('a known kind missing its id or createdAt throws FormatException', () {
      for (final missing in ['id', 'createdAt']) {
        final json = activityJson()..remove(missing);
        expect(() => CircleUpdate.tryFromApi(json), throwsFormatException);
      }
    });

    test('an absent actorName reads as a placeholder, not an empty line', () {
      final json = activityJson()..remove('actorName');
      expect(CircleUpdate.tryFromApi(json)!.personName, 'Member');
    });
  });
}
