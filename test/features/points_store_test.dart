import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/points/stores/points_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PointsStore store;

  setUp(() async {
    store = PointsStore(MockPointsRepository(latency: Duration.zero));
    await store.load();
  });

  test('you start with 1,240 points', () {
    expect(store.balance, 1240);
  });

  test('buying a pack adds its points and logs it', () async {
    await store.buy(store.packs.first);
    expect(store.balance, 1740);
    expect(store.activity.first.title, 'Bought 500 points');
    expect(store.activity.first.amount, 500);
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
