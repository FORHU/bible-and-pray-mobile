import 'dart:math' as math;

import '../../../shared/loadable_store.dart';
import '../../../shared/scene.dart';
import '../api/prayer_repository.dart';
import '../models/prayer_request.dart';

enum PrayerTab { wall, mine, history }

/// The prayer wall, your open requests (with every voice that prayed) and your history.
class PrayerStore extends LoadableStore {
  PrayerStore(this._repository);

  /// To keep the wall fair, each person can have this many requests open at once.
  static const maxOpenRequests = 3;

  final PrayerRepository _repository;

  List<PrayerRequest> _requests = const [];
  List<MyRequest> _mine = const [];
  List<HistoryEntry> _history = const [];
  final Set<String> _prayed = {};
  PrayerTab _tab = PrayerTab.wall;
  String? _openRequestId;

  @override
  Future<void> fetch() async {
    final (requests, mine, history) = await (
      _repository.fetchOpenRequests(),
      _repository.fetchMyRequests(),
      _repository.fetchHistory(),
    ).wait;
    _requests = requests;
    _mine = mine;
    _history = history;
  }

  // Navigation within the Prayers screen. Home's tiles can switch it before navigating.

  PrayerTab get tab => _tab;

  /// One of your requests shown on its own page (under For me), or null for the list.
  String? get openRequestId => _openRequestId;

  void showTab(PrayerTab tab) {
    if (tab == _tab && _openRequestId == null) return;
    _tab = tab;
    _openRequestId = null;
    notifyListeners();
  }

  void openMyRequest(String id) {
    _tab = PrayerTab.mine;
    _openRequestId = id;
    notifyListeners();
  }

  void closeMyRequest() => showTab(PrayerTab.mine);

  // The wall

  List<PrayerRequest> get requests => _requests;

  /// Requests that still take prayers.
  int get openCount => _requests.where((r) => !r.isFull).length;

  /// Requests you could pray for right now.
  int get prayableCount => _requests.where((r) => !r.isFull && !hasPrayed(r.id)).length;

  PrayerRequest requestById(String id) => _requests.firstWhere((r) => r.id == id);

  bool hasPrayed(String requestId) => _prayed.contains(requestId);

  /// Everyone who prayed, you included once you have, never past the cap.
  int prayedCount(PrayerRequest request) =>
      math.min(PrayerRequest.maxPrayers, request.prayedCount + (hasPrayed(request.id) ? 1 : 0));

  Future<void> pray(String requestId, Duration length) async {
    if (hasPrayed(requestId) || requestById(requestId).isFull) return;
    _prayed.add(requestId);
    notifyListeners();
    await _repository.sendPrayer(requestId, length);
  }

  // Your requests

  /// New prayers first, then the most hours left.
  List<MyRequest> get myRequests {
    final list = [..._mine];
    list.sort((a, b) {
      final byNew = (b.newCount > 0 ? 1 : 0) - (a.newCount > 0 ? 1 : 0);
      return byNew != 0 ? byNew : b.hoursLeft.compareTo(a.hoursLeft);
    });
    return list;
  }

  MyRequest myRequestById(String id) => _mine.firstWhere((m) => m.id == id);
  int get newPrayerCount => _mine.fold(0, (sum, m) => sum + m.newCount);
  bool get canPost => _mine.length < maxOpenRequests;

  /// The voices you have not heard yet.
  List<VoicePrayer> newVoices(MyRequest request) => request.voices.take(request.newCount).toList();

  void _updateMine(String id, MyRequest Function(MyRequest) change) {
    _mine = [for (final m in _mine) m.id == id ? change(m) : m];
    notifyListeners();
  }

  /// You played the prayer at [voiceIndex]; if it was new, one fewer is new.
  void heardPrayer(String requestId, int voiceIndex) {
    final request = myRequestById(requestId);
    if (!request.isNew(voiceIndex)) return;
    _updateMine(requestId, (m) => m.copyWith(newCount: math.max(0, m.newCount - 1)));
  }

  void heardAll(String requestId) {
    if (myRequestById(requestId).newCount == 0) return;
    _updateMine(requestId, (m) => m.copyWith(newCount: 0));
  }

  void heardAllNew() {
    if (newPrayerCount == 0) return;
    _mine = [for (final m in _mine) m.copyWith(newCount: 0)];
    notifyListeners();
  }

  Future<void> postRequest({
    required String title,
    required RequestKind kind,
    required bool anonymous,
    required String authorName,
    required String place,
    String? text,
    Duration? length,
  }) async {
    final request = await _repository.postRequest(
      title: title,
      kind: kind,
      anonymous: anonymous,
      authorName: authorName,
      place: place,
      text: text,
      length: length,
    );
    _requests = [request, ..._requests];
    _mine = [
      ..._mine,
      MyRequest(
        id: request.id,
        kind: kind,
        title: title,
        anonymous: anonymous,
        text: text,
        prayedCount: 0,
        newCount: 0,
        hoursLeft: request.hoursLeft,
        voices: const [],
        artwork: Scene.lake,
      ),
    ];
    _tab = PrayerTab.wall;
    _openRequestId = null;
    notifyListeners();
  }

  /// "God answered", on an open request or one in your history.
  Future<void> markAnswered(String requestId) async {
    await _repository.markAnswered(requestId);
    if (_mine.any((m) => m.id == requestId)) {
      _updateMine(requestId, (m) => m.copyWith(answered: true));
    } else {
      _updateHistory(requestId, (h) => h.copyWith(answered: true));
    }
  }

  // History

  List<HistoryEntry> get history => _history;
  HistoryEntry historyById(String id) => _history.firstWhere((h) => h.id == id);

  void _updateHistory(String id, HistoryEntry Function(HistoryEntry) change) {
    _history = [for (final h in _history) h.id == id ? change(h) : h];
    notifyListeners();
  }

  /// Reposts a past request for another 24 hours as its next round.
  Future<void> prayAgain(
    String historyId, {
    required String title,
    required String authorName,
    required String place,
    Duration? update,
  }) async {
    final entry = historyById(historyId);
    final request = await _repository.prayAgain(
      historyId,
      title: title,
      round: entry.round + 1,
      authorName: authorName,
      place: place,
      update: update,
    );
    _requests = [request, ..._requests];
    _updateHistory(
      historyId,
      (h) => h.copyWith(title: title, round: request.round, postedToday: true, lastPosted: 'Today'),
    );
  }

  // Love gifts

  /// Everyone who prayed for one of your requests (open or past), in all its rounds.
  GiftTarget giftTarget(String requestId) {
    for (final m in _mine) {
      if (m.id == requestId) return GiftTarget(id: m.id, title: m.title, people: m.prayedCount, rounds: 1);
    }
    final h = historyById(requestId);
    return GiftTarget(id: h.id, title: h.title, people: h.people, rounds: h.round);
  }

  void markGifted(String requestId) {
    if (_mine.any((m) => m.id == requestId)) {
      _updateMine(requestId, (m) => m.copyWith(gifted: true));
    } else {
      _updateHistory(requestId, (h) => h.copyWith(gifted: true));
    }
  }
}
