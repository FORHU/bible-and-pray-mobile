import '../../../shared/loadable_store.dart';
import '../api/circle_repository.dart';

/// Your Circles, Discover search results, and the membership/invitation/settings actions that
/// change them. Mirrors [PointsStore]'s shape: [fetch] loads "My circles"; everything else is an
/// explicit action a sheet calls.
class CircleStore extends LoadableStore {
  CircleStore(this._repository);

  static const pageSize = 20;

  final CircleRepository _repository;

  List<Circle> _circles = const [];
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;
  List<CircleMilestone> _recentMilestones = const [];

  List<Circle> get circles => _circles;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  /// Recent round-finished milestones for Circles you belong to, for the Home feed. Empty in live
  /// mode for now (see `ApiCircleRepository.fetchRecentMilestones`).
  List<CircleMilestone> get recentMilestones => _recentMilestones;

  @override
  Future<void> fetch() async {
    _page = 1;
    final results = await Future.wait<Object?>([
      _repository.fetchMyCircles(page: 1, pageSize: pageSize),
      _optionalMilestones(),
    ]);
    final result = results[0] as CirclePage;
    _circles = result.items;
    _hasMore = _circles.length < result.total;
    _recentMilestones = results[1] as List<CircleMilestone>;
  }

  Future<List<CircleMilestone>> _optionalMilestones() async {
    try {
      return await _repository.fetchRecentMilestones();
    } catch (_) {
      return const [];
    }
  }

