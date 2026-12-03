import 'package:intl/intl.dart';

import '../../../shared/loadable_store.dart';
import '../api/points_repository.dart';
import '../models/points.dart';

/// Your points: the balance and what you bought and spent.
class PointsStore extends LoadableStore {
  PointsStore(this._repository);

  static const pointsPerDollar = 100;

  final PointsRepository _repository;

  int _balance = 0;
  List<Activity> _activity = const [];
  List<PointPack> _packs = const [];

  @override
  Future<void> fetch() async {
    final wallet = await _repository.fetchWallet();
    _balance = wallet.balance;
    _activity = wallet.activity;
    _packs = wallet.packs;
  }

  int get balance => _balance;
  List<Activity> get activity => _activity;
  List<PointPack> get packs => _packs;

  void _record(int change, Activity entry) {
    _balance += change;
    _activity = [entry, ..._activity];
    notifyListeners();
  }

  /// Demo purchase: adds the points, charges nothing.
  Future<void> buy(PointPack pack) async {
    await _repository.buyPack(pack);
    _record(
      pack.points,
      Activity(
        title: 'Bought ${NumberFormat.decimalPattern('en_US').format(pack.points)} points',
        subtitle: 'Demo purchase, no charge',
        amount: pack.points,
      ),
    );
  }

  /// What each person receives when [amount] is split among [recipients].
  static int sharePerPerson({required int amount, required int recipients}) =>
      recipients == 0 ? 0 : amount ~/ recipients;

  /// Splits [amount] among everyone who prayed for you. Returns each person's share, or null if
  /// you cannot afford it.
  Future<int?> sendLoveGift({required int amount, required int recipients}) async {
    if (amount <= 0 || amount > _balance) return null;
    await _repository.sendLoveGift(amount: amount, recipients: recipients);
    _record(
      -amount,
      Activity(title: 'Love gift sent', subtitle: 'Split evenly among $recipients people who prayed', amount: -amount),
    );
    return sharePerPerson(amount: amount, recipients: recipients);
  }
}
