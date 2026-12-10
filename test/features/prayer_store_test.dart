import 'dart:async';

import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/features/prayers/stores/prayer_store.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/shared/scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PrayerStore store;

  setUp(() async {
    store = PrayerStore(MockPrayerRepository(latency: Duration.zero));
    await store.load();
  });

  group('the wall', () {
    test('submitting a Prayer keeps the local audio and canonical profile name in refreshed voices', () async {
      final repository = MockPrayerRepository(latency: Duration.zero);
      final prayers = PrayerStore(repository)
        ..setAccountIdentity('account-7', displayName: 'Jordan Lee');
      await prayers.load();
      final request = prayers.requests.first;

      await prayers.pray(
        request.id,
        const Duration(seconds: 9),
        clip: const RecordedClip(
          length: Duration(seconds: 9),
          path: '/recordings/response.wav',
        ),
      );

      final submitted = prayers.requestById(request.id).voices.last;
      expect(submitted.personId, 'account-7');
      expect(submitted.displayName, 'Jordan Lee');
      expect(submitted.localPath, '/recordings/response.wav');
    });

    test('Wall ordering uses creation time and ID across refresh and additional pages', () async {
      final repository = _UnorderedPagedWallRepository();
      final orderedStore = PrayerStore(repository);
      await orderedStore.load();

      expect(orderedStore.requests.map((request) => request.id), [
        'newest',
        'same-time-z',
      ]);
      await orderedStore.loadMore();
      expect(orderedStore.requests.map((request) => request.id), [
        'newest',
        'same-time-z',
        'same-time-a',
        'oldest',
      ]);

      await orderedStore.refreshWall();
      expect(orderedStore.requests.map((request) => request.id), [
        'newest',
        'same-time-z',
      ]);
    });

    test(
      'a failed wall page can be retried without losing earlier pages',
      () async {
        final repository = _RetryPagedWallRepository();
        final orderedStore = PrayerStore(repository);
        await orderedStore.load();

        expect(orderedStore.requests, hasLength(50));
        await orderedStore.loadMore();
        expect(orderedStore.requests, hasLength(50));
        expect(orderedStore.wallError, isNotNull);

        await orderedStore.retryWallLoad();

        expect(orderedStore.requests, hasLength(100));
        expect(orderedStore.wallError, isNull);
        expect(repository.requestedPages, [1, 2, 2]);
        expect(orderedStore.requests.first.id, 'request-99');
        expect(orderedStore.requests.last.id, 'request-0');
      },
    );

    test('all prayer-response pages load once, preserve order and remove duplicate IDs', () async {
      final repository = _PagedPrayerResponsesRepository();
      final prayers = PrayerStore(repository);
      await prayers.load();

      final page = await prayers.fetchAllPrayerResponses(
        requestId: 'request-1',
        roundId: 'round-1',
        expectedTotal: 125,
      );
      final cached = await prayers.fetchAllPrayerResponses(
        requestId: 'request-1',
        roundId: 'round-1',
        expectedTotal: 125,
      );

      expect(repository.responsePageCalls, 3);
      expect(page.total, 125);
      expect(page.items, hasLength(125));
      expect(page.items.map((voice) => voice.personId).toSet(), hasLength(125));
      expect(page.items.first.displayName, 'Contributor 0');
      expect(page.items.last.personId, 'response-124');
      expect(cached.items, hasLength(125));
      expect(repository.responsePageCalls, 3);
    });

    test(
      'recordings across multiple requests are independently complete',
      () async {
        final repository = _ResponsesAcrossRequestsRepository();
        final prayers = PrayerStore(repository);
        await prayers.load();

        final pages = <PrayerVoicePage>[];
        for (var request = 0; request < 5; request++) {
          pages.add(
            await prayers.fetchAllPrayerResponses(
              requestId: 'request-$request',
              roundId: 'round-$request',
              expectedTotal: 5,
            ),
          );
        }

        expect(pages.fold<int>(0, (sum, page) => sum + page.items.length), 25);
        expect(pages.every((page) => page.total == 5), isTrue);
        expect(repository.requestedRequests.toSet(), {
          'request-0',
          'request-1',
          'request-2',
          'request-3',
          'request-4',
        });
        expect(repository.responsePageCalls, 5);
      },
    );

    test(
      'Your Requests uses creation time and ID for newest-first ordering',
      () async {
        final orderedStore = PrayerStore(_UnorderedMineRepository());
        await orderedStore.load();

        expect(orderedStore.myRequests.map((request) => request.id), [
          'mine-newest',
          'mine-same-time-z',
          'mine-same-time-a',
          'mine-oldest',
        ]);
      },
    );

    test('opening For me refreshes only the current requests', () async {
      final repository = _AccountScopedPrayerRepository()..account = 'initial';
      final prayers = PrayerStore(repository, refreshOnTabChange: true);
      await prayers.load();
      repository.account = 'updated';
      prayers.showTab(PrayerTab.mine);
      await Future<void>.delayed(Duration.zero);
      expect(prayers.myRequests.single.id, 'mine-updated');
      expect(prayers.requests.single.id, 'wall-initial');
      expect(prayers.history.single.id, 'history-initial');
    });

    test(
      'account changes clear cached Prayer data before the next load',
      () async {
        final repository = _AccountScopedPrayerRepository()
          ..account = 'account-a';
        final accountStore = PrayerStore(repository);
        accountStore.setAccountIdentity('account-a');
        await accountStore.load();
        accountStore.openMyRequest('mine-account-a');

        expect(accountStore.requests.single.id, 'wall-account-a');
        expect(accountStore.myRequests.single.id, 'mine-account-a');
        expect(accountStore.history.single.id, 'history-account-a');
        expect(accountStore.newPrayerCount, 1);
        expect(accountStore.openCount, 1);

        repository
          ..account = 'account-b'
          ..failHistory = true;
        accountStore.setAccountIdentity('account-b');

        expect(accountStore.isLoaded, isFalse);
        expect(accountStore.requests, isEmpty);
        expect(accountStore.myRequests, isEmpty);
        expect(accountStore.history, isEmpty);
        expect(accountStore.categories, isEmpty);
        expect(accountStore.wallTotal, 0);
        expect(accountStore.openCount, 0);
        expect(accountStore.newPrayerCount, 0);
        expect(accountStore.openRequestId, isNull);

        await accountStore.load(force: true);

        expect(accountStore.requests.single.id, 'wall-account-b');
        expect(accountStore.myRequests.single.id, 'mine-account-b');
        expect(accountStore.history, isEmpty);
        expect(
          accountStore.historyError,
          contains('Could not load prayer history'),
        );
        expect(
          accountStore.requests.any(
            (request) => request.id.contains('account-a'),
          ),
          isFalse,
        );
        expect(
          accountStore.myRequests.any(
            (request) => request.id.contains('account-a'),
          ),
          isFalse,
        );
      },
    );

    test('same-account session refresh keeps its cached Prayer data', () async {
      final repository = _AccountScopedPrayerRepository()
        ..account = 'account-a';
      final accountStore = PrayerStore(repository);
      accountStore.setAccountIdentity('account-a');
      await accountStore.load();
      accountStore.openMyRequest('mine-account-a');

      accountStore.setAccountIdentity('account-a');

      expect(accountStore.isLoaded, isTrue);
      expect(accountStore.requests.single.id, 'wall-account-a');
      expect(accountStore.myRequests.single.id, 'mine-account-a');
      expect(accountStore.history.single.id, 'history-account-a');
      expect(accountStore.newPrayerCount, 1);
      expect(accountStore.openRequestId, 'mine-account-a');
    });

    test('a previous account load cannot repopulate caches after switching accounts', () async {
      final repository = _AccountScopedPrayerRepository()
        ..account = 'account-a'
        ..wallGate = Completer<void>()
        ..wallStarted = Completer<void>();
      final accountStore = PrayerStore(repository);
      accountStore.setAccountIdentity('account-a');
      final pendingLoad = accountStore.load();
      await repository.wallStarted!.future;

      repository.account = 'account-b';
      accountStore.setAccountIdentity('account-b');
      await accountStore.load(force: true);
      expect(accountStore.requests, isEmpty);
      expect(accountStore.history, isEmpty);
      expect(accountStore.isLoaded, isFalse);

      repository.wallGate!.complete();
      await pendingLoad;

      expect(accountStore.requests.single.id, 'wall-account-b');
      expect(accountStore.myRequests.single.id, 'mine-account-b');
      expect(accountStore.history.single.id, 'history-account-b');
      expect(
        accountStore.requests.any(
          (request) => request.id.contains('account-a'),
        ),
        isFalse,
      );
    });

    test('4 of the 5 requests are open; "Father in surgery tomorrow" is full at 100', () {
      expect(store.requests, hasLength(5));
      expect(store.openCount, 4);
      final full = store.requestById('r3');
      expect(full.isFull, isTrue);
      expect(store.prayedCount(full), 100);
      expect(store.prayableCount, 4);
    });

    test('praying for a request marks it and adds you once', () async {
      await store.pray('r1', const Duration(seconds: 12));
      await store.pray('r1', const Duration(seconds: 12));
      expect(store.hasPrayed('r1'), isTrue);
      expect(store.prayedCount(store.requestById('r1')), 24);
      expect(store.prayableCount, 3);
    });

    test(
      'prayer guard allows the next round and blocks duplicates in both rounds',
      () async {
        final repository = _RoundAwarePrayerRepository();
        final roundStore = PrayerStore(repository);
        await roundStore.load();

        await roundStore.pray('same-request', const Duration(seconds: 12));
        expect(roundStore.hasPrayed('same-request'), isTrue);
        await roundStore.pray('same-request', const Duration(seconds: 12));
        expect(repository.submissions, 1);

        await roundStore.prayAgain(
          'same-request',
          authorName: 'You',
          place: 'Davao',
        );
        expect(roundStore.requestById('same-request').round, 2);
        expect(roundStore.hasPrayed('same-request'), isFalse);

        await roundStore.pray('same-request', const Duration(seconds: 12));
        expect(roundStore.hasPrayed('same-request'), isTrue);
        await roundStore.pray('same-request', const Duration(seconds: 12));
        expect(repository.submissions, 2);
      },
    );

    test('prayer guards for different requests remain independent', () async {
      await store.pray('r1', const Duration(seconds: 12));

      expect(store.hasPrayed('r1'), isTrue);
      expect(store.hasPrayed('r2'), isFalse);
      await store.pray('r2', const Duration(seconds: 12));
      expect(store.hasPrayed('r2'), isTrue);
    });

    test('prayer guards are account-specific and failed retries preserve other accounts', () async {
      final repository = _RoundAwarePrayerRepository();
      final accountStore = PrayerStore(repository);
      await accountStore.load();

      accountStore.setAccountIdentity('account-a');
      await accountStore.load(force: true);
      await accountStore.pray('same-request', const Duration(seconds: 12));
      expect(accountStore.hasPrayed('same-request'), isTrue);

      accountStore.setAccountIdentity('account-b');
      await accountStore.load(force: true);
      expect(accountStore.hasPrayed('same-request'), isFalse);
      repository.failNextSubmission = true;
      await expectLater(
        accountStore.pray('same-request', const Duration(seconds: 12)),
        throwsStateError,
      );
      expect(accountStore.hasPrayed('same-request'), isFalse);

      accountStore.setAccountIdentity('account-a');
      await accountStore.load(force: true);
      expect(accountStore.hasPrayed('same-request'), isTrue);
      accountStore.setAccountIdentity('account-b');
      await accountStore.load(force: true);
      await accountStore.pray('same-request', const Duration(seconds: 12));
      expect(accountStore.hasPrayed('same-request'), isTrue);
      await accountStore.pray('same-request', const Duration(seconds: 12));

      expect(repository.submissions, 2);
      accountStore.setAccountIdentity('account-a');
      await accountStore.load(force: true);
      expect(accountStore.hasPrayed('same-request'), isTrue);
    });

    test(
      'round number safely guards when stable round IDs are missing',
      () async {
        final repository = _RoundAwarePrayerRepository(includeRoundIds: false);
        final roundStore = PrayerStore(repository);
        await roundStore.load();

        await roundStore.pray('same-request', const Duration(seconds: 12));
        await roundStore.pray('same-request', const Duration(seconds: 12));

        expect(roundStore.hasPrayed('same-request'), isTrue);
        expect(repository.submissions, 1);
      },
    );

    test('guard survives round ID disappearing after submission', () async {
      final repository = _RoundAwarePrayerRepository()
        ..dropRoundIdAfterSubmission = true;
      final roundStore = PrayerStore(repository);
      await roundStore.load();

      await roundStore.pray('same-request', const Duration(seconds: 12));
      expect(roundStore.requestById('same-request').roundId, isNull);
      expect(roundStore.hasPrayed('same-request'), isTrue);
      await roundStore.pray('same-request', const Duration(seconds: 12));

      expect(repository.submissions, 1);
    });

    test(
      'failed prayer submission clears only that round guard for retry',
      () async {
        final repository = _RoundAwarePrayerRepository()
          ..failNextSubmission = true;
        final retryStore = PrayerStore(repository);
        await retryStore.load();

        await expectLater(
          retryStore.pray('same-request', const Duration(seconds: 12)),
          throwsStateError,
        );
        expect(retryStore.hasPrayed('same-request'), isFalse);

        await retryStore.pray('same-request', const Duration(seconds: 12));
        expect(retryStore.hasPrayed('same-request'), isTrue);
        expect(repository.submissions, 1);
      },
    );

    test('you cannot pray for a full request', () async {
      await store.pray('r3', const Duration(seconds: 12));
      expect(store.hasPrayed('r3'), isFalse);
      expect(store.prayedCount(store.requestById('r3')), 100);
    });

    test(
      'requests are voice or written, and reposted ones show their round',
      () {
        expect(store.requestById('r1').kind, RequestKind.voice);
        expect(store.requestById('r2').kind, RequestKind.text);
        expect(store.requestById('r1').round, 1);
        expect(store.requestById('r1').voices.first.personId, 'p0');
      },
    );

    test(
      'search, category, prayer count and ending-soon filters narrow the wall',
      () async {
        await store.updateFilters(const PrayerWallFilters(search: 'surgery'));
        expect(store.requests.map((request) => request.id), ['r3']);

        await store.updateFilters(const PrayerWallFilters(category: 'Health'));
        expect(store.requests.map((request) => request.id), ['r1', 'r3']);

        await store.updateFilters(
          const PrayerWallFilters(minimumPrayerCount: 50),
        );
        expect(store.requests.map((request) => request.id), ['r3', 'r4']);

        await store.updateFilters(
          const PrayerWallFilters(sort: PrayerWallSort.endingSoon),
        );
        expect(store.requests.first.id, 'r4');
      },
    );

    test('saved and not-prayed-today filters follow account state', () async {
      await store.setSaved('r1', true);
      await store.updateFilters(const PrayerWallFilters(savedOnly: true));
      expect(store.requests.map((request) => request.id), ['r1']);

      await store.updateFilters(const PrayerWallFilters());
      await store.pray('r1', const Duration(seconds: 12));
      await store.updateFilters(const PrayerWallFilters(notPrayedToday: true));
      expect(
        store.requests.map((request) => request.id),
        isNot(contains('r1')),
      );
    });
  });

  group('your requests', () {
    test('3 open requests with 4 new prayers; new ones first, then most hours left', () {
      expect(store.myRequests.map((m) => m.id), ['m1', 'm2', 'm3']);
      expect(store.newPrayerCount, 4);
      expect(store.canPost, isFalse);
    });

    test('an incoming reply appears while the requester stays on the detail screen', () async {
      final repository = _IncomingReplyRepository();
      final requester = PrayerStore(repository);
      await requester.load();
      requester.openMyRequest('request');
      repository.hasReply = true;
      await requester.checkForReplies();
      expect(requester.openRequestId, 'request');
      expect(
        requester.myRequestById('request').voices.single.name,
        'Test Partner',
      );
      requester.heardPrayer('request', 0);
      await requester.checkForReplies();
      expect(requester.newPrayerCount, 0);
      expect(requester.myRequestById('request').prayedCount, 1);
    });

    test('hearing a specific new prayer lowers the count only once', () {
      store.heardPrayer('m1', 0);
      expect(store.myRequestById('m1').newCount, 2);
      store.heardPrayer('m1', 0);
      expect(store.myRequestById('m1').newCount, 2);
      store.heardPrayer('m1', 5);
      expect(store.myRequestById('m1').newCount, 2);
      expect(store.newPrayerCount, 3);
    });

    test('"Play new prayers" selects only currently available recordings', () {
      expect(store.newVoices(store.myRequestById('m1')), hasLength(3));
      store.heardPrayer('m1', 0);
      store.heardPrayer('m1', 1);
      store.heardPrayer('m1', 2);
      expect(store.myRequestById('m1').newCount, 0);
      expect(store.myRequestById('m3').newCount, 1);
      expect(store.newPrayerCount, 1);
      store.heardPrayer('m3', 0);
      expect(store.newPrayerCount, 0);
    });

    test('God answered removes the request from Wall and For me, then retains its History round', () async {
      final answeredStore = PrayerStore(_OwnedWallRepository());
      await answeredStore.load();
      expect(answeredStore.findRequestById('m1'), isNotNull);
      expect(answeredStore.wallTotal, 6);

      await answeredStore.markAnswered('m1');

      expect(answeredStore.findRequestById('m1'), isNull);
      expect(answeredStore.wallTotal, 5);
      expect(answeredStore.openCount, 4);
      expect(answeredStore.prayableCount, 4);
      expect(
        answeredStore.myRequests.map((request) => request.id),
        isNot(contains('m1')),
      );
      expect(answeredStore.myRequests, hasLength(2));
      expect(answeredStore.canPost, isTrue);
      final entry = answeredStore.historyById('m1');
      expect(entry.answered, isTrue);
      expect(entry.rounds.single.status, PrayerRoundStatus.answered);
    });

    test(
      'failed Mark as Answered preserves the Wall request and allows retry',
      () async {
        final repository = _OwnedWallRepository()..failMarkAnswered = true;
        final retryStore = PrayerStore(repository);
        await retryStore.load();

        await expectLater(retryStore.markAnswered('m1'), throwsStateError);

        expect(retryStore.findRequestById('m1'), isNotNull);
        expect(retryStore.wallTotal, 6);
        expect(
          retryStore.myRequests.map((request) => request.id),
          contains('m1'),
        );
        expect(retryStore.history.any((entry) => entry.id == 'm1'), isFalse);

        repository.failMarkAnswered = false;
        await retryStore.markAnswered('m1');
        expect(retryStore.findRequestById('m1'), isNull);
        expect(retryStore.historyById('m1').answered, isTrue);
      },
    );

    test('cancelling against the plain mock repository removes the request from your list', () async {
      expect(store.myRequests.map((r) => r.id), contains('m1'));

      await store.cancelRequest('m1');

      expect(store.myRequests.map((r) => r.id), isNot(contains('m1')));
    });

    test('a cancelled request does not come back from the plain mock repository on refresh', () async {
      expect(store.myRequests.map((r) => r.id), contains('m1'));

      await store.cancelRequest('m1');
      await store.load(force: true);

      expect(store.myRequests.map((r) => r.id), isNot(contains('m1')));
    });

    test('cancelling through the plain mock repository updates its own state, not just the store copy', () async {
      final repository = MockPrayerRepository(latency: Duration.zero);
      final before = await repository.fetchMyRequests();
      expect(before.map((r) => r.id), contains('m1'));

      await repository.cancelRequest('m1');

      final after = await repository.fetchMyRequests();
      expect(after.map((r) => r.id), isNot(contains('m1')));
    });

    test('cancelling a created request removes it from the mock Wall on refetch', () async {
      final repository = MockPrayerRepository(latency: Duration.zero);
      final created = await repository.postRequest(
        title: 'Test request',
        kind: RequestKind.text,
        anonymous: true,
        authorName: 'Tester',
        place: 'Nowhere',
        text: 'Please pray for this.',
      );
      expect(
        (await repository.fetchOpenRequests()).map((r) => r.id),
        contains(created.id),
      );

      await repository.cancelRequest(created.id);

      expect(
        (await repository.fetchOpenRequests()).map((r) => r.id),
        isNot(contains(created.id)),
      );
    });

    test('cancelling removes the request from Wall and For me, then retains its History round as cancelled', () async {
      final cancelledStore = PrayerStore(_OwnedWallRepository());
      await cancelledStore.load();
      expect(cancelledStore.findRequestById('m1'), isNotNull);
      expect(cancelledStore.wallTotal, 6);

      await cancelledStore.cancelRequest('m1');

      expect(cancelledStore.findRequestById('m1'), isNull);
      expect(cancelledStore.wallTotal, 5);
      expect(
        cancelledStore.myRequests.map((request) => request.id),
        isNot(contains('m1')),
      );
      expect(cancelledStore.canPost, isTrue);
      final entry = cancelledStore.historyById('m1');
      expect(entry.answered, isFalse);
      expect(entry.rounds.single.status, PrayerRoundStatus.cancelled);
      expect(entry.canPrayAgain, isFalse);
    });

    test(
      'failed cancellation preserves the Wall request and allows retry',
      () async {
        final repository = _OwnedWallRepository()..failCancelRequest = true;
        final retryStore = PrayerStore(repository);
        await retryStore.load();

        await expectLater(retryStore.cancelRequest('m1'), throwsStateError);

        expect(retryStore.findRequestById('m1'), isNotNull);
        expect(retryStore.wallTotal, 6);
        expect(
          retryStore.myRequests.map((request) => request.id),
          contains('m1'),
        );
        expect(retryStore.history.any((entry) => entry.id == 'm1'), isFalse);

        repository.failCancelRequest = false;
        await retryStore.cancelRequest('m1');
        expect(retryStore.findRequestById('m1'), isNull);
        expect(retryStore.historyById('m1').rounds.single.status, PrayerRoundStatus.cancelled);
      },
    );

    test('cancelling the request you are viewing moves you to History, not a stale detail page', () async {
      final cancelledStore = PrayerStore(_OwnedWallRepository());
      await cancelledStore.load();
      cancelledStore.openMyRequest('m1');
      expect(cancelledStore.openRequestId, 'm1');

      await cancelledStore.cancelRequest('m1');

      expect(cancelledStore.openRequestId, isNull);
      expect(cancelledStore.tab, PrayerTab.history);
    });

    test(
      'opening a request shows its page until you go back or switch tabs',
      () {
        store.openMyRequest('m2');
        expect(store.tab, PrayerTab.mine);
        expect(store.openRequestId, 'm2');
        store.showTab(PrayerTab.history);
        expect(store.openRequestId, isNull);
      },
    );

    test('with 2 open you can post; a written request goes on the wall and into your list', () async {
      final two = PrayerStore(
        MockPrayerRepository(latency: Duration.zero, myRequestCount: 2),
      );
      await two.load();
      two.showTab(PrayerTab.mine);
      expect(two.canPost, isTrue);
      await two.postRequest(
        title: 'Healing for my mother',
        kind: RequestKind.text,
        text: 'She has surgery on Monday.',
        anonymous: true,
        authorName: 'Joel D.',
        place: 'Davao, Philippines',
      );
      final wall = two.requests.first;
      expect(wall.title, 'Healing for my mother');
      expect(wall.kind, RequestKind.text);
      expect(wall.transcript, 'She has surgery on Monday.');
      expect(wall.author, 'Anonymous');
      expect(wall.hoursLeft, 24);
      expect(wall.prayedCount, 0);
      expect(two.myRequests.first.title, 'Healing for my mother');
      await two.refreshWall();
      expect(two.requests.first.id, wall.id);
      expect(two.requests.first.title, 'Healing for my mother');
      expect(two.myRequests.first.title, 'Healing for my mother');
      expect(two.canPost, isFalse);
      expect(two.tab, PrayerTab.wall);
    });

    test('you cannot pray on your own posted request', () async {
      final two = PrayerStore(
        MockPrayerRepository(latency: Duration.zero, myRequestCount: 2),
      );
      await two.load();
      await two.postRequest(
        title: 'Healing for my mother',
        kind: RequestKind.text,
        text: 'She has surgery on Monday.',
        anonymous: true,
        authorName: 'Joel D.',
        place: 'Davao, Philippines',
      );
      final own = two.requests.first;
      expect(own.isMine, isTrue);

      await two.pray(own.id, const Duration(seconds: 12));

      expect(two.hasPrayed(own.id), isFalse);
      expect(two.prayedCount(two.requestById(own.id)), 0);
    });

    test('a request that is not anonymous shows your name', () async {
      final two = PrayerStore(
        MockPrayerRepository(latency: Duration.zero, myRequestCount: 2),
      );
      await two.load();
      await two.postRequest(
        title: 'New job',
        kind: RequestKind.voice,
        length: const Duration(seconds: 20),
        anonymous: false,
        authorName: 'Joel D.',
        place: 'Davao, Philippines',
      );
      expect(two.requests.first.author, 'Joel D.');
      expect(two.requests.first.requestSeconds, 20);
    });
  });

  group('history', () {
    test('keeps 3 past requests: still praying or God answered', () {
      expect(store.history, hasLength(3));
      final first = store.history.first;
      expect(first.title, 'Pray for Billy to get married');
      expect(first.answered, isFalse);
      expect(first.round, 3);
      expect(first.people, 214);
    });

    test('Pray Again reuses the original title and posts the next round once a day', () async {
      await store.prayAgain('h1', authorName: 'You', place: 'Davao');
      final entry = store.historyById('h1');
      expect(entry.title, 'Pray for Billy to get married');
      expect(entry.round, 4);
      expect(entry.postedToday, isTrue);
      expect(entry.lastPosted, 'Today');
      expect(entry.canPrayAgain, isFalse);
      final wall = store.requests.first;
      expect(wall.title, 'Pray for Billy to get married');
      expect(wall.round, 4);
      expect(wall.author, 'You');
      expect(wall.hoursLeft, 24);
    });

    test('God answered on a past request', () async {
      await store.markAnswered('h1');
      expect(store.historyById('h1').answered, isTrue);
    });

    test('History loading errors are isolated and can be retried', () async {
      final failing = _RetryableHistoryRepository()..fail = true;
      final withHistoryError = PrayerStore(failing);

      await withHistoryError.load();

      expect(withHistoryError.error, isNull);
      expect(
        withHistoryError.historyError,
        contains('Could not load prayer history'),
      );
      expect(withHistoryError.historyLoading, isFalse);
      failing.fail = false;
      await withHistoryError.refreshHistory();
      expect(withHistoryError.historyError, isNull);
      expect(withHistoryError.history, isEmpty);
    });

    test(
      'History appends pages and exposes whether more entries remain',
      () async {
        final paged = PrayerStore(_PagedHistoryRepository());
        await paged.load();

        expect(paged.history.map((entry) => entry.id), ['history-1']);
        expect(paged.hasMoreHistory, isTrue);

        await paged.loadMoreHistory();

        expect(paged.history.map((entry) => entry.id), [
          'history-1',
          'history-2',
        ]);
        expect(paged.hasMoreHistory, isFalse);
      },
    );

    test('History hides active rounds but keeps completed rounds from the same request', () async {
      final separated = PrayerStore(_ActiveAndCompletedHistoryRepository());
      await separated.load();

      expect(separated.history.map((entry) => entry.id), ['mixed-rounds']);
      expect(
        separated.history.single.rounds.map((round) => round.roundNumber),
        [1],
      );
      expect(
        separated.history.single.rounds.single.status,
        PrayerRoundStatus.expired,
      );
      expect(separated.history.single.hasActiveRound, isTrue);
      expect(separated.history.single.canPrayAgain, isFalse);
      expect(
        separated.historyById('active-only').rounds.single.status,
        PrayerRoundStatus.active,
      );
      expect(separated.historyById('mixed-rounds').rounds, hasLength(2));
    });

    test(
      'History preserves distinct backend people across multiple rounds',
      () async {
        final historyStore = PrayerStore(_DistinctResponderHistoryRepository());
        await historyStore.load();

        final entry = historyStore.history.single;
        expect(entry.rounds.map((round) => round.roundNumber), [1, 2]);
        expect(entry.rounds.map((round) => round.prayerCount), [2, 2]);
        expect(entry.people, 3);
        expect(entry.prayerIds, ['responder-a', 'responder-b', 'responder-c']);
      },
    );
  });

  group('love gifts', () {
    test('thank everyone who prayed, in every round', () {
      final mine = store.giftTarget('m1');
      expect(mine.people, 23);
      expect(mine.rounds, 1);
      expect(mine.title, 'Healing for my 6-year-old daughter');
      expect(store.giftTarget('h2').people, 38);
      expect(store.giftTarget('h1').rounds, 3);
    });

    test('marking a request thanked', () {
      store.markGifted('m1');
      store.markGifted('h2');
      expect(store.myRequestById('m1').gifted, isTrue);
      expect(store.historyById('h2').gifted, isTrue);
    });
  });
}

