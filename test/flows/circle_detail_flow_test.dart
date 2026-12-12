import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/shared/components/app_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// A Circle's own full-screen page: the V3 redesign's hero, Invite/Listen actions and its four
/// Updates/Bible/Prayers/Members tabs. `circles_flow_test.dart` keeps covering Create, Discover,
/// join-by-code, settings and Leave; this file covers what is new in the redesign.
///
/// [_LiveLikeCircleRepository] mirrors what `ApiCircleRepository` actually answers today (see
/// `CircleRepository`'s own class note): no per-Circle progress, and an empty activity feed and
/// prayer board until later milestones wire those endpoints up. Member removal is *not* stubbed
/// out — `DELETE /circles/:id/members/:userId` is live, so a live-shape Circle offers Remove on
/// the same terms a mock one does. `fetchDetail` is overridden the same way `Circle.fromApi`
/// leaves a live Circle: no member ids, no progress. What this proves is that the gating still
/// standing ("Ask for prayer", Updates/Bible reading as empty/not-tracked) comes from `isMockMode`
/// and from those empty responses, not from any live-mode special case in the view.
class _LiveLikeCircleRepository extends MockCircleRepository {
  _LiveLikeCircleRepository() : super(latency: Duration.zero);

  @override
  Future<Circle> fetchDetail(String id) async {
    final circle = await super.fetchDetail(id);
    return Circle(
      id: circle.id,
      name: circle.name,
      visibility: circle.visibility,
      language: circle.language,
      country: circle.country,
      scene: circle.scene,
      role: circle.role,
      joined: circle.joined,
    );
  }

  @override
  Future<List<CircleBookProgress>> fetchBookProgress(String circleId) async => const [];

  @override
  Future<CircleUpdatePage> fetchPrayerUpdates(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) async => const CircleUpdatePage.empty();

  @override
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) async => const CirclePrayerPage.empty();

  @override
  Future<CirclePrayerRequest> postPrayerRequest({required String circleId, required String title}) {
    throw UnsupportedError('Phase 1 has no per-Circle prayer board.');
  }

  // removeMember is deliberately *not* overridden: it is a live endpoint now, so this repository
  // removes the member the way the API does.
}

/// A Circle whose roles the test picks, so the three separate reasons Remove can be withheld can
/// be told apart: [viewerRole] is the role the circle reports for you, and [ownerId] names which
/// member row carries [CircleRole.owner]. [removalError] makes `removeMember` fail the way the API
/// can, and [removeCalls]/[memberFetches] record what the view actually asked for.
class _RoledCircleRepository extends _LiveLikeCircleRepository {
  _RoledCircleRepository({required this.viewerRole, this.ownerId, this.removalError});

  final CircleRole viewerRole;
  final String? ownerId;
  final Object? removalError;
  int removeCalls = 0;
  int memberFetches = 0;

  @override
  Future<Circle> fetchDetail(String id) async =>
      (await super.fetchDetail(id)).copyWith(role: viewerRole);

  @override
  Future<CircleMembersPage> fetchMembers({
    required String circleId,
    int page = 1,
    int pageSize = 20,
  }) async {
    memberFetches++;
    final result = await super.fetchMembers(circleId: circleId, page: page, pageSize: pageSize);
    return CircleMembersPage(
      items: [
        for (final member in result.items)
          CircleMember(
            userId: member.userId,
            displayName: member.displayName,
            role: member.userId == 'me'
                ? viewerRole
                : (member.userId == ownerId ? CircleRole.owner : member.role),
            joinedAt: member.joinedAt,
            versesRead: member.versesRead,
          ),
      ],
      page: result.page,
      pageSize: result.pageSize,
      hasMore: result.hasMore,
    );
  }

  @override
  Future<void> removeMember({required String circleId, required String userId}) async {
    removeCalls++;
    final error = removalError;
    if (error != null) throw error;
    return super.removeMember(circleId: circleId, userId: userId);
  }
}

Services _liveLikeServices({CircleRepository? circles}) => Services(
  authRepository: MockAuthRepository(latency: Duration.zero),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(
    latency: Duration.zero,
    bible: MockBibleRepository(latency: Duration.zero),
  ),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero),
  circleRepository: circles ?? _LiveLikeCircleRepository(),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
  // isMockMode defaults to false: this is the "live" shape, with mock data underneath.
);

