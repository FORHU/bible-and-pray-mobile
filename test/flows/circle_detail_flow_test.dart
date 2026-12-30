import 'dart:async';
import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/features/circles/api/api_circle_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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
import 'package:biblenprayer/shared/components/voice.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers.dart';

/// A Circle's own full-screen page: the V3 redesign's hero, Invite/Listen actions and its four
/// Updates/Bible/Prayers/Members tabs. `circles_flow_test.dart` keeps covering Create, Discover,
/// join-by-code, settings and Leave; this file covers what is new in the redesign.
///
/// A live-shaped Circle with an empty activity feed and prayer board, and no tracked Bible progress.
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

  // This double also exercises boards whose repository only supports reading and posting.
  @override
  bool get supportsPrayerActions => false;
}

/// A live-shape Circle whose prayer board actually has rows, paginated the way
/// `GET /circles/:id/prayers` paginates. [listError] and [postError] make either call fail the
/// way the API can; [postDelay] holds a create open so a test can tap again while it is in
/// flight. [listCalls]/[postCalls] record what the view asked for, and [pagesRequested] records
/// the exact `page` values, so a duplicate read is visible.
class _PrayerBoardCircleRepository extends _LiveLikeCircleRepository {
  _PrayerBoardCircleRepository({
    this.board = const <String>[],
    this.pageSize = 20,
    this.listError,
    this.postError,
    this.postDelay = Duration.zero,
    this.prayedByMe = false,
  });

  /// The board's titles, newest first, exactly as the server would order them.
  final List<String> board;
  final int pageSize;
  Object? listError;
  Object? postError;
  final Duration postDelay;

  /// Whether the viewer has already prayed for the seeded requests.
  final bool prayedByMe;

  /// The board as it stands, newest first. Each row keeps the `createdAt` it was given, so the
  /// server's order and the Prayers tab's own "Newest" sort agree instead of fighting.
  final List<({String title, DateTime createdAt})> live = [];
  final List<int> pagesRequested = [];
  int listCalls = 0;
  int postCalls = 0;
  int _nextId = 0;
  bool _seeded = false;

  /// Noon on an arbitrary day: seeded rows step back from here, posted ones step forward, so a
  /// new request is always the newest on the board.
  static final _base = DateTime(2026, 6, 1, 12);

  List<String> get titles => [for (final row in live) row.title];

  CirclePrayerRequest _request(String circleId, ({String title, DateTime createdAt}) row) =>
      CirclePrayerRequest(
        id: 'live-${_nextId++}',
        circleId: circleId,
        authorId: 'u7',
        authorName: 'Maria Santos',
        title: row.title,
        // A live request carries none of the prototype's own fields; leaving them null here is
        // what makes these tests exercise the null-safe card.
        createdAt: row.createdAt,
        prayedByMe: prayedByMe,
      );