class _RoundAwarePrayerRepository extends MockPrayerRepository {
  _RoundAwarePrayerRepository({this.includeRoundIds = true})
    : super(latency: Duration.zero);

  final bool includeRoundIds;
  bool dropRoundIdAfterSubmission = false;
  late PrayerRequest _request = _requestForRound(1);
  int submissions = 0;
  bool failNextSubmission = false;

  PrayerRequest _requestForRound(
    int round, {
    bool prayedToday = false,
    bool? includeRoundId,
  }) => PrayerRequest(
    id: 'same-request',
    title: 'A request across rounds',
    author: 'Requester',
    place: 'Davao',
    hoursLeft: PrayerRequest.openHours,
    prayedCount: 0,
    transcript: 'Please pray for this request.',
    voices: const [],
    requestSeconds: 12,
    round: round,
    roundId: (includeRoundId ?? includeRoundIds) ? 'round-$round' : null,
    prayedToday: prayedToday,
  );

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async =>
      PrayerWallPage(
        items: [_request],
        categories: const [],
        total: 1,
        page: filters.page,
        pageSize: 50,
      );

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: const [
      HistoryEntry(
        id: 'same-request',
        title: 'A request across rounds',
        answered: false,
        round: 1,
        people: 0,
        since: 'Dec 1',
        lastPosted: 'Dec 1',
        prayerIds: [],
      ),
    ],
    total: 1,
    page: page,
    pageSize: pageSize,
  );

  @override
  Future<List<MyRequest>> fetchMyRequests() async => const [];

  @override
  Future<void> sendPrayer(
    String requestId,
    Duration length, {
    String? roundId,
    RecordedClip? clip,
    String? responderId,
    String? responderName,
  }) async {
    if (failNextSubmission) {
      failNextSubmission = false;
      throw StateError('Prayer submission failed');
    }
    submissions++;
    _request = _requestForRound(
      _request.round,
      includeRoundId: !dropRoundIdAfterSubmission,
    );
  }

  @override
  Future<PrayerRequest> prayAgain(
    String historyId, {
    required int round,
    required String authorName,
    required String place,
  }) async {
    _request = _requestForRound(round);
    return _request;
  }
}

