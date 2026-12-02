import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/features/prayers/stores/prayer_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PrayerStore store;

  setUp(() async {
    store = PrayerStore(MockPrayerRepository(latency: Duration.zero));
    await store.load();
  });

  group('the wall', () {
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

    test('you cannot pray for a full request', () async {
      await store.pray('r3', const Duration(seconds: 12));
      expect(store.hasPrayed('r3'), isFalse);
      expect(store.prayedCount(store.requestById('r3')), 100);
    });

    test('requests are voice or written, and reposted ones show their round', () {
      expect(store.requestById('r1').kind, RequestKind.voice);
      expect(store.requestById('r2').kind, RequestKind.text);
      expect(store.requestById('r1').round, 1);
      expect(store.requestById('r1').voices.first.personId, 'p0');
    });
  });

  group('your requests', () {
    test('3 open requests with 4 new prayers; new ones first, then most hours left', () {
      expect(store.myRequests.map((m) => m.id), ['m3', 'm1', 'm2']);
      expect(store.newPrayerCount, 4);
      expect(store.canPost, isFalse);
    });

    test('hearing a new prayer lowers the count; Play all clears it', () {
      store.heardPrayer('m1', 0);
      expect(store.myRequestById('m1').newCount, 2);
      store.heardPrayer('m1', 5);
      expect(store.myRequestById('m1').newCount, 2);
      store.heardAll('m1');
      expect(store.myRequestById('m1').newCount, 0);
      expect(store.newPrayerCount, 1);
    });

    test('"Play new prayers" plays only the new voices and clears them all', () {
      expect(store.newVoices(store.myRequestById('m1')), hasLength(3));
      store.heardAllNew();
      expect(store.newPrayerCount, 0);
    });

    test('God answered marks a request answered', () async {
      await store.markAnswered('m1');
      expect(store.myRequestById('m1').answered, isTrue);
    });

    test('opening a request shows its page until you go back or switch tabs', () {
      store.openMyRequest('m2');
      expect(store.tab, PrayerTab.mine);
      expect(store.openRequestId, 'm2');
      store.showTab(PrayerTab.history);
      expect(store.openRequestId, isNull);
    });

    test('with 2 open you can post; a written request goes on the wall and into your list', () async {
      final two = PrayerStore(MockPrayerRepository(latency: Duration.zero, myRequestCount: 2));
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
      expect(two.myRequests.map((m) => m.title), contains('Healing for my mother'));
      expect(two.canPost, isFalse);
      expect(two.tab, PrayerTab.wall);
    });

    test('a request that is not anonymous shows your name', () async {
      final two = PrayerStore(MockPrayerRepository(latency: Duration.zero, myRequestCount: 2));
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

    test('Pray again reposts for another 24 hours as the next round, once a day', () async {
      await store.prayAgain('h1', title: 'Pray for Billy to get married', authorName: 'You', place: 'Davao');
      final entry = store.historyById('h1');
      expect(entry.round, 4);
      expect(entry.postedToday, isTrue);
      expect(entry.lastPosted, 'Today');
      final wall = store.requests.first;
      expect(wall.round, 4);
      expect(wall.author, 'You');
      expect(wall.hoursLeft, 24);
    });

    test('God answered on a past request', () async {
      await store.markAnswered('h1');
      expect(store.historyById('h1').answered, isTrue);
    });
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
