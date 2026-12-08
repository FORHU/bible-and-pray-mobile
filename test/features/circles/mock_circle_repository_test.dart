import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/circles/api/sample_circles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockCircleRepository', () {
    test('serves the prototype\'s three example circles as "my circles"', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final page = await repo.fetchMyCircles();
      expect(page.items.map((c) => c.id), containsAll(sampleCircles.map((c) => c.id)));
      expect(page.items.length, sampleCircles.length);
      for (final circle in page.items) {
        expect(circle.joined, isTrue);
      }
    });

    test('discover lists public circles not yet joined, filtered by name', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final all = await repo.discover();
      expect(all.items.every((c) => c.visibility.name == 'public'), isTrue);
      // Davao Victory Church (already joined, public) plus the seeded discoverable circles.
      expect(all.items.map((c) => c.id), contains('c1'));
      expect(all.items.map((c) => c.id), contains('c4'));

      final filtered = await repo.discover(q: 'cebu');
      expect(filtered.items.single.id, 'c4');

      final none = await repo.discover(q: 'no such circle');
      expect(none.items, isEmpty);
    });

    test('create adds a new circle, owned by the caller, at the top of "my circles"', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.create(
        name: 'New Circle',
        description: 'A new one',
        visibility: CircleVisibility.private,
        language: 'English',
        country: 'Philippines',
      );
      expect(circle.role, CircleRole.owner);
      expect(circle.joined, isTrue);

      final page = await repo.fetchMyCircles();
      expect(page.items.first.id, circle.id);
    });

    test('joinPublic joins once, then is idempotent', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final first = await repo.joinPublic('c4');
      expect(first.joined, isTrue);
      expect(first.circle.role, CircleRole.member);

      final second = await repo.joinPublic('c4');
      expect(second.joined, isFalse);
    });

    test('leave removes a non-owner member from "my circles"', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      await repo.joinPublic('c4');
      await repo.leave('c4');

      final page = await repo.fetchMyCircles();
      expect(page.items.map((c) => c.id), isNot(contains('c4')));
    });

    test('the owner cannot leave their own circle', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.create(name: 'Mine', visibility: CircleVisibility.private);
      await expectLater(
        repo.leave(circle.id),
        throwsA(isA<Conflict>().having((e) => e.code, 'code', 'owner_transfer_required')),
      );
    });

    test('createInvite returns a usable code, and redeeming it while already a member is idempotent', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.create(name: 'Private Circle', visibility: CircleVisibility.private);
      final invite = await repo.createInvite(circleId: circle.id, type: CircleInviteType.reusable);
      expect(invite.code, hasLength(43));

      // The owner already belongs to the Circle they just created, so redeeming their own
      // invitation confirms membership without consuming it as a fresh join.
      final result = await repo.redeemInvite(invite.code);
      expect(result.circle.id, circle.id);
      expect(result.joined, isFalse);
    });

    test('a joined invitation lets a non-member join by code', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final invite = await repo.createInvite(circleId: 'c1', type: CircleInviteType.reusable);
      await repo.leave('c1');

      final result = await repo.redeemInvite(invite.code);
      expect(result.joined, isTrue);
      expect(result.circle.id, 'c1');
    });

    test('an invalid invitation code is rejected as not found', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      await expectLater(
        repo.redeemInvite('not-a-real-code'),
        throwsA(isA<NotFound>().having((e) => e.code, 'code', 'invite_invalid')),
      );
    });

    test('revoking an invitation makes it unredeemable', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.create(name: 'Private Circle', visibility: CircleVisibility.private);
      final invite = await repo.createInvite(circleId: circle.id, type: CircleInviteType.reusable);
      await repo.revokeInvite(circleId: circle.id, inviteId: invite.id);

      await expectLater(repo.redeemInvite(invite.code), throwsA(isA<NotFound>()));
    });

    test('fetchMembers includes the caller, with their own role, and never reports a total', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.fetchDetail('c2'); // Santos Family: role admin in the example data.
      final page = await repo.fetchMembers(circleId: 'c2');
      expect(page.items, isNotEmpty);
      expect(page.items.first.role, circle.role);
      expect(page.items.first.userId, 'me');
      expect(page.hasMore, isFalse);
    });

    test('update changes a circle\'s settings in place', () async {
      final repo = MockCircleRepository(latency: Duration.zero);
      final circle = await repo.create(name: 'Original name', visibility: CircleVisibility.private);
      final updated = await repo.update(
        circleId: circle.id,
        name: 'New name',
        visibility: CircleVisibility.public,
      );
      expect(updated.name, 'New name');
      expect(updated.visibility, CircleVisibility.public);
    });
  });
}
