import 'home_repository.dart';

/// Example counts, in the shape the API answers with, for mock mode and tests.
class MockHomeRepository implements HomeRepository {
  MockHomeRepository({this.latency = const Duration(milliseconds: 220), HomeStats? stats})
    : _stats = stats ?? const HomeStats(voices: 128, requests: 37, prayers: 1204);

  final Duration latency;
  final HomeStats _stats;

  @override
  Future<HomeStats> fetchStats() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return _stats;
  }
}