  /// Loads the next page of "My circles" onto the end of [circles].
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    notifyListeners();
    try {
      final next = _page + 1;
      final result = await _repository.fetchMyCircles(page: next, pageSize: pageSize);
      _circles = [..._circles, ...result.items];
      _page = next;
      _hasMore = _circles.length < result.total;
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  List<Circle> _discoverItems = const [];
  bool _discoverLoading = false;
  Object? _discoverError;
  String _discoverQuery = '';
  int _discoverPage = 1;
  bool _discoverHasMore = false;

  List<Circle> get discoverItems => _discoverItems;
  bool get discoverLoading => _discoverLoading;
  Object? get discoverError => _discoverError;
  bool get discoverHasMore => _discoverHasMore;

  /// Searches active public Circles by name ([q] empty lists them all). Replaces the current
  /// results and resets to page 1.
  Future<void> searchDiscover(String q) async {
    _discoverQuery = q;
    _discoverLoading = true;
    _discoverError = null;
    notifyListeners();
    try {
      final result = await _repository.discover(q: q, page: 1, pageSize: pageSize);
      _discoverItems = result.items;
      _discoverPage = 1;
      _discoverHasMore = _discoverItems.length < result.total;
    } catch (e) {
      _discoverError = e;
    } finally {
      _discoverLoading = false;
      notifyListeners();
    }
  }

  /// Loads the next page of the current Discover search onto the end of [discoverItems].
  Future<void> loadMoreDiscover() async {
    if (_discoverLoading || !_discoverHasMore) return;
    _discoverLoading = true;
    notifyListeners();
    try {
      final next = _discoverPage + 1;
      final result = await _repository.discover(
        q: _discoverQuery,
        page: next,
        pageSize: pageSize,
      );
      _discoverItems = [..._discoverItems, ...result.items];
      _discoverPage = next;
      _discoverHasMore = _discoverItems.length < result.total;
    } catch (e) {
      _discoverError = e;
    } finally {
      _discoverLoading = false;
      notifyListeners();
    }
  }

  /// Creates a Circle and adds it to the top of "My circles".
  Future<Circle> create({
    required String name,
    String? description,
    required CircleVisibility visibility,
    String? language,
    String? country,
  }) async {
    final circle = await _repository.create(
      name: name,
      description: description,
      visibility: visibility,
      language: language,
      country: country,
    );
    _circles = [circle, ..._circles];
    notifyListeners();
    return circle;
  }

  Future<Circle> fetchDetail(String id) => _repository.fetchDetail(id);

  /// Joins an active public Circle and reflects the result in "My circles".
  Future<CircleJoinResult> joinPublic(String id) async {
    final result = await _repository.joinPublic(id);
    _upsert(result.circle);
    return result;
  }

  /// Redeems a private Circle invitation and reflects the result in "My circles".
  Future<CircleJoinResult> redeemInvite(String code) async {
    final result = await _repository.redeemInvite(code);
    _upsert(result.circle);
    return result;
  }

  /// Leaves a Circle and removes it from "My circles".
  Future<void> leave(String id) async {
    await _repository.leave(id);
    _circles = _circles.where((c) => c.id != id).toList();
    notifyListeners();
  }

  Future<CircleMembersPage> fetchMembers({required String circleId, int page = 1, int pageSize = 20}) =>
      _repository.fetchMembers(circleId: circleId, page: page, pageSize: pageSize);

  Future<CircleInvite> createInvite({
    required String circleId,
    required CircleInviteType type,
    DateTime? expiresAt,
    int? maxUses,
    bool rotate = false,
  }) => _repository.createInvite(
    circleId: circleId,
    type: type,
    expiresAt: expiresAt,
    maxUses: maxUses,
    rotate: rotate,
  );

  Future<void> revokeInvite({required String circleId, required String inviteId}) =>
      _repository.revokeInvite(circleId: circleId, inviteId: inviteId);

  /// Updates a Circle's settings and reflects the result in "My circles".
  Future<Circle> update({
    required String circleId,
    required String name,
    String description = '',
    required CircleVisibility visibility,
    String language = '',
    String country = '',
  }) async {
    final circle = await _repository.update(
      circleId: circleId,
      name: name,
      description: description,
      visibility: visibility,
      language: language,
      country: country,
    );
    _upsert(circle);
    return circle;
  }

  Future<CircleReadingSelection?> fetchReadingSelection(String id) => _repository.fetchReadingSelection(id);

  Future<CircleReadingSelection> setReadingSelection(String id, CircleReadingReference reference) =>
      _repository.setReadingSelection(id, reference);

  Future<List<CircleBookProgress>> fetchBookProgress(String circleId) =>
      _repository.fetchBookProgress(circleId);

  Future<CircleUpdatePage> fetchPrayerUpdates(String circleId, {int page = 1, int pageSize = 20}) =>
      _repository.fetchPrayerUpdates(circleId, page: page, pageSize: pageSize);

  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) => _repository.fetchPrayerRequests(circleId, page: page, pageSize: pageSize);

  Future<CirclePrayerRequest> postPrayerRequest({required String circleId, required String title}) =>
      _repository.postPrayerRequest(circleId: circleId, title: title);

  /// Whether this Circle repository can pray for and save requests; see
  /// [CircleRepository.supportsPrayerActions].
  bool get supportsPrayerActions => _repository.supportsPrayerActions;

  Future<CirclePrayResult> prayFor({required String circleId, required String requestId}) =>
      _repository.prayFor(circleId: circleId, requestId: requestId);

  Future<bool> toggleSaved({required String circleId, required String requestId}) =>
      _repository.toggleSaved(circleId: circleId, requestId: requestId);

  Future<CirclePrayerRequest> markAnswered({required String circleId, required String requestId}) =>
      _repository.markAnswered(circleId: circleId, requestId: requestId);

  Future<void> removeMember({required String circleId, required String userId}) =>
      _repository.removeMember(circleId: circleId, userId: userId);

  void _upsert(Circle circle) {
    final index = _circles.indexWhere((c) => c.id == circle.id);
    if (!circle.joined) {
      if (index != -1) _circles = [..._circles]..removeAt(index);
    } else if (index == -1) {
      _circles = [circle, ..._circles];
    } else {
      _circles = [..._circles];
      _circles[index] = circle;
    }
    notifyListeners();
  }
}
