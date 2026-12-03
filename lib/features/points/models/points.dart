/// A pack of points sold in the app (through App Store / Google Play in-app purchase when real).
class PointPack {
  const PointPack({required this.points, required this.priceLabel});

  final int points;
  final String priceLabel;
}

/// One line in the Activity list. Positive amounts are points in, negative are points spent.
class Activity {
  const Activity({required this.title, required this.subtitle, required this.amount});

  final String title;
  final String subtitle;
  final int amount;
}

class Wallet {
  const Wallet({required this.balance, required this.activity, required this.packs});

  final int balance;
  final List<Activity> activity;
  final List<PointPack> packs;
}