void main() {
  group('opening a Circle', () {
    testWidgets('pushes a full-screen page, keeps the bottom bar, and back returns to the list', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-c1');
      expect(find.text('Davao Victory Church'), findsWidgets);
      expect(find.byKey(const Key('nav-circles')), findsOneWidget, reason: 'the bottom bar stays');
      expect(find.text('Your circles'), findsNothing);

      await tapKey(tester, 'circle-detail-back');
      expect(find.text('Your circles'), findsOneWidget);
      expect(find.text('Davao Victory Church'), findsOneWidget, reason: 'back to the list card');
    });
  });

  group('the Updates tab', () {
    testWidgets('shows the Bible/round/prayers stat tiles and the circle\'s own activity', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');

      expect(find.text('3×'), findsOneWidget, reason: 'Bible finished 3 times');
      expect(find.text('36%'), findsOneWidget, reason: '11,240 / 31,102 verses');
      expect(find.text('8'), findsWidgets, reason: 'prayers this week from the seeded request');

      expect(find.text('Latest'), findsOneWidget);
      expect(
        find.text('Pastor Ben asked for prayer: “Strength for Pastor Ben this Sunday”'),
        findsOneWidget,
      );
      expect(find.text('Joshua Reyes prayed for Maria\'s request'), findsOneWidget);
      expect(find.textContaining('read a verse'), findsWidgets, reason: 'a member\'s voiced verse');
    });
  });

  group('the Bible tab', () {
    testWidgets('shows the circle\'s round progress and all 66 books', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');
      await tapText(tester, 'Bible');

      expect(find.text('Our Bible · English · Round 4'), findsOneWidget);
      expect(find.text('Finished 3×'), findsOneWidget);
      expect(find.text('11,240 of 31,102 verses'), findsOneWidget);
      expect(find.text('Books'), findsOneWidget);
      expect(find.text('All 66'), findsOneWidget);
      expect(find.text('Genesis'), findsOneWidget);
      expect(find.textContaining('248 / 1,533 verses'), findsOneWidget);
      expect(find.text('Exodus'), findsOneWidget, reason: 'every one of the 66 books is listed');
      expect(find.text('Revelation'), findsOneWidget);
    });
  });

  group('the Prayers tab', () {
    testWidgets('is the circle\'s own board: search, sort, filter, pray and save all work', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2'); // Santos Family: the example data's admin circle.
      await tapText(tester, 'Prayers');

      expect(find.textContaining('Santos Family'), findsWidgets);
      expect(find.text('Day 1'), findsOneWidget);
      expect(find.text("Tita Grace's visa interview"), findsOneWidget);
      expect(find.text('Grace Lim · Singapore'), findsOneWidget);
      expect(find.text('20h'), findsOneWidget);
      expect(find.text('Pray'), findsOneWidget);

      // Searching for something that is not there empties the board.
      await enterField(tester, 'circle-prayer-search', 'nothing matches this');
      await settle(tester);
      expect(find.text('No prayer requests yet.'), findsOneWidget);
      await enterField(tester, 'circle-prayer-search', '');
      await settle(tester);
      expect(find.text("Tita Grace's visa interview"), findsOneWidget);

      // Praying moves the card out of "Not prayed today".
      await tapText(tester, 'Pray');
      expect(find.text('You prayed'), findsOneWidget);
      await tapKey(tester, 'circle-prayer-filter-not-prayed');
      expect(find.text('No prayer requests yet.'), findsOneWidget);
      await tapKey(tester, 'circle-prayer-filter-not-prayed');
      expect(find.text("Tita Grace's visa interview"), findsOneWidget);
    });

    testWidgets('Ask for prayer posts to the circle\'s own wall, not the global Prayer Wall', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');
      await tapText(tester, 'Prayers');

      await tapKey(tester, 'circle-ask-for-prayer');
      expect(find.text('Ask for prayer'), findsWidgets);
      await enterField(tester, 'circle-ask-for-prayer-title', 'A circle-only request about my exam');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(find.text('A circle-only request about my exam'), findsOneWidget);

      // The real Prayer Wall never sees it, and the circle board never sees the real Wall's own
      // requests: the two are deliberately separate (see `CirclePrayerRequest`'s class note).
      await tapKey(tester, 'circle-detail-back');
      await tapKey(tester, 'nav-prayers');
      expect(find.text('A circle-only request about my exam'), findsNothing);
      expect(find.text('Job interview on Friday'), findsOneWidget, reason: 'a real Wall request');

      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');
      await tapText(tester, 'Prayers');
      expect(find.text('Job interview on Friday'), findsNothing);
    });
  });

  group('the Members tab', () {
    testWidgets('orders Pastor Ben (admin) first and "You" last, and shows verses read', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');
      await tapText(tester, 'Members');

      expect(find.text('Pastor Ben'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('11 verses read'), findsOneWidget, reason: "Pastor Ben's own count");
      expect(find.text('You'), findsOneWidget);

      final pastorBenTop = tester.getTopLeft(find.text('Pastor Ben')).dy;
      final youTop = tester.getTopLeft(find.text('You')).dy;
      expect(pastorBenTop, lessThan(youTop), reason: 'the admin floats to the top, "You" stays last');

      // An ordinary member (the viewer's own role here) cannot remove anyone.
      expect(find.byKey(const Key('circle-edit')), findsNothing);
      expect(find.text('Remove'), findsNothing);
    });

    testWidgets('an admin can remove a member in mock mode', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2'); // Santos Family: the viewer is admin here.
      await tapText(tester, 'Members');

      expect(find.text('Maria Santos'), findsOneWidget);
      // Three named members (not "You", the admin) each get a Remove button.
      expect(find.text('Remove'), findsNWidgets(3));

      await tapText(tester, 'Remove');
      expect(find.text('Maria Santos'), findsNothing);
      expect(find.text('Maria Santos removed.'), findsOneWidget);
    });

    testWidgets('an owner can remove members, and never their own row', (tester) async {
      final circles = _RoledCircleRepository(viewerRole: CircleRole.owner);
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');

      // Four rows: three named members plus "You", the owner. Only the three get Remove.
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Remove'), findsNWidgets(3), reason: 'the owner\'s own row is not removable');

      await tapText(tester, 'Remove');
      expect(circles.removeCalls, 1);
      expect(find.text('Maria Santos'), findsNothing);
      expect(find.text('Maria Santos removed.'), findsOneWidget);
    });

    testWidgets('an admin is not offered Remove on the owner\'s row', (tester) async {
      // p0 (Maria Santos) is this circle's owner, and the viewer is its admin: the admin may
      // remove the other two named members, but not the owner and not themselves.
      final circles = _RoledCircleRepository(viewerRole: CircleRole.admin, ownerId: 'p0');
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');

      expect(find.text('Maria Santos'), findsOneWidget);
      expect(find.text('Owner'), findsOneWidget, reason: 'her row is badged as the owner');
      expect(find.text('Remove'), findsNWidgets(2), reason: 'not the owner, not yourself');
    });

    testWidgets('an ordinary member is offered no removal at all', (tester) async {
      final circles = _RoledCircleRepository(viewerRole: CircleRole.member, ownerId: 'p0');
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');

      expect(find.text('Maria Santos'), findsOneWidget, reason: 'the list still loads');
      expect(find.text('Remove'), findsNothing);
      expect(circles.removeCalls, 0);
    });

    testWidgets('a 403 says so and reloads the list instead of dropping the row', (tester) async {
      final circles = _RoledCircleRepository(
        viewerRole: CircleRole.admin,
        removalError: const Forbidden('Forbidden.', 'circle_forbidden'),
      );
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');
      final fetchesBefore = circles.memberFetches;

      await tapText(tester, 'Remove');
      expect(circles.removeCalls, 1);
      expect(find.text('You are not allowed to remove members of this circle.'), findsOneWidget);
      expect(find.text('Maria Santos'), findsOneWidget, reason: 'she is still a member');
      expect(circles.memberFetches, greaterThan(fetchesBefore), reason: 'the list is re-read');
    });

    testWidgets('removing the owner reports that rule by its own name', (tester) async {
      final circles = _RoledCircleRepository(
        viewerRole: CircleRole.admin,
        removalError: const Forbidden('Forbidden.', 'owner_cannot_be_removed'),
      );
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');

      await tapText(tester, 'Remove');
      expect(find.text('The circle\u2019s owner cannot be removed.'), findsOneWidget);
    });

    testWidgets('a stale 404 refreshes rather than reporting a failure', (tester) async {
      // Someone else removed her first. Nothing went wrong for this reader, so the message says
      // she is gone, not that the app broke, and the stale list is re-read.
      final circles = _RoledCircleRepository(
        viewerRole: CircleRole.admin,
        removalError: const NotFound('Not found.', 'circle_not_found'),
      );
      await startApp(tester, using: _liveLikeServices(circles: circles));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');
      final fetchesBefore = circles.memberFetches;

      await tapText(tester, 'Remove');
      expect(find.text('Maria Santos is no longer a member of this circle.'), findsOneWidget);
      expect(
        find.text('Could not remove this member. Check your connection and try again.'),
        findsNothing,
        reason: 'a stale row is not a failure',
      );
      expect(circles.memberFetches, greaterThan(fetchesBefore));
    });
  });

  group('Listen', () {
    testWidgets('plays the circle\'s most recent member voice-reading', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');

      await tapKey(tester, 'circle-detail-listen');
      expect(
        services.player.current?.item.key.startsWith('circle-listen-'),
        true,
        reason: 'tapping Listen starts playing a member\'s voiced verse',
      );
      services.player.stop();
    });

    testWidgets('is disabled when the circle has no voiced verses to play', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-create');
      await enterField(tester, 'create-circle-name', 'Brand New Circle');
      await tapKey(tester, 'create-circle-submit');
      await tapText(tester, 'Done');
      await tapText(tester, 'Brand New Circle');

      final listen = tester.widget<AppButton>(find.byKey(const Key('circle-detail-listen')));
      expect(listen.onPressed, isNull, reason: 'a brand new circle has no members and no readings');
    });
  });

  group('Invite', () {
    testWidgets('reuses the existing invitation-code create/copy/revoke flow', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');

      await tapKey(tester, 'circle-detail-invite');
      expect(find.text('Invitations'), findsOneWidget);
      await tapKey(tester, 'circle-create-invite');
      expect(find.bySemanticsLabel('Copy invitation code'), findsOneWidget);
      expect(find.bySemanticsLabel('Revoke invitation'), findsOneWidget);

      // The test binding leaves the clipboard channel's platform call pending with no reply
      // unless something answers it; a real device always does.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async => null,
      );
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final copyButton = find.bySemanticsLabel('Copy invitation code');
      await tester.ensureVisible(copyButton);
      await tester.pump();
      await tester.tap(copyButton);
      await settle(tester);
      expect(find.text('Invitation code copied.'), findsOneWidget);

      final revokeButton = find.bySemanticsLabel('Revoke invitation');
      await tester.ensureVisible(revokeButton);
      await tester.pump();
      await tester.tap(revokeButton);
      await settle(tester);
      expect(find.text('Invitation revoked.'), findsOneWidget);
    });

    testWidgets('"Invite people" at the bottom of Members opens the same sheet', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c1');
      await tapText(tester, 'Members');

      await tapKey(tester, 'circle-invite-people');
      expect(find.text('Invitations'), findsOneWidget);
    });
  });

  group('mock versus live mode', () {
    testWidgets(
      'Updates, Bible progress and "Ask for prayer" stay mock-mode only; removal does not',
      (tester) async {
        await startApp(tester, using: _liveLikeServices());
        await tapKey(tester, 'nav-circles');
        await tapKey(tester, 'circle-c2'); // the viewer is still admin here.

        // Updates: nothing to show (no activity feed, and a live Circle has no member ids to
        // filter the voiced-verse feed by).
        expect(find.text('No activity yet in this circle.'), findsOneWidget);
        expect(find.text('3×'), findsNothing, reason: 'progress is not tracked for a live Circle');

        // Bible: not tracked.
        await tapText(tester, 'Bible');
        expect(find.text('Circle Bible progress is not tracked yet.'), findsOneWidget);

        // Prayers: no circle-scoped board, so no "Ask for prayer" button at all.
        await tapText(tester, 'Prayers');
        expect(find.byKey(const Key('circle-ask-for-prayer')), findsNothing);

        // Members: editing settings is still a real action, and so is removal now — the viewer is
        // this circle's admin, and `DELETE /circles/:id/members/:userId` is a live endpoint. Three
        // named members get a Remove button; "You" does not.
        await tapText(tester, 'Members');
        expect(find.byKey(const Key('circle-edit')), findsOneWidget, reason: 'still an admin action');
        expect(
          find.text('Remove'),
          findsNWidgets(3),
          reason: 'removal is gated by role and identity, not by mock mode',
        );

        // Listen: nothing to play, since a live Circle has no member ids either.
        final listen = tester.widget<AppButton>(find.byKey(const Key('circle-detail-listen')));
        expect(listen.onPressed, isNull);
      },
    );
  });
}
