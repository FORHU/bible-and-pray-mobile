import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/points/stores/points_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PointsStore store;

  setUp(() async {
    store = PointsStore(MockPointsRepository(latency: Duration.zero));
    await store.load();
  });

  test('you start with 1,240 points and Matthew saved', () {
    expect(store.balance, 1240);
    expect(store.isDownloaded('Matthew'), isTrue);
    expect(store.isDownloaded('Exodus'), isFalse);
  });

  test('buying a pack adds its points and logs it', () async {
    await store.buy(store.packs.first);
    expect(store.balance, 1740);
    expect(store.activity.first.title, 'Bought 500 points');
    expect(store.activity.first.amount, 500);
  });

  test('downloading a book costs 10 points and saves it', () async {
    expect(await store.download('Exodus'), isTrue);
    expect(store.balance, 1230);
    expect(store.isDownloaded('Exodus'), isTrue);
    expect(store.activity.first.title, 'Downloaded Exodus');
    expect(store.activity.first.amount, -10);
  });

  test('downloading is refused with fewer than 10 points', () async {
    final poor = PointsStore(MockPointsRepository(latency: Duration.zero, startingBalance: 5));
    await poor.load();
    expect(await poor.download('Exodus'), isFalse);
    expect(poor.balance, 5);
    expect(poor.isDownloaded('Exodus'), isFalse);
  });

  test('a love gift is split evenly among everyone who prayed, rounding down', () async {
    final share = await store.sendLoveGift(amount: 300, recipients: 23);
    expect(share, 13);
    expect(store.balance, 940);
    expect(store.activity.first.title, 'Love gift sent');
    expect(store.activity.first.subtitle, 'Split evenly among 23 people who prayed');
    expect(store.activity.first.amount, -300);
  });

  test('a love gift larger than your balance is refused', () async {
    expect(await store.sendLoveGift(amount: 5000, recipients: 23), isNull);
    expect(store.balance, 1240);
  });
}
