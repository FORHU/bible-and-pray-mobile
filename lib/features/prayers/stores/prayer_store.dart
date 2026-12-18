import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../../../shared/audio/recorder.dart';
import '../../../shared/loadable_store.dart';
import '../../../shared/scene.dart';
import '../api/prayer_repository.dart';
import '../models/prayer_request.dart';

enum PrayerTab { wall, mine, history }

/// The prayer wall, your open requests (with every voice that prayed) and your history.
class PrayerStore extends LoadableStore {
  PrayerStore(this._repository, {this.refreshOnTabChange = false});

  final bool refreshOnTabChange;
  final _heardVoices = <(String, String)>{};

  /// To keep the wall fair, each person can have this many requests open at once.
  static const maxOpenRequests = 3;

  final PrayerRepository _repository;
  String _accountIdentity = 'signed-out';
  String? _responderName;
  int _accountRevision = 0;
  bool _accountDataReady = false;
  int _historyRequestToken = 0;
  final _responseCache = <(String, String), PrayerVoicePage>{};
  final _responseLoads = <(String, String), Future<PrayerVoicePage>>{};

  /// Bind local duplicate-submission guards to the currently authenticated account.
  void setAccountIdentity(String? accountId, {String? displayName}) {
    final trimmed = accountId?.trim();
    final identity = trimmed == null || trimmed.isEmpty
        ? 'signed-out'
        : trimmed;
    final name = displayName?.trim();
    _responderName = name == null || name.isEmpty ? null : name;
    if (_accountIdentity == identity) return;
    _accountIdentity = identity;

    // Remove account-scoped data before Services starts loading the next account.
    // Keep _prayed because its keys include the account identity.
    _accountRevision++;
    _mineRevision++;
    _answeredRequestId = null;
    _heardVoices.clear();
    _responseCache.clear();
    _responseLoads.clear();
    _accountDataReady = false;
    _requests = const [];
    _mine = const [];
    _availableNewPrayerIds = {};
    _history = const [];
    _categories = const [];
    _wallTotal = 0;
    _wallPage = 1;
    _wallPageSize = 50;
    _loadingMore = false;
    _wallLoading = false;
    _wallRequestToken++;
    _wallError = null;
    _wallErrorIsMore = false;
    _historyTotal = 0;
    _historyPage = 0;
    _historyPageSize = 20;
    _loadingMoreHistory = false;
    _historyErrorIsMore = false;
    _historyLoading = false;
    _historyRequestToken++;
    _historyError = null;
    _filters = const PrayerWallFilters();
    _tab = PrayerTab.wall;
    _openRequestId = null;
    notifyListeners();
  }

  @override
  bool get isLoaded => super.isLoaded && _accountDataReady;

  bool get supportsHistory => _repository.supportsHistory;
  bool get supportsHistoryActions => _repository.supportsHistoryActions;
  bool get simulatesMissingRequestAudio =>
      _repository.simulatesMissingRequestAudio;

  Future<PrayerVoicePage> fetchAllPrayerResponses({
    required String requestId,
    required String roundId,
    required int expectedTotal,
  }) {
    final key = (requestId, roundId);
    final cached = _responseCache[key];
    if (cached != null && cached.items.length >= expectedTotal) {
      return Future.value(cached);
    }
    final activeLoad = _responseLoads[key];
    if (activeLoad != null) return activeLoad;

    final revision = _accountRevision;
    final load = _fetchAllPrayerResponses(
      key,
      expectedTotal: expectedTotal,
      accountRevision: revision,
    );
    _responseLoads[key] = load;
    return load.whenComplete(() {
      if (identical(_responseLoads[key], load)) _responseLoads.remove(key);
    });
  }

  Future<PrayerVoicePage> _fetchAllPrayerResponses(
    (String, String) key, {
    required int expectedTotal,
    required int accountRevision,
  }) async {
    final voices = <VoicePrayer>[];
    final seen = <String>{};
    var total = expectedTotal;
    var page = 1;
    const pageSize = 50;
    while (voices.length < total) {
      final result = await _repository.fetchPrayerResponses(
        requestId: key.$1,
        roundId: key.$2,
        page: page,
        pageSize: pageSize,
      );
      if (accountRevision != _accountRevision) {
        throw StateError(
          'The signed-in account changed while loading responses.',
        );
      }
      if (result.page != page ||
          result.pageSize != pageSize ||
          result.total < 0) {
        throw const FormatException(
          'Prayer response page returned unexpected pagination details.',
        );
      }
      total = result.total;
      var added = 0;
      for (final voice in result.items) {
        if (seen.add(voice.personId)) {
          voices.add(voice);
          added++;
        }
      }
      if (voices.length < total && (result.items.isEmpty || added == 0)) {
        throw const FormatException(
          'Prayer response pages ended before all responses were loaded.',
        );
      }
      page++;
    }
    final loaded = PrayerVoicePage(
      items: voices,
      total: total,
      page: 1,
      pageSize: pageSize,
    );
    _responseCache[key] = loaded;
    return loaded;
  }