  @override
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    listCalls++;
    pagesRequested.add(page);
    final error = listError;
    if (error != null) throw error;
    if (!_seeded) {
      _seeded = true;
      for (var i = 0; i < board.length; i++) {
        live.add((title: board[i], createdAt: _base.subtract(Duration(minutes: i))));
      }
    }
    final size = this.pageSize;
    final start = (page - 1) * size;
    final slice = start >= live.length
        ? const <({String title, DateTime createdAt})>[]
        : live.skip(start).take(size);
    return CirclePrayerPage(
      items: [for (final row in slice) _request(circleId, row)],
      total: live.length,
      page: page,
      pageSize: size,
    );
  }

  @override
  Future<CirclePrayerRequest> postPrayerRequest({
    required String circleId,
    required String title,
  }) async {
    postCalls++;
    if (postDelay > Duration.zero) await Future<void>.delayed(postDelay);
    final error = postError;
    if (error != null) throw error;
    final row = (title: title, createdAt: _base.add(Duration(minutes: postCalls)));
    live.insert(0, row);
    return _request(circleId, row);
  }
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

  group('the live prayer board', () {
    Future<void> openPrayers(WidgetTester tester, Services using) async {
      await startApp(tester, using: using);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Prayers');
    }

    testWidgets('lists the board in the order the server sent it', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        board: const ['Newest request', 'Middle request', 'Oldest request'],
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      expect(circles.pagesRequested, [1], reason: 'page one, asked for exactly once');
      expect(find.text('Newest request'), findsOneWidget);
      expect(find.text('Oldest request'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Newest request')).dy,
        lessThan(tester.getTopLeft(find.text('Oldest request')).dy),
        reason: "the server's own order is preserved, not re-sorted",
      );
    });

    testWidgets('a live request with no day, place or countdown still renders', (tester) async {
      final circles = _PrayerBoardCircleRepository(board: const ['A safe trip home']);
      await openPrayers(tester, _liveLikeServices(circles: circles));

      expect(find.text('A safe trip home'), findsOneWidget);
      expect(find.text('Maria Santos'), findsOneWidget, reason: 'the byline has no place suffix');
      expect(find.textContaining('Day 1'), findsNothing, reason: 'a live request has no round');
      expect(find.byType(CountdownRing), findsNothing, reason: 'a live request never expires');
      expect(find.byType(VoiceRow), findsNothing, reason: 'a live request carries no recording');
    });

    testWidgets('an empty board reads as empty, not as a failure', (tester) async {
      final circles = _PrayerBoardCircleRepository();
      await openPrayers(tester, _liveLikeServices(circles: circles));

      expect(find.text('No prayer requests yet.'), findsOneWidget);
      expect(find.byKey(const Key('circle-prayers-error')), findsNothing);
      expect(find.byKey(const Key('circle-prayers-load-more')), findsNothing);
    });

    testWidgets('a failed read offers Retry, which reloads the tab', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        board: const ['A safe trip home'],
        listError: const ServerError('Boom.'),
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      expect(find.byKey(const Key('circle-prayers-error')), findsOneWidget);
      expect(find.text("Could not load this circle\u2019s prayer requests."), findsOneWidget);
      expect(find.text('A safe trip home'), findsNothing);

      // Retry re-reads page one, and the board that now answers is shown.
      circles.listError = null;
      await tapText(tester, 'Try again');
      expect(find.byKey(const Key('circle-prayers-error')), findsNothing);
      expect(find.text('A safe trip home'), findsOneWidget);
      expect(circles.pagesRequested, [1, 1], reason: 'Retry re-reads page one, not page two');
    });

    testWidgets('Load more appends the next page without repeating the first', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        board: const ['First', 'Second', 'Third'],
        pageSize: 2,
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('Third'), findsNothing, reason: 'still on page one');

      await tapKey(tester, 'circle-prayers-load-more');
      expect(circles.pagesRequested, [1, 2]);
      expect(find.text('First'), findsOneWidget, reason: 'accumulated, and not duplicated');
      expect(find.text('Second'), findsOneWidget);
      expect(find.text('Third'), findsOneWidget);
      expect(
        find.byKey(const Key('circle-prayers-load-more')),
        findsNothing,
        reason: 'the whole board has been read',
      );
    });

    testWidgets('Ask for prayer posts to the live board and shows it at once', (tester) async {
      final circles = _PrayerBoardCircleRepository(board: const ['An older request']);
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'My exam on Thursday');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(circles.postCalls, 1);
      expect(find.text('My exam on Thursday'), findsOneWidget);
      expect(find.text('An older request'), findsOneWidget, reason: 'the board is not replaced');
      expect(
        find.byKey(const Key('circle-prayers-load-more')),
        findsNothing,
        reason: 'the total moved with the insert, so nothing is reported unread',
      );
    });

    testWidgets('a blank title is never posted', (tester) async {
      final circles = _PrayerBoardCircleRepository();
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', '   ');
      final post = tester.widget<AppButton>(find.byKey(const Key('circle-ask-for-prayer-post')));
      expect(post.onPressed, isNull, reason: 'whitespace is not a request');
      expect(circles.postCalls, 0);
    });

    testWidgets('narrow composer counts and submits up to 400 whole graphemes above the keyboard', (tester) async {
      final circles = _PrayerBoardCircleRepository();
      await openPrayers(tester, _liveLikeServices(circles: circles));
      tester.view.physicalSize = const Size(1080, 2160); // 360 × 720 logical pixels.
      await tester.pump();
      await tapKey(tester, 'circle-ask-for-prayer');
      expect(find.text('0 / 400'), findsOneWidget);

      const field = 'circle-ask-for-prayer-title';
      const emoji = '👩🏽‍💻';
      const accent = 'e\u0301';
      await enterField(tester, field, '$emoji$accent');
      tester.view.viewInsets = const FakeViewPadding(bottom: 810);
      await tester.pump();
      expect(find.text('2 / 400'), findsOneWidget);
      await enterField(tester, field, emoji);
      expect(find.text('1 / 400'), findsOneWidget);

      final title = '${'x' * 398}$accent$emoji';
      await enterField(tester, field, title);
      expect(find.text('400 / 400'), findsOneWidget);
      await enterField(tester, field, '${title}z');
      expect(find.text('400 / 400'), findsOneWidget);
      final post = find.byKey(const Key('circle-ask-for-prayer-post'));
      expect(tester.getRect(post).bottom, lessThanOrEqualTo(450));
      await tester.tap(post);
      await settle(tester);
      expect(circles.titles, [title]);
    });

    testWidgets('a second tap cannot post while the first is still in flight', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        postDelay: const Duration(milliseconds: 400),
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'Only once, please');
      // Not `tapKey`: that settles, which would let the post finish before the second tap.
      await tester.tap(find.byKey(const Key('circle-ask-for-prayer-post')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final ask = tester.widget<AppButton>(find.byKey(const Key('circle-ask-for-prayer')));
      expect(ask.onPressed, isNull, reason: 'Ask for prayer is inert while posting');
      expect(find.text('Posting…'), findsOneWidget);

      await settle(tester);
      expect(circles.postCalls, 1, reason: 'exactly one request was created');
      expect(find.text('Only once, please'), findsOneWidget);
      final after = tester.widget<AppButton>(find.byKey(const Key('circle-ask-for-prayer')));
      expect(after.onPressed, isNotNull, reason: 'and the button comes back');
    });

    testWidgets('a rejected title reports what the API said', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        postError: const BadRequest('"title" is not allowed to be empty', 'invalid_request'),
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'Something the API refuses');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(find.text('"title" is not allowed to be empty'), findsOneWidget);
      expect(find.text('Something the API refuses'), findsNothing, reason: 'nothing was created');
    });

    testWidgets('an archived circle reports a read-only board', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        postError: const Conflict('Unavailable.', 'circle_unavailable'),
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'Into an archived circle');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(
        find.text('This circle is archived, so its prayer board is read-only.'),
        findsOneWidget,
      );
    });

    testWidgets('a lost membership says so rather than reporting a network fault', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        postError: const NotFound('Not found.', 'circle_not_found'),
      );
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'After being removed');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(find.text('You are no longer a member of this circle.'), findsOneWidget);
    });

    testWidgets('a transport failure falls back to the generic message', (tester) async {
      final circles = _PrayerBoardCircleRepository(postError: const ServerError('Boom.'));
      await openPrayers(tester, _liveLikeServices(circles: circles));

      await tapKey(tester, 'circle-ask-for-prayer');
      await enterField(tester, 'circle-ask-for-prayer-title', 'When the server is down');
      await tapKey(tester, 'circle-ask-for-prayer-post');

      expect(
        find.text('Could not post your request. Check your connection and try again.'),
        findsOneWidget,
      );
    });
  });

  group('authenticated Circle prayer actions', () {
    Future<void> openBoard(
      WidgetTester tester,
      Future<http.Response> Function(http.Request) action, {
      bool mine = false,
      bool hasNextPage = false,
      CirclePrayResult Function()? prayerState,
      Future<http.Response> Function(http.Request)? updates,
      bool startOnUpdates = false,
      String role = 'member',
      String status = 'active',
      Future<http.Response> Function(http.Request)? reading,
    }) async {
      final circle = {'id': 'c2', 'name': 'Tuesday Bible Study', 'visibility': 'private', 'joined': true, 'role': role, 'status': status};
      final client = ApiClient(MockClient((req) async {
        if (req.url.path == '/v1/circles/c2/reading' && reading != null) return reading(req);
        if (req.method == 'POST') return action(req);
        if (req.url.path == '/v1/circles/c2/updates') {
          if (updates != null) return updates(req);
          return http.Response('{"message":{"items":[],"page":1,"pageSize":20,"total":0}}', 200);
        }
        final state = prayerState?.call() ?? (prayedCount: 3, prayedByMe: false);
        final message = switch (req.url.path) {
          '/v1/circles/c2' => circle,
          '/v1/circles/c2/members' => {'items': [], 'page': 1, 'pageSize': 20, 'hasMore': false},
          '/v1/circles/c2/prayers' => {
            'items': [{
              'id': req.url.queryParameters['page'] == '2' ? 'r2' : 'r1',
              'circleId': 'c2',
              'title': req.url.queryParameters['page'] == '2' ? 'Next request' : 'A safe trip home',
              'authorName': 'Maria Santos',
              'createdAt': '2026-06-01T12:00:00Z', 'mine': mine,
              'prayedCount': state.prayedCount, 'prayedByMe': state.prayedByMe,
            }], 'page': int.parse(req.url.queryParameters['page']!), 'pageSize': hasNextPage ? 1 : 20, 'total': hasNextPage ? 2 : 1,
          },
          '/v1/circles' => {'items': [circle], 'page': 1, 'pageSize': 20, 'total': 1},
          _ => throw StateError('Unexpected GET ${req.url}'),
        };
        return http.Response(jsonEncode({'message': message}), 200);
      }), baseUrl: 'https://example.test');
      await startApp(tester, using: _liveLikeServices(circles: ApiCircleRepository(client)));
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      if (!startOnUpdates) await tapText(tester, 'Prayers');
    }

    http.Response answerConfirmation() => http.Response(jsonEncode({
      'message': {
        'id': 'r1', 'circleId': 'c2', 'title': 'A safe return', 'authorId': 'u7',
        'authorName': 'Maria Santos', 'createdAt': '2026-06-01T12:00:00Z',
        'status': 'answered', 'answeredAt': '2026-06-02T12:00:00Z', 'mine': true,
        'prayedCount': 9, 'prayedByMe': false, 'savedByMe': true,
      },
    }), 200);

    Map<String, dynamic> activity(String id, String kind, String message) => {
      'id': id, 'kind': kind, 'message': message, 'actorName': 'Maria', 'actorId': 'u1',
      'circleId': 'c2', 'requestId': null, 'createdAt': '2026-06-01T12:00:00Z',
    };

    http.Response feed(List<Map<String, dynamic>> items, {int page = 1, int size = 20, int? total}) =>
        http.Response(jsonEncode({'message': {
          'items': items, 'page': page, 'pageSize': size, 'total': total ?? items.length,
        }}), 200);

    http.Response selection({Map<String, dynamic>? reference, int count = 4}) =>
        http.Response(jsonEncode({'message': {
          ...?reference, if (reference == null) ...{'version': 'en-asv', 'bookId': 'john', 'chapter': 3},
          'setBy': {'userId': 'u1', 'displayName': 'Maria'}, 'setAt': '2026-06-01T00:00:00Z', 'readCount': count,
        }}), 200);

    testWidgets('member retries reading load, opens the chapter and refreshes participation on return', (tester) async {
      final pending = Completer<http.Response>();
      var reads = 0;
      await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true,
        reading: (_) async {
          if (++reads == 1) return pending.future;
          return selection(count: reads == 2 ? 4 : 5);
        });
      await tapText(tester, 'Bible');
      expect(find.text('Shared Bible reading'), findsOneWidget);
      expect(find.text('No chapter has been selected yet.'), findsNothing);
      pending.complete(http.Response('{}', 503));
      await settle(tester);
      await tapText(tester, 'Try again');
      expect(find.text('4 members have read this chapter'), findsOneWidget);
      expect(find.byKey(const Key('circle-reading-set')), findsNothing);
      await tapKey(tester, 'circle-reading-open');
      expect(find.byKey(const Key('mark-read')), findsOneWidget);
      await tapKey(tester, 'mark-read');
      await tapKey(tester, 'chapter-back');
      expect(find.text('5 members have read this chapter'), findsOneWidget);
      expect(reads, 3);
    });

    testWidgets('paging through the shared chapter stays in the circle reading, and back returns to the circle', (tester) async {
      var reads = 0;
      await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true,
        reading: (_) async => selection(count: ++reads == 1 ? 4 : 5));
      await tapText(tester, 'Bible');
      expect(find.text('4 members have read this chapter'), findsOneWidget);
      await tapKey(tester, 'circle-reading-open');
      await tapKey(tester, 'next-chapter');
      final location = GoRouter.of(tester.element(find.byKey(const Key('chapter-back'))))
          .routerDelegate.currentConfiguration.last;
      expect((location as ImperativeRouteMatch).matches.uri.toString(),
          '/bible/john/4?version=en-asv&from=circle&circleVersion=en-asv&circleChapter=3');
      await tapKey(tester, 'chapter-back');
      expect(find.text('Shared Bible reading'), findsOneWidget);
      expect(find.text('5 members have read this chapter'), findsOneWidget);
    });

    group('reading the shared chapter in another translation', () {
      /// Opens the circle's reading of [bookId] [chapter] (ASV). [methods] collects every call made
      /// about the assignment; its count is the members the example server has as having read it.
      Future<List<String>> openReading(WidgetTester tester, {String bookId = 'john', int chapter = 3}) async {
        final methods = <String>[];
        await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true,
          reading: (req) async {
            methods.add(req.method);
            final read = await services.bible.repository.fetchReadChapters('en-asv');
            return selection(
              reference: {'version': 'en-asv', 'bookId': bookId, 'chapter': chapter},
              count: (read[bookId] ?? const {}).contains(chapter) ? 5 : 4,
            );
          });
        // The example reader may have read it already; start from not read.
        await services.bible.reading.setRead('en-asv', bookId, chapter, read: false);
        await tapText(tester, 'Bible');
        await tapKey(tester, 'circle-reading-refresh');
        expect(find.text('4 members have read this chapter'), findsOneWidget);
        await tapKey(tester, 'circle-reading-open');
        return methods;
      }

      Future<void> readIn(WidgetTester tester, String version) async {
        await tapKey(tester, 'chapter-edition-selector');
        await tapKey(tester, 'edition-$version');
      }

      Finder inEdition(String label) => find.descendant(
        of: find.byKey(const Key('chapter-edition-selector')), matching: find.text(label));

      bool isRead(String version, String bookId, int chapter) =>
          services.bible.reading.isRead(version, bookId, chapter);

      testWidgets('marking it read counts for the circle, whose assignment is untouched', (tester) async {
        final methods = await openReading(tester);
        await readIn(tester, 'de-tkw');
        expect(inEdition('Deutsch · TKW'), findsOneWidget);

        await tapKey(tester, 'mark-read');

        expect(find.text('Marked as read'), findsOneWidget);
        expect(isRead('en-asv', 'john', 3), isTrue);
        expect(isRead('de-tkw', 'john', 3), isFalse, reason: 'one completion, on the assignment');
        await tapKey(tester, 'chapter-back');
        expect(find.text('5 members have read this chapter'), findsOneWidget);
        expect(methods, everyElement('GET'), reason: 'no new assignment was made');
      });

      testWidgets('the mark follows the assignment through every translation, and can be undone in any', (tester) async {
        await openReading(tester);
        await tapKey(tester, 'mark-read');
        await readIn(tester, 'de-tkw');
        expect(find.text('Marked as read'), findsOneWidget);

        await readIn(tester, 'arb-kehm');
        await tapKey(tester, 'mark-read');
        expect(find.text('Mark as read'), findsOneWidget);
        expect(isRead('en-asv', 'john', 3), isFalse);

        await tapKey(tester, 'chapter-back');
        expect(find.text('4 members have read this chapter'), findsOneWidget);
      });

      testWidgets('opening it again keeps the translation chosen', (tester) async {
        await openReading(tester);
        await readIn(tester, 'de-tkw');
        await tapKey(tester, 'chapter-back');

        await tapKey(tester, 'circle-reading-open');

        expect(inEdition('Deutsch · TKW'), findsOneWidget);
        await tapKey(tester, 'mark-read');
        expect(isRead('en-asv', 'john', 3), isTrue);
      });

      testWidgets('without a choice it opens in the circle’s translation, whatever the app uses', (tester) async {
        await openReading(tester);
        await tapKey(tester, 'chapter-back');
        await services.bible.setVersion('de-tkw');
        await settle(tester);

        await tapKey(tester, 'circle-reading-open');

        expect(inEdition('English · ASV'), findsOneWidget);
      });

      testWidgets('a chapter paged to is your own reading; coming back is the circle’s again', (tester) async {
        await openReading(tester);
        await readIn(tester, 'de-tkw');
        await tapKey(tester, 'next-chapter');
        await tapKey(tester, 'mark-read');
        expect(isRead('de-tkw', 'john', 4), isTrue);
        expect(isRead('en-asv', 'john', 3), isFalse);

        await tapKey(tester, 'previous-chapter');
        expect(find.text('Mark as read'), findsOneWidget);
        await tapKey(tester, 'mark-read');
        expect(isRead('en-asv', 'john', 3), isTrue);
      });

      testWidgets('a chapter the other translation numbers differently still completes the assigned one', (tester) async {
        await openReading(tester, bookId: 'malachi', chapter: 4);
        await readIn(tester, 'de-tkw');
        expect(find.text('Chapter 3 of 3'), findsOneWidget);

        await tapKey(tester, 'mark-read');

        expect(isRead('en-asv', 'malachi', 4), isTrue);
        expect(isRead('en-asv', 'malachi', 3), isFalse);
        await tapKey(tester, 'chapter-back');
        expect(find.text('5 members have read this chapter'), findsOneWidget);
      });
    });

    testWidgets('admin saves once and shows only the returned selection and Updates', (tester) async {
      final pending = Completer<http.Response>();
      var posts = 0;
      var updates = 0;
      late Map<String, dynamic> reference;
      await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true, role: 'admin',
        updates: (_) async { updates++; return feed([]); },
        reading: (req) async {
          if (req.method == 'GET') return http.Response('{"message":null}', 200);
          posts++;
          reference = jsonDecode(req.body) as Map<String, dynamic>;
          return pending.future;
        });
      await tapText(tester, 'Bible');
      expect(find.text('No chapter has been selected yet.'), findsOneWidget);
      await tapKey(tester, 'circle-reading-set');
      final save = find.byKey(const Key('reading-confirm'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.tap(save, warnIfMissed: false);
      await settle(tester);
      expect(posts, 1);
      expect(find.textContaining('have read this chapter'), findsNothing);
      pending.complete(selection(reference: reference, count: 7));
      await settle(tester);
      expect(find.text('7 members have read this chapter'), findsOneWidget);
      expect(updates, 2);
    });

    testWidgets('an archived owner can read and refresh but cannot change the selection', (tester) async {
      var reads = 0;
      await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true,
        role: 'owner', status: 'archived', reading: (_) async {
          if (++reads == 1) return selection();
          return http.Response('{"code":"circle_not_found"}', 404);
        });
      await tapText(tester, 'Bible');
      expect(find.byKey(const Key('circle-reading-open')), findsOneWidget);
      expect(find.byKey(const Key('circle-reading-set')), findsNothing);
      await tapKey(tester, 'circle-reading-refresh');
      expect(find.byKey(const Key('circle-reading-error')), findsOneWidget);
      expect(find.byKey(const Key('circle-reading-open')), findsNothing);
    });

    for (final (status, code) in [(400, 'circle_reading_invalid_reference'), (403, 'circle_forbidden'), (409, 'circle_unavailable')]) {
      testWidgets('a rejected selection ($status) leaves the confirmed reading unchanged', (tester) async {
        var posts = 0;
        await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true, role: 'admin',
          reading: (req) async {
            if (req.method == 'GET') return http.Response('{"message":null}', 200);
            posts++;
            return http.Response(jsonEncode({'code': code, 'message': 'Rejected'}), status);
          });
        await tapText(tester, 'Bible');
        await tapKey(tester, 'circle-reading-set');
        await tapKey(tester, 'reading-confirm');
        expect(posts, 1);
        expect(find.text('No chapter has been selected yet.'), findsOneWidget);
        expect(find.byKey(const Key('circle-reading-open')), findsNothing);
        expect(find.byKey(const Key('circle-reading-set')), status == 400 ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('a lost write confirmation is reconciled without replaying the append', (tester) async {
      Map<String, dynamic>? saved;
      var writes = 0;
      await openBoard(tester, (_) async => throw StateError('Unexpected POST'), startOnUpdates: true, role: 'owner',
        reading: (req) async {
          if (req.method == 'GET') return saved == null ? http.Response('{"message":null}', 200) : selection(reference: saved);
          writes++;
          saved = jsonDecode(req.body) as Map<String, dynamic>;
          throw http.ClientException('Response lost');
        });
      await tapText(tester, 'Bible');
      await tapKey(tester, 'circle-reading-set');
      await tapKey(tester, 'reading-confirm');
      expect(find.text('4 members have read this chapter'), findsOneWidget);
      expect(writes, 1);
    });

    testWidgets('Updates shows loading, retry and empty, then refreshes all four kinds', (tester) async {
      final pending = Completer<http.Response>();
      var calls = 0;
      await openBoard(tester, (_) async => answerConfirmation(), startOnUpdates: true, updates: (_) async {
        switch (++calls) {
          case 1: return pending.future;
          case 2: return feed([]);
          default: return feed([
            activity('4', 'reading_changed', 'John 3'), activity('3', 'prayer_request_answered', 'My exam'),
            activity('2', 'prayer_answered', "Ben's request"), activity('1', 'prayer_asked', 'Recovery'),
          ]);
        }
      });
      expect(find.byKey(const Key('circle-updates-loading')), findsOneWidget);
      pending.complete(http.Response('{}', 503));
      await settle(tester);
      expect(find.byKey(const Key('circle-updates-error')), findsOneWidget);
      await tapText(tester, 'Try again');
      expect(find.text('No activity yet in this circle.'), findsOneWidget);
      await tapKey(tester, 'circle-updates-refresh');
      for (final text in ['Maria set the circle’s reading to John 3', 'Maria marked “My exam” answered',
        "Maria prayed for Ben's request", 'Maria asked for prayer: “Recovery”']) {
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('Updates retries the failed page, deduplicates overlaps and replaces on refresh', (tester) async {
      final pages = <int>[];
      final last = activity('old', 'prayer_asked', 'Older');
      final shared = activity('shared', 'prayer_asked', 'Overlap');
      await openBoard(tester, (_) async => answerConfirmation(), startOnUpdates: true, updates: (req) async {
        final page = int.parse(req.url.queryParameters['page']!);
        pages.add(page);
        if (pages.length == 2) return http.Response('{}', 500);
        if (pages.length == 4) return feed([shared, shared]);
        if (page == 2) return feed([shared, last], page: 2, size: 2, total: 4);
        return feed([activity('new', 'future_kind', ''), shared], size: 2, total: 4);
      });
      await tapKey(tester, 'circle-updates-load-more');
      expect(find.textContaining('Overlap'), findsOneWidget);
      await tapText(tester, 'Try again');
      expect(find.textContaining('Overlap'), findsOneWidget);
      expect(find.textContaining('Older'), findsOneWidget);
      expect(find.byKey(const Key('circle-updates-load-more')), findsNothing);
      await tapKey(tester, 'circle-updates-refresh');
      expect(find.textContaining('Overlap'), findsOneWidget);
      expect(find.textContaining('Older'), findsNothing);
      expect(pages, [1, 2, 2, 1]);
    });

    testWidgets('Updates clears cached activity when membership is lost and retries page one', (tester) async {
      final pages = <int>[];
      await openBoard(tester, (_) async => answerConfirmation(), startOnUpdates: true, updates: (req) async {
        pages.add(int.parse(req.url.queryParameters['page']!));
        if (pages.length == 2) return http.Response('{"code":"circle_not_found"}', 404);
        if (pages.length == 3) return feed([]);
        return feed([activity('a', 'prayer_asked', 'Recovery')], size: 1, total: 2);
      });
      await tapKey(tester, 'circle-updates-load-more');
      expect(find.textContaining('Recovery'), findsNothing);
      await tapText(tester, 'Try again');
      expect(find.text('No activity yet in this circle.'), findsOneWidget);
      expect(pages, [1, 2, 1]);
    });

    testWidgets('confirmed answer refreshes Updates and supersedes an older pending page', (tester) async {
      final older = Completer<http.Response>();
      var reads = 0;
      await openBoard(tester, (_) async => answerConfirmation(), mine: true, updates: (_) async {
        if (++reads == 1) return older.future;
        return feed([activity('a', 'prayer_request_answered', 'A safe return')]);
      });
      await tapText(tester, 'Mark answered');
      older.complete(feed([]));
      await tapText(tester, 'Updates');
      expect(find.text('Maria marked “A safe return” answered'), findsOneWidget);
      expect(reads, 2);
    });

    testWidgets('answer waits for confirmation, blocks repeat taps, and updates History', (tester) async {
      final response = Completer<http.Response>();
      final paths = <String>[];
      await openBoard(tester, (req) {
        paths.add(req.url.path);
        return response.future;
      }, mine: true);
      final button = find.text('Mark answered');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button);
      await tester.pump();
      expect(paths, ['/v1/circles/c2/prayers/r1/answer']);
      expect(find.text('A safe trip home'), findsOneWidget);
      expect(find.text('God answered'), findsNothing);
      response.complete(answerConfirmation());
      await settle(tester);
      expect(find.text('A safe trip home'), findsNothing);
      await tapText(tester, 'History');
      expect(find.text('A safe return'), findsOneWidget);
      expect(find.text('God answered'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(button, findsNothing);
      await tapText(tester, 'For me');
      expect(find.text('A safe return'), findsOneWidget);
      expect(button, findsNothing);
    });

    testWidgets('answering the last visible Wall request keeps the next page accessible', (tester) async {
      await openBoard(tester, (_) async => answerConfirmation(), mine: true, hasNextPage: true);
      await tapText(tester, 'Mark answered');
      await tapKey(tester, 'circle-prayers-load-more');
      expect(find.text('Next request'), findsOneWidget);
    });

    testWidgets('an author denial removes the action and keeps the row open', (tester) async {
      await openBoard(tester, (_) async => http.Response(
        '{"message":"Forbidden","code":"circle_prayer_not_author"}', 403,
      ), mine: true);
      await tapText(tester, 'Mark answered');
      expect(find.text('Only the author can mark this request answered.'), findsOneWidget);
      expect(find.text('A safe trip home'), findsOneWidget);
      expect(find.text('Mark answered'), findsNothing);
      expect(find.text('God answered'), findsNothing);
    });

    for (final (status, message) in [
      (401, 'Sign in again to update this prayer request.'),
      (404, 'You can no longer access this prayer request.'),
      (500, 'Could not update this request. Try again.'),
      (0, 'Could not update this request. Try again.'),
    ]) {
      testWidgets('answer failure $status keeps the request open for retry', (tester) async {
        var calls = 0;
        await openBoard(tester, (_) async {
          if (++calls > 1) return answerConfirmation();
          if (status == 0) throw http.ClientException('Offline');
          return http.Response('{"message":"Unavailable"}', status);
        }, mine: true);
        await tapText(tester, 'Mark answered');
        expect(find.text(message), findsOneWidget);
        expect(find.text('A safe trip home'), findsOneWidget);
        await tapText(tester, 'Mark answered');
        expect(calls, 2);
        await tapText(tester, 'History');
        expect(find.text('God answered'), findsOneWidget);
      });
    }

    testWidgets('Pray preserves the count on failure and reloads the confirmed board state', (tester) async {
      var boardState = (prayedCount: 0, prayedByMe: false);
      var calls = 0;
      await openBoard(tester, (req) async {
        expect(req.url.path, '/v1/circles/c2/prayers/r1/pray');
        if (++calls == 1) return http.Response('{"message":"Unavailable"}', 500);
        return http.Response('{"message":{"prayedByMe":true,"prayedCount":12}}', 200);
      }, prayerState: () => boardState);
      expect(find.text('🙏 0'), findsOneWidget);
      await tapText(tester, 'Pray');
      expect(find.text('Could not update this request. Try again.'), findsOneWidget);
      expect(find.text('🙏 0'), findsOneWidget);
      expect(find.text('You prayed'), findsNothing);
      await tapText(tester, 'Pray');
      expect(find.text('🙏 12'), findsOneWidget);
      expect(find.text('You prayed'), findsOneWidget);
      expect(find.text('Pray'), findsNothing);

      boardState = (prayedCount: 17, prayedByMe: true);
      await tapKey(tester, 'circle-detail-back');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Prayers');
      expect(find.text('🙏 17'), findsOneWidget);
      expect(find.text('You prayed'), findsOneWidget);
      expect(find.text('Pray'), findsNothing);
      expect(calls, 2);
    });

    testWidgets('double taps send one POST per action and apply the server state', (tester) async {
      var pending = Completer<http.Response>();
      final paths = <String>[];
      await openBoard(tester, (req) {
        paths.add(req.url.path);
        return pending.future;
      });
      Future<void> doubleTap(Finder control, String result, {void Function()? whilePending}) async {
        await tester.ensureVisible(control);
        await tester.tap(control);
        await tester.tap(control);
        await tester.pump();
        whilePending?.call();
        pending.complete(http.Response('{"message":$result}', 200));
        await settle(tester);
        pending = Completer<http.Response>();
      }
      expect(find.text('Mark answered'), findsNothing);
      await doubleTap(find.text('Pray'), '{"prayedByMe":true,"prayedCount":42}', whilePending: () {
        expect(find.text('🙏 3'), findsOneWidget);
        expect(find.text('You prayed'), findsNothing);
      });
      expect(find.text('🙏 42'), findsOneWidget);
      expect(find.text('You prayed'), findsOneWidget);
      // An initial false confirms an unchanged bookmark even after tapping an outlined bookmark.
      await doubleTap(find.byIcon(Icons.bookmark_border), '{"savedByMe":false}');
      await doubleTap(find.byIcon(Icons.bookmark_border), '{"savedByMe":true}');
      await doubleTap(find.byIcon(Icons.bookmark), '{"savedByMe":false}');
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      expect(paths, ['/v1/circles/c2/prayers/r1/pray', ...List.filled(3, '/v1/circles/c2/prayers/r1/save')]);
    });

    testWidgets('Saved filter keeps a failed unsave and removes a confirmed unsave', (tester) async {
      var calls = 0;
      await openBoard(tester, (_) async {
        calls++;
        if (calls == 2) return http.Response('{"message":"Unavailable"}', 500);
        return http.Response(jsonEncode({'message': {'savedByMe': calls == 1}}), 200);
      });
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      Future<void> tapBookmark(String label) async {
        final control = find.bySemanticsLabel(label);
        await tester.ensureVisible(control);
        await tester.tap(control);
        await settle(tester);
      }
      await tapBookmark('Save request');
      await tapKey(tester, 'circle-prayer-filter-saved');
      await tapBookmark('Remove from saved');
      expect(find.text('A safe trip home'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      await tapBookmark('Remove from saved');
      expect(find.text('A safe trip home'), findsNothing);
      expect(calls, 3);
    });

    testWidgets('own requests offer Save and Mark answered', (tester) async {
      await openBoard(tester, (_) async => http.Response('{"message":{"savedByMe":true}}', 200), mine: true);
      expect(find.text('Pray'), findsNothing);
      expect(find.text('Mark answered'), findsOneWidget);
      await tester.ensureVisible(find.byIcon(Icons.bookmark_border));
      await tester.tap(find.byIcon(Icons.bookmark_border));
      await settle(tester);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
    });

    testWidgets('an own-request 403 corrects the row and explains the restriction', (tester) async {
      await openBoard(tester, (_) async => http.Response('{"code":"circle_prayer_own_request","message":"Own request."}', 403));
      await tapText(tester, 'Pray');
      expect(find.text("You can't pray for your own request. Share it and others will."), findsOneWidget);
      expect(find.text('Pray'), findsNothing);
      expect(find.text('You prayed'), findsNothing);
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    });

    for (final (status, message) in [
      (401, 'Sign in again to update this prayer request.'),
      (403, 'You can no longer access this prayer request.'),
      (404, 'You can no longer access this prayer request.'),
      (500, 'Could not update this request. Try again.'),
      (0, 'Could not update this request. Try again.'),
    ]) {
      testWidgets('Save recovers after error $status', (tester) async {
        var calls = 0;
        await openBoard(tester, (_) async {
          if (++calls == 1) {
            if (status == 0) throw http.ClientException('Offline');
            return http.Response('{"message":"Unavailable"}', status);
          }
          return http.Response('{"message":{"savedByMe":true}}', 200);
        });
        final bookmark = find.byIcon(Icons.bookmark_border);
        await tester.ensureVisible(bookmark);
        await tester.tap(bookmark);
        await settle(tester);
        expect(find.text(message), findsOneWidget);
        expect(bookmark, findsOneWidget);
        await tester.tap(bookmark);
        await settle(tester);
        expect(calls, 2);
        expect(find.byIcon(Icons.bookmark), findsOneWidget);
      });
    }
  });

  group('prayer-board controls, live versus mock', () {
    Future<void> openPrayers(WidgetTester tester, {Services? using}) async {
      await startApp(tester, using: using);
      await tapKey(tester, 'nav-circles');
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Prayers');
    }

    testWidgets('mock mode keeps Pray, Save and every filter', (tester) async {
      await openPrayers(tester);

      expect(find.text('Pray'), findsWidgets, reason: 'the example board can be prayed for');
      expect(find.byIcon(Icons.bookmark_border), findsWidgets, reason: 'and saved');
      expect(find.byKey(const Key('circle-prayer-sort-newest')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-sort-ending-soon')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-filter-saved')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-filter-not-prayed')), findsOneWidget);
    });

    testWidgets('mock Pray and Save still work end to end', (tester) async {
      await openPrayers(tester);

      await tapText(tester, 'Pray');
      expect(find.text('You prayed'), findsOneWidget, reason: 'the mock action still runs');

      // By icon, not by label: "Saved" is the filter chip's text as well as the bookmark's label.
      await tester.tap(find.byIcon(Icons.bookmark_border).first);
      await settle(tester);
      expect(find.byIcon(Icons.bookmark), findsOneWidget, reason: 'and so does saving');
    });

    testWidgets('a repository without action support withholds Pray and Save', (tester) async {
      final circles = _PrayerBoardCircleRepository(board: const ['A safe trip home']);
      await openPrayers(tester, using: _liveLikeServices(circles: circles));

      expect(find.text('A safe trip home'), findsOneWidget, reason: 'the card is still shown');
      expect(find.text('Pray'), findsNothing);
      expect(find.byIcon(Icons.bookmark_border), findsNothing, reason: 'no bookmark to toggle');
      expect(find.byIcon(Icons.bookmark), findsNothing);
    });

    testWidgets('live mode still reports a request the server says you prayed for', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        board: const ['A safe trip home'],
        prayedByMe: true,
      );
      await openPrayers(tester, using: _liveLikeServices(circles: circles));

      expect(
        find.text('You prayed'),
        findsOneWidget,
        reason: 'read-only state is worth showing even where the action is withheld',
      );
      expect(find.text('Pray'), findsNothing);
    });

    testWidgets('live mode hides "Ending soon" and "Not prayed today"', (tester) async {
      final circles = _PrayerBoardCircleRepository(board: const ['A safe trip home']);
      await openPrayers(tester, using: _liveLikeServices(circles: circles));

      expect(
        find.byKey(const Key('circle-prayer-sort-ending-soon')),
        findsNothing,
        reason: 'a live request has no hoursLeft, so the sort would order ties',
      );
      expect(
        find.byKey(const Key('circle-prayer-filter-not-prayed')),
        findsNothing,
        reason: 'a live Circle request has no daily round',
      );
      // Newest and Saved survive: both are meaningful over live data.
      expect(find.byKey(const Key('circle-prayer-sort-newest')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-filter-saved')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-search')), findsOneWidget);
    });

    testWidgets('a failed load hides search and every filter chip', (tester) async {
      final circles = _PrayerBoardCircleRepository(listError: const ServerError('Boom.'));
      await openPrayers(tester, using: _liveLikeServices(circles: circles));

      expect(find.byKey(const Key('circle-prayers-error')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-search')), findsNothing);
      expect(find.byKey(const Key('circle-prayer-sort-newest')), findsNothing);
      expect(find.byKey(const Key('circle-prayer-filter-saved')), findsNothing);
      // Asking for prayer is still a real action: reading failed, posting did not.
      expect(find.byKey(const Key('circle-ask-for-prayer')), findsOneWidget);
    });

    testWidgets('they come back once a retry succeeds', (tester) async {
      final circles = _PrayerBoardCircleRepository(
        board: const ['A safe trip home'],
        listError: const ServerError('Boom.'),
      );
      await openPrayers(tester, using: _liveLikeServices(circles: circles));
      expect(find.byKey(const Key('circle-prayer-search')), findsNothing);

      circles.listError = null;
      await tapText(tester, 'Try again');

      expect(find.byKey(const Key('circle-prayer-search')), findsOneWidget);
      expect(find.byKey(const Key('circle-prayer-sort-newest')), findsOneWidget);
    });

    testWidgets('a mock "Ending soon" sort does not follow you to a live board', (tester) async {
      // Picking the sort in mock mode and then opening a live board must not leave an ordering
      // in force whose chip is no longer there to clear.
      await openPrayers(tester);
      await tapKey(tester, 'circle-prayer-sort-ending-soon');
      expect(find.byKey(const Key('circle-prayer-sort-ending-soon')), findsOneWidget);

      final circles = _PrayerBoardCircleRepository(
        board: const ['Newest request', 'Oldest request'],
      );
      await openPrayers(tester, using: _liveLikeServices(circles: circles));

      expect(find.byKey(const Key('circle-prayer-sort-ending-soon')), findsNothing);
      // Newest is what is actually in force: the board comes back newest first rather than in
      // the all-ties order an hoursLeft sort over nulls would have left.
      expect(
        tester.getTopLeft(find.text('Newest request')).dy,
        lessThan(tester.getTopLeft(find.text('Oldest request')).dy),
      );
    });
  });

  group('mock versus live mode', () {
    testWidgets(
      'a live Circle can have empty Updates and no shared chapter',
      (tester) async {
        await startApp(tester, using: _liveLikeServices());
        await tapKey(tester, 'nav-circles');
        await tapKey(tester, 'circle-c2'); // the viewer is still admin here.

        // This Circle has no activity.
        expect(find.text('No activity yet in this circle.'), findsOneWidget);
        expect(find.text('3×'), findsNothing, reason: 'progress is not tracked for a live Circle');

        // No shared chapter has been selected.
        await tapText(tester, 'Bible');
        expect(find.text('No chapter has been selected yet.'), findsOneWidget);

        // Prayers: the board is live now, so "Ask for prayer" is offered here too. This
        // repository serves an empty page, so the tab reads as empty rather than failing.
        await tapText(tester, 'Prayers');
        expect(
          find.byKey(const Key('circle-ask-for-prayer')),
          findsOneWidget,
          reason: 'POST /circles/:id/prayers is a live endpoint',
        );
        expect(find.text('No prayer requests yet.'), findsOneWidget);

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
