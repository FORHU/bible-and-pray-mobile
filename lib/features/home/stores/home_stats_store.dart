import '../../../shared/loadable_store.dart';
import '../api/home_repository.dart';

/// Holds Home's three counts.
///
/// [LoadableStore.load] fetches once and then stays put, so moving between tabs does not ask the
/// server again; `load(force: true)` is the refresh behind the retry link, and the one Services
/// asks for when an account signs in. Until the first answer arrives [stats] reads as zeros rather
/// than null, so the line has something to render and never has to guess.
class HomeStatsStore extends LoadableStore {
  HomeStatsStore(this._repository);

  final HomeRepository _repository;

  /// Which implementation the counts come from, so the composition tests can tell the live app
  /// from example data (as [BibleStore.repository] does for scripture).
  HomeRepository get repository => _repository;

  HomeStats _stats = HomeStats.empty;
  HomeStats get stats => _stats;

  /// True once a real answer has arrived, as opposed to the zeros it starts with.
  bool get hasCounts => isLoaded;

  @override
  Future<void> fetch() async {
    _stats = await _repository.fetchStats();
  }
}