  List<PrayerRequest> _requests = const [];
  List<MyRequest> _mine = const [];
  Map<String, Set<String>> _availableNewPrayerIds = {};
  List<HistoryEntry> _history = const [];
  List<String> _categories = const [];
  int _wallTotal = 0;
  int _wallPage = 1;
  int _wallPageSize = 50;
  bool _loadingMore = false;
  bool _wallLoading = false;
  int _wallRequestToken = 0;
  String? _wallError;
  bool _wallErrorIsMore = false;
  int _historyTotal = 0;
  int _historyPage = 0;
  int _historyPageSize = 20;
  bool _loadingMoreHistory = false;
  bool _historyErrorIsMore = false;
  bool _historyLoading = false;
  String? _historyError;
  PrayerWallFilters _filters = const PrayerWallFilters();
  final Set<(String, String, String)> _prayed = {};
  PrayerTab _tab = PrayerTab.wall;
  String? _openRequestId;
  String? _answeredRequestId;
  String? get answeredRequestId => _answeredRequestId;
  int _mineRevision = 0;
  int? _checkingRepliesRevision;
  List<ThankYouNotice> _recentThankYous = const [];

  /// Recent thank-you messages and love gifts received for requests you prayed for, for the Home
  /// feed. Empty in live mode for now (see `ApiPrayerRepository.fetchRecentThankYous`).
  List<ThankYouNotice> get recentThankYous => _recentThankYous;

  Future<void> checkForReplies() async {
    if (_tab != PrayerTab.mine || !isLoaded || isLoading) return;
    final revision = _mineRevision;
    if (_checkingRepliesRevision == revision) return;
    _checkingRepliesRevision = revision;
    try {
      final mine = await _repository.fetchMyRequests();
      if (revision != _mineRevision || _tab != PrayerTab.mine) return;
      _setMyRequests(mine);
      notifyListeners();
    } catch (_) {
      // Keep the current list on a transient failure. The next check retries.
    } finally {
      if (_checkingRepliesRevision == revision) _checkingRepliesRevision = null;
    }
  }

  @override
  Future<void> fetch() async {
    while (true) {
      final revision = _accountRevision;
      final historyFuture = _repository.supportsHistory
          ? _loadHistory(notify: false)
          : null;
      try {
        final (wall, mine) = await (
          _repository.fetchWall(_filters),
          _repository.fetchMyRequests(),
        ).wait;
        if (historyFuture != null) await historyFuture;
        if (revision != _accountRevision) continue;
        _requests = _orderedWall(wall.items);
        _categories = wall.categories;
        _wallTotal = wall.total;
        _wallPage = wall.page;
        _wallPageSize = wall.pageSize;
        _setMyRequests(mine);
        _accountDataReady = true;
        _recentThankYous = await _optionalThankYous();
        return;
      } catch (_) {
        if (revision != _accountRevision) continue;
        rethrow;
      }
    }
  }

  Future<List<ThankYouNotice>> _optionalThankYous() async {
    try {
      return await _repository.fetchRecentThankYous();
    } catch (_) {
      return const [];
    }
  }

  void _setMyRequests(List<MyRequest> requests) {
    _availableNewPrayerIds = {
      for (final request in requests)
        request.id: request.voices
            .take(request.newCount)
            .map((voice) => voice.personId)
            .where((id) => !_heardVoices.contains((request.id, id)))
            .toSet(),
    };
    _mine = [
      for (final request in requests)
        request.copyWith(newCount: _availableNewPrayerIds[request.id]!.length),
    ];
    if (_openRequestId != null && !_mine.any((r) => r.id == _openRequestId)) {
      _openRequestId = null;
    }
  }

  DateTime _requestCreatedAt(PrayerRequest request) =>
      request.createdAt ??
      request.roundStartedAt ??
      request.day ??
      DateTime.fromMillisecondsSinceEpoch(0);

  DateTime _myRequestCreatedAt(MyRequest request) =>
      request.createdAt ??
      request.originalRequest?.createdAt ??
      request.roundStartedAt ??
      DateTime.fromMillisecondsSinceEpoch(0);

  int _newestRequestFirst(PrayerRequest a, PrayerRequest b) {
    final byCreatedAt = _requestCreatedAt(b).compareTo(_requestCreatedAt(a));
    return byCreatedAt != 0 ? byCreatedAt : b.id.compareTo(a.id);
  }

  List<PrayerRequest> _orderedWall(Iterable<PrayerRequest> requests) {
    final items = requests.toList();
    if (_filters.sort == PrayerWallSort.newest) {
      items.sort(_newestRequestFirst);
    }
    return items;
  }

  // Navigation within the Prayers screen. Home's tiles can switch it before navigating.

  PrayerTab get tab => _tab;

  /// One of your requests shown on its own page (under For me), or null for the list.
  String? get openRequestId => _openRequestId;