class _OwnedWallRepository extends MockPrayerRepository {
  _OwnedWallRepository() : super(latency: Duration.zero);

  bool failMarkAnswered = false;
  bool failCancelRequest = false;

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final page = await super.fetchWall(filters);
    final ownedRequest = PrayerRequest(
      id: 'm1',
      title: 'Healing for my 6-year-old daughter',
      author: 'Anonymous',
      place: 'Davao, Philippines',
      hoursLeft: 18,
      prayedCount: 23,
      transcript: 'Please pray for my daughter.',
      voices: const [],
      requestSeconds: 20,
      isMine: true,
    );
    return PrayerWallPage(
      items: [ownedRequest, ...page.items],
      categories: page.categories,
      total: page.total + 1,
      page: page.page,
      pageSize: page.pageSize,
    );
  }

  @override
  Future<void> markAnswered(String requestId) async {
    if (failMarkAnswered) throw StateError('Could not mark request answered');
  }

  @override
  Future<void> cancelRequest(String requestId) async {
    if (failCancelRequest) throw StateError('Could not cancel request');
  }
}

class _IncomingReplyRepository extends MockPrayerRepository {
  _IncomingReplyRepository() : super(latency: Duration.zero);
  bool hasReply = false;

  @override
  Future<List<MyRequest>> fetchMyRequests() async => [
    MyRequest(
      id: 'request',
      kind: RequestKind.text,
      title: 'Request',
      anonymous: false,
      prayedCount: hasReply ? 1 : 0,
      newCount: hasReply ? 1 : 0,
      hoursLeft: 20,
      voices: [
        if (hasReply)
          const VoicePrayer(
            personId: 'reply',
            seconds: 3,
            transcript: '',
            name: 'Test Partner',
          ),
      ],
      artwork: Scene.lake,
    ),
  ];
}

