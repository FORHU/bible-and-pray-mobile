import '../models/home_stats.dart';

export '../models/home_stats.dart';

/// Home's own figures. One call so the three counts arrive together and cannot disagree.
abstract interface class HomeRepository {
  Future<HomeStats> fetchStats();
}
