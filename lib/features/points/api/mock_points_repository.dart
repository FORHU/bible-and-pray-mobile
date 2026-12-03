import '../models/points.dart';
import 'points_repository.dart';

export 'points_repository.dart';

/// A demo wallet: buying adds points without charging anything.
class MockPointsRepository implements PointsRepository {
  MockPointsRepository({this.latency = const Duration(milliseconds: 250), this.startingBalance = 1240});

  final Duration latency;
  final int startingBalance;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  @override
  Future<Wallet> fetchWallet() => _respond(
    () => Wallet(
      balance: startingBalance,
      packs: const [
        PointPack(points: 500, priceLabel: r'$5'),
        PointPack(points: 1000, priceLabel: r'$10'),
        PointPack(points: 2500, priceLabel: r'$25'),
      ],
      activity: const [
        Activity(
          title: 'Love gift from Anonymous',
          subtitle: 'You prayed for "Father in surgery tomorrow"',
          amount: 12,
        ),
        Activity(title: 'Love gift sent', subtitle: 'Split evenly among 20 people who prayed', amount: -100),
        Activity(title: 'Bought 1,000 points', subtitle: 'Demo purchase', amount: 1000),
      ],
    ),
  );

  @override
  Future<void> buyPack(PointPack pack) => _respond(() {});

  @override
  Future<void> sendLoveGift({required int amount, required int recipients}) => _respond(() {});
}