  void showTab(PrayerTab tab) {
    if (tab == _tab && _openRequestId == null) return;
    _mineRevision++;
    _answeredRequestId = null;
    _tab = tab;
    _openRequestId = null;
    notifyListeners();
    if (refreshOnTabChange) {
      switch (tab) {
        case PrayerTab.wall:
          unawaited(refreshWall());
        case PrayerTab.history:
          unawaited(refreshHistory());
        case PrayerTab.mine:
          unawaited(isLoaded ? checkForReplies() : load(force: true));
      }
    }
  }

  void openMyRequest(String id) {
    _tab = PrayerTab.mine;
    _openRequestId = id;
    notifyListeners();
  }

  void closeMyRequest() => showTab(PrayerTab.mine);

  /// A tapped "someone prayed for your request": that request's page, with its newest voices.
  /// A request that is no longer open shows For me instead.
  void openFromNotification(String requestId) {
    if (isLoaded && !_mine.any((r) => r.id == requestId)) {
      showTab(PrayerTab.mine);
      return;
    }
    openMyRequest(requestId);
    if (refreshOnTabChange) unawaited(isLoaded ? checkForReplies() : load(force: true));
  }

  // The wall

  List<PrayerRequest> get requests => _requests;
  List<String> get categories => _categories;
  int get wallTotal => _wallTotal;
  bool get hasMoreWall => _wallPage * _wallPageSize < _wallTotal;
  bool get loadingMore => _loadingMore;
  bool get wallLoading => _wallLoading;
  String? get wallError => _wallError;
  PrayerWallFilters get filters => _filters;

  Future<void> updateFilters(PrayerWallFilters filters) async {
    _filters = filters.copyWith(page: 1);
    _wallRequestToken++;
    _loadingMore = false;
    _wallError = null;
    _wallErrorIsMore = false;
    notifyListeners();
    await refreshWall();
  }

  Future<void> search(String value) =>
      updateFilters(_filters.copyWith(search: value));

  int _wallEdits = 0;
  int _wallEditsInFlight = 0;
  bool _checkingWall = false;
  int _wallCheckPauses = 0;

  /// Holds [checkWallForUpdates] while someone has a request open to listen or pray, so the
  /// request does not slide off the wall under them. Pair with [resumeWallChecks].
  void pauseWallChecks() => _wallCheckPauses++;

  void resumeWallChecks() {
    if (_wallCheckPauses > 0) _wallCheckPauses--;
  }

  /// Runs a change to the wall made on this phone (praying, saving, posting and so on) so that
  /// [checkWallForUpdates] never lays an older server answer over it.
  Future<T> _editingWall<T>(Future<T> Function() edit) async {
    _wallEdits++;
    _wallEditsInFlight++;
    try {
      return await edit();
    } finally {
      _wallEditsInFlight--;
      _wallEdits++;
    }
  }

  /// Quietly asks for the first wall page and shows new requests, with no loading bar and no
  /// error message, while the Prayer Wall is on screen. Skipped while the wall is already
  /// loading, while a change made here is being saved, or while an earlier check is running.
  /// Once more pages are loaded, those pages are kept and the first page's requests are merged in.
  Future<void> checkWallForUpdates() async {
    if (_tab != PrayerTab.wall ||
        !isLoaded ||
        isLoading ||
        _wallLoading ||
        _loadingMore ||
        _checkingWall ||
        _wallCheckPauses > 0 ||
        _wallEditsInFlight > 0) {
      return;
    }
    final revision = _accountRevision;
    final token = _wallRequestToken;
    final edits = _wallEdits;
    final wallFilters = _filters;
    _checkingWall = true;
    try {
      final result = await _repository.fetchWall(wallFilters.copyWith(page: 1));
      if (revision != _accountRevision ||
          token != _wallRequestToken ||
          edits != _wallEdits ||
          !identical(wallFilters, _filters) ||
          _wallCheckPauses > 0 ||
          _wallLoading ||
          _loadingMore) {
        return;
      }
      if (_wallPage <= 1) {
        _requests = _orderedWall(result.items);
        _wallPage = result.page;
        _wallPageSize = result.pageSize;
      } else {
        final firstPageIds = {for (final request in result.items) request.id};
        _requests = _orderedWall([
          ...result.items,
          ..._requests.where((request) => !firstPageIds.contains(request.id)),
        ]);
      }
      _categories = result.categories;
      _wallTotal = result.total;
      if (!_wallErrorIsMore) _wallError = null;
      notifyListeners();
    } catch (_) {
      // Keep what is shown. The next check tries again.
    } finally {
      _checkingWall = false;
    }
  }

  /// Pull down to refresh: reloads whichever list is showing (the wall, For me or History).
  Future<void> refreshCurrentTab() => switch (_tab) {
    PrayerTab.wall => refreshWall(),
    PrayerTab.mine => isLoaded ? checkForReplies() : load(force: true),
    PrayerTab.history => refreshHistory(),
  };