class _PagedPrayerResponsesRepository extends MockPrayerRepository {
  _PagedPrayerResponsesRepository() : super(latency: Duration.zero);

  int responsePageCalls = 0;

  static final _voices = [
    for (var i = 0; i < 125; i++)
      VoicePrayer(
        personId: 'response-$i',
        name: 'Contributor $i',
        seconds: 12,
        transcript: '',
        createdAt: DateTime.utc(2026, 12, 6).add(Duration(seconds: i)),
        audioUrl: 'https://audio.example/response-$i.wav',
        requiresAuthentication: false,
      ),
  ];

  @override
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  }) async {
    responsePageCalls++;
    final start = (page - 1) * pageSize;
    final items = page == 1
        ? _voices.take(pageSize).toList()
        : [_voices[start - 1], ..._voices.skip(start).take(pageSize - 1)];
    return PrayerVoicePage(
      items: items,
      total: _voices.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _ResponsesAcrossRequestsRepository extends MockPrayerRepository {
  _ResponsesAcrossRequestsRepository() : super(latency: Duration.zero);

  final requestedRequests = <String>[];
  int responsePageCalls = 0;

  @override
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  }) async {
    requestedRequests.add(requestId);
    responsePageCalls++;
    final items = [
      for (var index = 0; index < 5; index++)
        VoicePrayer(
          personId: '$requestId-response-$index',
          name: '$requestId contributor $index',
          seconds: 8,
          transcript: '',
        ),
    ];
    return PrayerVoicePage(
      items: items.skip((page - 1) * pageSize).take(pageSize).toList(),
      total: items.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _RetryPagedWallRepository extends MockPrayerRepository {
  _RetryPagedWallRepository() : super(latency: Duration.zero);

  final requestedPages = <int>[];
  bool failPageTwo = true;

  static final _items = [
    for (var i = 99; i >= 0; i--)
      PrayerRequest(
        id: 'request-$i',
        title: 'Request $i',
        author: 'Requester',
        place: 'Davao',
        hoursLeft: 18,
        prayedCount: 0,
        transcript: 'Please pray.',
        voices: const [],
        requestSeconds: 0,
        kind: RequestKind.text,
        createdAt: DateTime.utc(2026, 12, 1).add(Duration(minutes: i)),
      ),
  ];

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    requestedPages.add(filters.page);
    if (filters.page == 2 && failPageTwo) {
      failPageTwo = false;
      throw StateError('Temporary page failure');
    }
    final start = (filters.page - 1) * 50;
    return PrayerWallPage(
      items: _items.skip(start).take(50).toList(),
      categories: const [],
      total: _items.length,
      page: filters.page,
      pageSize: 50,
    );
  }
}

class _UnorderedPagedWallRepository extends MockPrayerRepository {
  _UnorderedPagedWallRepository() : super(latency: Duration.zero);

  static final _createdAt = DateTime.utc(2026, 12, 6);
  static final _items = [
    _request('oldest', _createdAt),
    _request('same-time-a', _createdAt.add(const Duration(hours: 1))),
    _request('same-time-z', _createdAt.add(const Duration(hours: 1))),
    _request('newest', _createdAt.add(const Duration(hours: 2))),
  ];

  static PrayerRequest _request(String id, DateTime createdAt) => PrayerRequest(
    id: id,
    title: id,
    author: 'Requester',
    place: 'Davao',
    hoursLeft: 18,
    prayedCount: 0,
    transcript: 'Please pray.',
    voices: const [],
    requestSeconds: 0,
    createdAt: createdAt,
  );

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final items = filters.page == 1
        ? [_items[2], _items[3]]
        : [_items[0], _items[1]];
    return PrayerWallPage(
      items: items,
      categories: const [],
      total: _items.length,
      page: filters.page,
      pageSize: 2,
    );
  }
}

class _UnorderedMineRepository extends MockPrayerRepository {
  _UnorderedMineRepository() : super(latency: Duration.zero);

  static final _createdAt = DateTime.utc(2026, 12, 6);

  static MyRequest _request(String id, DateTime createdAt) => MyRequest(
    id: id,
    kind: RequestKind.text,
    title: id,
    anonymous: false,
    prayedCount: 0,
    newCount: 0,
    hoursLeft: 20,
    voices: const [],
    artwork: Scene.lake,
    createdAt: createdAt,
  );

  @override
  Future<List<MyRequest>> fetchMyRequests() async => [
    _request('mine-oldest', _createdAt),
    _request('mine-same-time-a', _createdAt.add(const Duration(hours: 1))),
    _request('mine-same-time-z', _createdAt.add(const Duration(hours: 1))),
    _request('mine-newest', _createdAt.add(const Duration(hours: 2))),
  ];
}

class _RetryableHistoryRepository extends MockPrayerRepository {
  _RetryableHistoryRepository() : super(latency: Duration.zero);

  bool fail = false;

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async {
    if (fail) throw StateError('History request failed');
    return PrayerHistoryPage(
      items: const [],
      total: 0,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _PagedHistoryRepository extends MockPrayerRepository {
  _PagedHistoryRepository() : super(latency: Duration.zero);

  static const _entries = [
    HistoryEntry(
      id: 'history-1',
      title: 'First history request',
      answered: false,
      round: 1,
      people: 1,
      since: 'Dec 1',
      lastPosted: 'Dec 2',
      prayerIds: [],
    ),
    HistoryEntry(
      id: 'history-2',
      title: 'Second history request',
      answered: false,
      round: 1,
      people: 2,
      since: 'Dec 2',
      lastPosted: 'Dec 3',
      prayerIds: [],
    ),
  ];

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: [_entries[page - 1]],
    total: _entries.length,
    page: page,
    pageSize: 1,
  );
}

class _DistinctResponderHistoryRepository extends MockPrayerRepository {
  _DistinctResponderHistoryRepository() : super(latency: Duration.zero);

  static final _startedAt = DateTime.now().subtract(const Duration(days: 2));
  static final _entry = HistoryEntry(
    id: 'distinct-responders',
    title: 'Pray for our family',
    answered: false,
    round: 2,
    people: 3,
    since: 'Dec 2',
    lastPosted: 'Dec 3',
    prayerIds: const ['responder-a', 'responder-b', 'responder-c'],
    rounds: [
      HistoryRound(
        id: 'round-1',
        roundNumber: 1,
        startedAt: _startedAt,
        expiresAt: _startedAt.add(const Duration(hours: 24)),
        prayerCount: 2,
        answeredAt: null,
        status: PrayerRoundStatus.expired,
        prayers: const [
          VoicePrayer(
            personId: 'responder-a',
            seconds: 10,
            transcript: 'Prayer one.',
          ),
          VoicePrayer(
            personId: 'responder-b',
            seconds: 12,
            transcript: 'Prayer two.',
          ),
        ],
      ),
      HistoryRound(
        id: 'round-2',
        roundNumber: 2,
        startedAt: _startedAt.add(const Duration(days: 1)),
        expiresAt: _startedAt.add(const Duration(days: 1, hours: 24)),
        prayerCount: 2,
        answeredAt: null,
        status: PrayerRoundStatus.expired,
        prayers: const [
          VoicePrayer(
            personId: 'responder-a',
            seconds: 11,
            transcript: 'Prayer three.',
          ),
          VoicePrayer(
            personId: 'responder-c',
            seconds: 13,
            transcript: 'Prayer four.',
          ),
        ],
      ),
    ],
  );

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: [_entry],
    total: 1,
    page: page,
    pageSize: pageSize,
  );
}

class _ActiveAndCompletedHistoryRepository extends MockPrayerRepository {
  _ActiveAndCompletedHistoryRepository() : super(latency: Duration.zero);

  static final _now = DateTime.now();
  static final _entries = [
    HistoryEntry(
      id: 'active-only',
      title: 'An open request',
      answered: false,
      round: 1,
      people: 1,
      since: 'Dec 3',
      lastPosted: 'Dec 3',
      prayerIds: const [],
      rounds: [
        HistoryRound(
          id: 'active-only-round',
          roundNumber: 1,
          startedAt: _now.subtract(const Duration(hours: 1)),
          expiresAt: _now.add(const Duration(hours: 23)),
          prayerCount: 1,
          answeredAt: null,
          status: PrayerRoundStatus.active,
          prayers: const [],
        ),
      ],
    ),
    HistoryEntry(
      id: 'mixed-rounds',
      title: 'A request with a previous round',
      answered: false,
      round: 2,
      people: 3,
      since: 'Dec 1',
      lastPosted: 'Dec 3',
      prayerIds: const [],
      rounds: [
        HistoryRound(
          id: 'mixed-expired-round',
          roundNumber: 1,
          startedAt: _now.subtract(const Duration(days: 2)),
          expiresAt: _now.subtract(const Duration(days: 1)),
          prayerCount: 2,
          answeredAt: null,
          status: PrayerRoundStatus.expired,
          prayers: const [],
        ),
        HistoryRound(
          id: 'mixed-active-round',
          roundNumber: 2,
          startedAt: _now.subtract(const Duration(hours: 1)),
          expiresAt: _now.add(const Duration(hours: 23)),
          prayerCount: 1,
          answeredAt: null,
          status: PrayerRoundStatus.active,
          prayers: const [],
        ),
      ],
    ),
  ];

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: [_entries[page - 1]],
    total: _entries.length,
    page: page,
    pageSize: 1,
  );
}

class _AccountScopedPrayerRepository extends MockPrayerRepository {
  _AccountScopedPrayerRepository() : super(latency: Duration.zero);

  String account = '';
  bool failHistory = false;
  Completer<void>? wallGate;
  Completer<void>? wallStarted;

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final suffix = account.toLowerCase();
    final started = wallStarted;
    if (started != null && !started.isCompleted) started.complete();
    await wallGate?.future;
    return PrayerWallPage(
      items: [
        PrayerRequest(
          id: 'wall-$suffix',
          title: 'Wall request $suffix',
          author: 'Requester',
          place: 'Davao',
          hoursLeft: 20,
          prayedCount: 1,
          transcript: 'Please pray.',
          voices: const [],
          requestSeconds: 10,
          category: 'category-$suffix',
        ),
      ],
      categories: ['category-$suffix'],
      total: 1,
      page: filters.page,
      pageSize: 50,
    );
  }

  @override
  Future<List<MyRequest>> fetchMyRequests() async {
    final suffix = account.toLowerCase();
    return [
      MyRequest(
        id: 'mine-$suffix',
        kind: RequestKind.voice,
        title: 'My request $suffix',
        anonymous: false,
        prayedCount: 1,
        newCount: 1,
        hoursLeft: 20,
        voices: [
          VoicePrayer(
            personId: 'prayer-$suffix',
            seconds: 10,
            transcript: 'A prayer for you.',
          ),
        ],
        artwork: Scene.lake,
      ),
    ];
  }

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async {
    if (failHistory) throw StateError('History request failed');
    final suffix = account.toLowerCase();
    return PrayerHistoryPage(
      items: [
        HistoryEntry(
          id: 'history-$suffix',
          title: 'History request $suffix',
          answered: true,
          round: 1,
          people: 1,
          since: 'Dec 1',
          lastPosted: 'Dec 1',
          prayerIds: ['prayer-$suffix'],
        ),
      ],
      total: 1,
      page: page,
      pageSize: pageSize,
    );
  }
}