  Future<void> refreshWall() async {
    final revision = _accountRevision;
    final token = ++_wallRequestToken;
    _loadingMore = false;
    _wallLoading = true;
    _wallError = null;
    _wallErrorIsMore = false;
    notifyListeners();
    try {
      final result = await _repository.fetchWall(_filters.copyWith(page: 1));
      if (revision != _accountRevision || token != _wallRequestToken) return;
      _requests = _orderedWall(result.items);
      _categories = result.categories;
      _wallTotal = result.total;
      _wallPage = result.page;
      _wallPageSize = result.pageSize;
    } catch (_) {
      if (revision == _accountRevision && token == _wallRequestToken) {
        _wallError = 'Could not update the Prayer Wall. Check your connection and retry.';
      }
    } finally {
      if (revision == _accountRevision && token == _wallRequestToken) {
        _wallLoading = false;
        notifyListeners();
      }
    }
  }

  /// Retries the failed wall page while keeping already loaded entries intact.
  Future<void> retryWallLoad() => _wallErrorIsMore ? loadMore() : refreshWall();

  Future<void> loadMore() async {
    if (_loadingMore || _wallLoading || !hasMoreWall) return;
    final revision = _accountRevision;
    final token = _wallRequestToken;
    final requestedPage = _wallPage + 1;
    _loadingMore = true;
    _wallError = null;
    _wallErrorIsMore = false;
    notifyListeners();
    try {
      final result = await _repository.fetchWall(
        _filters.copyWith(page: requestedPage),
      );
      if (revision != _accountRevision || token != _wallRequestToken) return;
      final expectedCount = (result.total - (requestedPage - 1) * _wallPageSize)
          .clamp(0, _wallPageSize);
      if (result.page != requestedPage ||
          result.pageSize != _wallPageSize ||
          result.total < 0 ||
          result.items.length != expectedCount) {
        throw const FormatException(
          'Prayer wall page returned unexpected pagination details.',
        );
      }
      final merged = <String, PrayerRequest>{
        for (final request in _requests) request.id: request,
        for (final request in result.items) request.id: request,
      };
      _requests = _orderedWall(merged.values);
      _categories = result.categories;
      _wallTotal = result.total;
      _wallPage = result.page;
      _wallPageSize = result.pageSize;
    } catch (_) {
      if (revision == _accountRevision && token == _wallRequestToken) {
        _wallError = 'Could not load more requests. Try again.';
        _wallErrorIsMore = true;
      }
    } finally {
      if (revision == _accountRevision && token == _wallRequestToken) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Requests that still take prayers.
  int get openCount => _requests.where((r) => !r.isFull).length;

  /// Requests you could pray for right now.
  int get prayableCount =>
      _requests.where((r) => !r.isFull && !hasPrayed(r.id)).length;

  PrayerRequest requestById(String id) =>
      _requests.firstWhere((r) => r.id == id);

  PrayerRequest? findRequestById(String id) {
    for (final request in _requests) {
      if (request.id == id) return request;
    }
    return null;
  }

  Set<(String, String, String)> _prayerRoundKeys(PrayerRequest request) => {
    (_accountIdentity, request.id, 'number:${request.round}'),
    if (request.roundId?.isNotEmpty == true)
      (_accountIdentity, request.id, 'id:${request.roundId}'),
  };

  bool hasPrayed(String requestId) {
    final request = findRequestById(requestId);
    return request != null &&
        (_prayerRoundKeys(request).any(_prayed.contains) ||
            request.prayedToday);
  }

  /// Everyone who prayed, you included once you have, never past the cap.
  int prayedCount(PrayerRequest request) => math.min(
    PrayerRequest.maxPrayers,
    request.prayedCount +
        (_prayerRoundKeys(request).any(_prayed.contains) && !request.prayedToday
            ? 1
            : 0),
  );

  Future<void> pray(
    String requestId,
    Duration length, {
    RecordedClip? clip,
  }) => _editingWall(() => _pray(requestId, length, clip: clip));

  Future<void> _pray(
    String requestId,
    Duration length, {
    RecordedClip? clip,
  }) async {
    final revision = _accountRevision;
    final request = requestById(requestId);
    final roundKeys = _prayerRoundKeys(request);
    if (hasPrayed(requestId) || request.isFull || request.isMine) return;
    _prayed.addAll(roundKeys);
    notifyListeners();
    try {
      await _repository.sendPrayer(
        requestId,
        length,
        roundId: request.roundId,
        clip: clip,
        responderId: _accountIdentity == 'signed-out' ? null : _accountIdentity,
        responderName: _responderName,
      );
      if (revision == _accountRevision) await refreshWall();
    } catch (_) {
      _prayed.removeAll(roundKeys);
      if (revision == _accountRevision) {
        notifyListeners();
        await refreshWall();
      }
      rethrow;
    }
  }

  Future<void> setSaved(String requestId, bool saved) =>
      _editingWall(() => _setSaved(requestId, saved));

  Future<void> _setSaved(String requestId, bool saved) async {
    final revision = _accountRevision;
    final old = requestById(requestId);
    _requests = [
      for (final request in _requests)
        request.id == requestId ? _copySaved(request, saved) : request,
    ];
    notifyListeners();
    try {
      await _repository.setSaved(requestId, saved);
      if (revision == _accountRevision) await refreshWall();
    } catch (_) {
      if (revision != _accountRevision) rethrow;
      _requests = [
        for (final request in _requests)
          request.id == requestId ? _copySaved(old, old.saved) : request,
      ];
      notifyListeners();
      rethrow;
    }
  }

  PrayerRequest _copySaved(PrayerRequest r, bool saved) => PrayerRequest(
    id: r.id,
    title: r.title,
    author: r.author,
    place: r.place,
    hoursLeft: r.hoursLeft,
    prayedCount: r.prayedCount,
    transcript: r.transcript,
    text: r.text,
    voices: r.voices,
    requestSeconds: r.requestSeconds,
    kind: r.kind,
    round: r.round,
    category: r.category,
    day: r.day,
    createdAt: r.createdAt,
    saved: saved,
    prayedToday: r.prayedToday,
    requestAudioUrl: r.requestAudioUrl,
    requestAudioRequiresAuthentication: r.requestAudioRequiresAuthentication,
    requestAudioLocalPath: r.requestAudioLocalPath,
    isMine: r.isMine,
    roundId: r.roundId,
    roundStartedAt: r.roundStartedAt,
    expiresAt: r.expiresAt,
  );

  // Your requests

  /// Requests with the newest canonical creation timestamp first.
  List<MyRequest> get myRequests {
    final list = [..._mine];
    list.sort((a, b) {
      final byCreatedAt = _myRequestCreatedAt(b)
          .compareTo(_myRequestCreatedAt(a));
      return byCreatedAt != 0 ? byCreatedAt : b.id.compareTo(a.id);
    });
    return list;
  }

  MyRequest myRequestById(String id) => _mine.firstWhere((m) => m.id == id);
  int get newPrayerCount => _mine.fold(0, (sum, m) => sum + m.newCount);
  bool get canPost => _mine.length < maxOpenRequests;

  /// The recordings currently shown as new during this app session.
  bool isNewVoice(String requestId, int voiceIndex) {
    final requests = _mine.where((m) => m.id == requestId);
    if (requests.isEmpty) return false;
    final request = requests.first;
    if (voiceIndex < 0 || voiceIndex >= request.voices.length) return false;
    return _availableNewPrayerIds[requestId]?.contains(
          request.voices[voiceIndex].personId,
        ) ??
        false;
  }

  List<VoicePrayer> newVoices(MyRequest request) => [
    for (var i = 0; i < request.voices.length; i++)
      if (isNewVoice(request.id, i)) request.voices[i],
  ];

  void _updateMine(String id, MyRequest Function(MyRequest) change) {
    _mine = [for (final m in _mine) m.id == id ? change(m) : m];
    notifyListeners();
  }

  /// Playback started for the prayer at [voiceIndex]; clear only that session-local indication.
  void heardPrayer(String requestId, int voiceIndex) {
    final requests = _mine.where((m) => m.id == requestId);
    if (requests.isEmpty) return;
    final request = requests.first;
    if (voiceIndex < 0 || voiceIndex >= request.voices.length) return;
    final available = _availableNewPrayerIds[requestId];
    if (available == null ||
        !available.remove(request.voices[voiceIndex].personId)) {
      return;
    }
    _heardVoices.add((requestId, request.voices[voiceIndex].personId));
    _updateMine(requestId, (m) => m.copyWith(newCount: available.length));
  }

  Future<void> postRequest({
    required String title,
    required RequestKind kind,
    required bool anonymous,
    required String authorName,
    required String place,
    String? text,
    Duration? length,
    RecordedClip? clip,
    String? category,
  }) => _editingWall(
    () => _postRequest(
      title: title,
      kind: kind,
      anonymous: anonymous,
      authorName: authorName,
      place: place,
      text: text,
      length: length,
      clip: clip,
      category: category,
    ),
  );

  Future<void> _postRequest({
    required String title,
    required RequestKind kind,
    required bool anonymous,
    required String authorName,
    required String place,
    String? text,
    Duration? length,
    RecordedClip? clip,
    String? category,
  }) async {
    final revision = _accountRevision;
    final request = await _repository.postRequest(
      title: title,
      kind: kind,
      anonymous: anonymous,
      authorName: authorName,
      place: place,
      text: text,
      length: length,
      clip: clip,
      category: category,
    );
    if (revision != _accountRevision) return;
    _mineRevision++;
    _requests = _orderedWall([request, ..._requests]);
    _wallTotal++;
    _mine = [
      ..._mine,
      MyRequest(
        id: request.id,
        kind: kind,
        title: title,
        anonymous: anonymous,
        originalRequest: request,
        roundId: request.roundId,
        roundStartedAt: request.roundStartedAt,
        expiresAt: request.expiresAt,
        createdAt: request.createdAt,
        text: text,
        prayedCount: 0,
        newCount: 0,
        hoursLeft: request.hoursLeft,
        voices: const [],
        artwork: Scene.lake,
      ),
    ];
    _availableNewPrayerIds[request.id] = {};
    _tab = PrayerTab.wall;
    _openRequestId = null;
    notifyListeners();
  }

  /// "God answered", on an open request or one in your history.
  Future<void> markAnswered(String requestId) =>
      _editingWall(() => _markAnswered(requestId));

  Future<void> _markAnswered(String requestId) async {
    final revision = _accountRevision;
    final ownedRequests = _mine.where((m) => m.id == requestId).toList();
    final owned = ownedRequests.isEmpty ? null : ownedRequests.first;
    await _repository.markAnswered(requestId);
    if (revision != _accountRevision) return;
    _mineRevision++;
    final answeredAt = DateTime.now();
    if (_requests.any((request) => request.id == requestId)) {
      _requests = _requests
          .where((request) => request.id != requestId)
          .toList();
      _wallTotal = math.max(0, _wallTotal - 1);
    }
    if (owned != null) {
      _mine = _mine.where((m) => m.id != requestId).toList();
      _availableNewPrayerIds.remove(requestId);
      if (_openRequestId == requestId) {
        _openRequestId = null;
        _tab = PrayerTab.history;
        _answeredRequestId = requestId;
      }
    }

    final historyIndex = _history.indexWhere((h) => h.id == requestId);
    if (historyIndex >= 0) {
      final entry = _history[historyIndex];
      final rounds = [
        for (final round in entry.rounds)
          if (round.roundNumber == entry.round)
            round.copyWith(
              answeredAt: answeredAt,
              status: PrayerRoundStatus.answered,
            )
          else
            round,
      ];
      _history = [
        for (var i = 0; i < _history.length; i++)
          if (i == historyIndex)
            entry.copyWith(
              answered: true,
              hasActiveRound: false,
              rounds: rounds,
            )
          else
            _history[i],
      ];
    } else if (owned != null) {
      _history = [..._history, _answeredHistoryEntry(owned, answeredAt)];
    }
    notifyListeners();
    if (refreshOnTabChange && _answeredRequestId == requestId) {
      await _loadHistory(focusId: requestId);
    }
  }

  HistoryEntry _answeredHistoryEntry(MyRequest request, DateTime answeredAt) {
    final startedAt =
        request.roundStartedAt ??
        answeredAt.subtract(
          Duration(hours: PrayerRequest.openHours - request.hoursLeft),
        );
    final expiresAt =
        request.expiresAt ??
        startedAt.add(const Duration(hours: PrayerRequest.openHours));
    final round = HistoryRound(
      id: request.roundId ?? '${request.id}-round-${request.round}',
      roundNumber: request.round,
      startedAt: startedAt,
      expiresAt: expiresAt,
      prayerCount: request.prayedCount,
      answeredAt: answeredAt,
      status: PrayerRoundStatus.answered,
      prayers: request.voices,
    );
    return HistoryEntry(
      id: request.id,
      title: request.title,
      answered: true,
      round: request.round,
      people: request.prayedCount,
      since: DateFormat('MMM d').format(startedAt.toLocal()),
      lastPosted: DateFormat('MMM d').format(startedAt.toLocal()),
      prayerIds: request.voices.map((voice) => voice.personId).toSet().toList(),
      rounds: [round],
      category: request.category,
      kind: request.kind,
      text: request.text,
      anonymous: request.anonymous,
    );
  }

  /// Cancels one of your own active requests. Permanent: the round moves straight to History and
  /// can never be reopened. Mirrors [markAnswered]'s local-state update, but (per that action's own
  /// known limitation) always keeps History correct even when no local entry existed yet: in mock
  /// mode by always synthesizing one from the request already in hand, and in live mode by always
  /// reloading from the server rather than only when a request happened to already be tracked.
  Future<void> cancelRequest(String requestId) =>
      _editingWall(() => _cancelRequest(requestId));

  Future<void> _cancelRequest(String requestId) async {
    final revision = _accountRevision;
    final ownedRequests = _mine.where((m) => m.id == requestId).toList();
    final owned = ownedRequests.isEmpty ? null : ownedRequests.first;
    await _repository.cancelRequest(requestId);
    if (revision != _accountRevision) return;
    _mineRevision++;
    final cancelledAt = DateTime.now();
    if (_requests.any((request) => request.id == requestId)) {
      _requests = _requests
          .where((request) => request.id != requestId)
          .toList();
      _wallTotal = math.max(0, _wallTotal - 1);
    }
    if (owned != null) {
      _mine = _mine.where((m) => m.id != requestId).toList();
      _availableNewPrayerIds.remove(requestId);
      if (_openRequestId == requestId) {
        _openRequestId = null;
        _tab = PrayerTab.history;
      }
    }

    final historyIndex = _history.indexWhere((h) => h.id == requestId);
    if (historyIndex >= 0) {
      final entry = _history[historyIndex];
      final rounds = [
        for (final round in entry.rounds)
          if (round.roundNumber == entry.round)
            round.copyWith(status: PrayerRoundStatus.cancelled)
          else
            round,
      ];
      _history = [
        for (var i = 0; i < _history.length; i++)
          if (i == historyIndex)
            entry.copyWith(hasActiveRound: false, rounds: rounds)
          else
            _history[i],
      ];
    } else if (owned != null) {
      _history = [..._history, _cancelledHistoryEntry(owned, cancelledAt)];
    }
    notifyListeners();
    if (refreshOnTabChange) {
      await _loadHistory(focusId: requestId);
    }
  }

  HistoryEntry _cancelledHistoryEntry(MyRequest request, DateTime cancelledAt) {
    final startedAt =
        request.roundStartedAt ??
        cancelledAt.subtract(
          Duration(hours: PrayerRequest.openHours - request.hoursLeft),
        );
    final expiresAt =
        request.expiresAt ??
        startedAt.add(const Duration(hours: PrayerRequest.openHours));
    final round = HistoryRound(
      id: request.roundId ?? '${request.id}-round-${request.round}',
      roundNumber: request.round,
      startedAt: startedAt,
      expiresAt: expiresAt,
      prayerCount: request.prayedCount,
      answeredAt: null,
      status: PrayerRoundStatus.cancelled,
      prayers: request.voices,
    );
    return HistoryEntry(
      id: request.id,
      title: request.title,
      answered: false,
      round: request.round,
      people: request.prayedCount,
      since: DateFormat('MMM d').format(startedAt.toLocal()),
      lastPosted: DateFormat('MMM d').format(startedAt.toLocal()),
      prayerIds: request.voices.map((voice) => voice.personId).toSet().toList(),
      rounds: [round],
      category: request.category,
      kind: request.kind,
      text: request.text,
      anonymous: request.anonymous,
    );
  }

  // History

  List<HistoryEntry> get history =>
      _history.map(_historyEntryForDisplay).whereType<HistoryEntry>().toList();
  bool get historyLoading => _historyLoading;
  bool get loadingMoreHistory => _loadingMoreHistory;
  bool get hasMoreHistory => _historyPage * _historyPageSize < _historyTotal;
  bool get historyErrorIsMore => _historyErrorIsMore;
  String? get historyError => _historyError;
  HistoryEntry historyById(String id) => _history.firstWhere((h) => h.id == id);

  Future<void> refreshHistory() => _loadHistory();

  Future<void> loadMoreHistory() => _loadHistory(append: true);

  Future<void> _loadHistory({
    bool notify = true,
    bool append = false,
    String? focusId,
  }) async {
    if (!_repository.supportsHistory) return;
    if ((_historyLoading && focusId == null) || (append && !hasMoreHistory)) {
      return;
    }
    final revision = _accountRevision;
    final token = ++_historyRequestToken;
    final page = append ? _historyPage + 1 : 1;
    _historyLoading = true;
    _loadingMoreHistory = append;
    _historyError = null;
    _historyErrorIsMore = false;
    if (notify) notifyListeners();
    try {
      final loadedItems = <HistoryEntry>[];
      var requestPage = page;
      late PrayerHistoryPage result;
      do {
        result = await _repository.fetchHistoryPage(
          page: requestPage,
          pageSize: _historyPageSize,
        );
        if (revision != _accountRevision || token != _historyRequestToken) {
          return;
        }
        loadedItems.addAll(result.items);
        final found = focusId == null
            ? loadedItems.any(_hasCompletedHistoryRound)
            : loadedItems.any((entry) => entry.id == focusId);
        if (found || result.page * result.pageSize >= result.total) {
          break;
        }
        requestPage = result.page + 1;
      } while (true);

      if (revision != _accountRevision || token != _historyRequestToken) {
        return;
      }

      final updatedHistory = append ? [..._history] : <HistoryEntry>[];
      for (final item in loadedItems) {
        final index = updatedHistory.indexWhere((entry) => entry.id == item.id);
        if (index < 0) {
          updatedHistory.add(item);
        } else {
          updatedHistory[index] = _mergeHistoryEntries(
            updatedHistory[index],
            item,
          );
        }
      }
      _history = updatedHistory;
      _historyTotal = result.total;
      _historyPage = result.page;
      _historyPageSize = result.pageSize;
    } catch (_) {
      if (revision != _accountRevision || token != _historyRequestToken) {
        return;
      }
      _historyError =
          'Could not load prayer history. Check your connection and retry.';
      _historyErrorIsMore = append;
    } finally {
      if (revision == _accountRevision && token == _historyRequestToken) {
        _historyLoading = false;
        _loadingMoreHistory = false;
        if (notify) notifyListeners();
      }
    }
  }

  bool _hasCompletedHistoryRound(HistoryEntry entry) =>
      entry.rounds.isEmpty ||
      entry.rounds.any((round) => round.status != PrayerRoundStatus.active);

  HistoryEntry? _historyEntryForDisplay(HistoryEntry entry) {
    if (entry.rounds.isEmpty) return entry.hasActiveRound ? null : entry;
    final completedRounds =
        entry.rounds
            .where((round) => round.status != PrayerRoundStatus.active)
            .toList()
          ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
    if (completedRounds.isEmpty) return null;
    final latest = completedRounds.last;
    return entry.copyWith(
      answered: latest.status == PrayerRoundStatus.answered,
      round: latest.roundNumber,
      rounds: completedRounds,
      hasActiveRound: entry.rounds.any(
        (round) => round.status == PrayerRoundStatus.active,
      ),
      postedToday: false,
      lastPosted: DateFormat('MMM d').format(latest.startedAt.toLocal()),
    );
  }

  HistoryEntry _mergeHistoryEntries(
    HistoryEntry existing,
    HistoryEntry incoming,
  ) {
    final byRoundNumber = <int, HistoryRound>{
      for (final oldRound in existing.rounds) oldRound.roundNumber: oldRound,
      for (final newRound in incoming.rounds) newRound.roundNumber: newRound,
    };
    final rounds = byRoundNumber.values.toList()
      ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
    final latest = rounds.isEmpty ? null : rounds.last;
    return incoming.copyWith(
      round: latest?.roundNumber ?? math.max(existing.round, incoming.round),
      answered:
          latest?.status == PrayerRoundStatus.answered ||
          (latest == null && incoming.answered),
      rounds: rounds,
      hasActiveRound:
          rounds.any((round) => round.status == PrayerRoundStatus.active) ||
          (rounds.isEmpty &&
              (existing.hasActiveRound || incoming.hasActiveRound)),
      people: math.max(existing.people, incoming.people),
      prayerIds: {...existing.prayerIds, ...incoming.prayerIds}.toList(),
    );
  }

  void _updateHistory(String id, HistoryEntry Function(HistoryEntry) change) {
    _history = [for (final h in _history) h.id == id ? change(h) : h];
    notifyListeners();
  }

  /// Reposts a past request for another 24 hours as its next round.
  Future<void> prayAgain(
    String historyId, {
    required String authorName,
    required String place,
  }) => _editingWall(
    () => _prayAgain(historyId, authorName: authorName, place: place),
  );

  Future<void> _prayAgain(
    String historyId, {
    required String authorName,
    required String place,
  }) async {
    final revision = _accountRevision;
    final entry = historyById(historyId);
    final request = await _repository.prayAgain(
      historyId,
      round: entry.round + 1,
      authorName: authorName,
      place: place,
    );
    if (revision != _accountRevision) return;
    _requests = _orderedWall([
      request,
      ..._requests.where((existing) => existing.id != request.id),
    ]);
    if (request.id == historyId) {
      try {
        final mine = await _repository.fetchMyRequests();
        if (revision != _accountRevision) return;
        _setMyRequests(mine);
      } catch (_) {
        // The round creation already succeeded; keep that success visible even if refresh fails.
      }
    }
    final startedAt = request.roundStartedAt;
    final expiresAt = request.expiresAt;
    final newRound =
        request.roundId == null || startedAt == null || expiresAt == null
        ? null
        : HistoryRound(
            id: request.roundId!,
            roundNumber: request.round,
            startedAt: startedAt,
            expiresAt: expiresAt,
            prayerCount: request.prayedCount,
            answeredAt: null,
            status: PrayerRoundStatus.active,
            prayers: request.voices,
          );
    _updateHistory(
      historyId,
      (h) => h.copyWith(
        round: request.round,
        postedToday: true,
        lastPosted: 'Today',
        rounds: newRound == null
            ? h.rounds
            : [
                for (final round in h.rounds)
                  if (round.id != newRound.id) round,
                newRound,
              ],
      ),
    );
  }

  // Love gifts

  /// Everyone who prayed for one of your requests (open or past), in all its rounds.
  GiftTarget giftTarget(String requestId) {
    for (final m in _mine) {
      if (m.id == requestId) {
        return GiftTarget(
          id: m.id,
          title: m.title,
          people: m.prayedCount,
          rounds: 1,
        );
      }
    }
    final h = historyById(requestId);
    return GiftTarget(
      id: h.id,
      title: h.title,
      people: h.people,
      rounds: h.round,
    );
  }

  void markGifted(String requestId) {
    if (_mine.any((m) => m.id == requestId)) {
      _updateMine(requestId, (m) => m.copyWith(gifted: true));
    } else {
      _updateHistory(requestId, (h) => h.copyWith(gifted: true));
    }
  }
}
