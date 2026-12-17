import 'dart:async';

import '../../../app/api/api_exception.dart';
import '../../../shared/people.dart';
import '../../../shared/scene.dart';
import '../../bible/api/mock_bible_data.dart';
import 'circle_repository.dart';
import 'sample_circles.dart';

export 'circle_repository.dart';

/// Which member of a Circle outranks "member", besides the viewer's own role: Pastor Ben runs
/// Davao Victory Church day to day, matching the prototype's screenshots. Every other member of
/// every circle is a plain member.
const _memberRoleOverrides = <String, Map<String, CircleRole>>{
  'c1': {'p5': CircleRole.admin},
};

/// Verses each example person has personally voiced this round, for the Members tab. One global
/// map, not one per circle: the prototype shows Maria Santos at the same count (16) in both circles
/// she belongs to.
const _versesReadByPersonId = <String, int>{
  'p0': 16, // Maria Santos
  'p1': 23, // Kim Ji-hoon
  'p2': 30, // Lola Remedios
  'p3': 37, // Joshua Reyes
  'p4': 14, // Anna Müller
  'p5': 11, // Pastor Ben
  'p6': 18, // Grace Lim
  'p7': 25, // Tito Ramon
};

/// "You", in the example data: not one of `mockPeople`, so not in the map above.
const _meVersesRead = 23;

/// Genesis alone has a nonzero count, since the prototype's circles have each barely started their
/// current round: Davao Victory Church (round 4) further along than Santos Family (round 1).
const _genesisVersesReadByCircle = <String, int>{'c1': 248, 'c2': 21};

class _Invite {
  _Invite({
    required this.id,
    required this.code,
    required this.type,
    this.expiresAt,
    int? maxUses,
  }) : maxUses = maxUses ?? (type == CircleInviteType.singleUse ? 1 : null);

  final String id;
  final String code;
  final CircleInviteType type;
  final DateTime? expiresAt;
  final int? maxUses;
  bool active = true;
  int uses = 0;

  bool get usable =>
      active &&
      (expiresAt == null || expiresAt!.isAfter(DateTime.now())) &&
      (maxUses == null || uses < maxUses!);
}

/// Serves the prototype's example circles from in-memory state, with a couple of additional
/// public circles seeded only here so Discover and joining have something to show. Nothing is
/// persisted between app launches; every call behaves like a network round trip with [latency].
class MockCircleRepository implements CircleRepository {
  MockCircleRepository({this.latency = const Duration(milliseconds: 250)}) {
    _circles.addAll(sampleCircles);
    _circles.addAll(_discoverSeed);
  }

  final _selections = <String, CircleReadingSelection>{};

  Circle _readingCircle(String id) {
    final circle = _find(id);
    if (!circle.joined || circle.status == CircleStatus.suspended) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    return circle;
  }

  @override
  Future<CircleReadingSelection?> fetchReadingSelection(String circleId) => _respond(() {
    _readingCircle(circleId);
    return _selections[circleId];
  });

  @override
  Future<CircleReadingSelection> setReadingSelection(String circleId, CircleReadingReference reference) => _respond(() {
    final circle = _readingCircle(circleId);
    if (circle.status != CircleStatus.active) throw const Conflict('Circle archived.', 'circle_unavailable');
    if (circle.role != CircleRole.owner && circle.role != CircleRole.admin) {
      throw const Forbidden('Manager required.', 'circle_forbidden');
    }
    return _selections[circleId] = CircleReadingSelection(reference: reference, setterId: 'me',
        setterName: 'You', setAt: DateTime.now().toUtc(), readCount: 0);
  });

  final Duration latency;
  final List<Circle> _circles = [];
  final Map<String, List<_Invite>> _invites = {};
  int _nextInviteId = 0;
  int _nextCircleId = 0;

  /// Each circle's own prayer board, seeded once and mutated by [postPrayerRequest], [prayFor] and
  /// [toggleSaved]. Nothing here is loaded, persisted or shared: a fresh session starts over, the
  /// same as every other example circle state.
  final Map<String, List<CirclePrayerRequest>> _prayerRequests = {
    'c1': [
      CirclePrayerRequest(
        id: 'c1-prayer-1',
        circleId: 'c1',
        authorName: 'Pastor Ben',
        place: 'Manila',
        title: 'Strength for Pastor Ben this Sunday',
        hasVoice: true,
        voiceSeconds: 38,
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        day: 1,
        hoursLeft: 16,
        prayedCount: 8,
      ),
    ],
    'c2': [
      CirclePrayerRequest(
        id: 'c2-prayer-1',
        circleId: 'c2',
        authorName: 'Grace Lim',
        place: 'Singapore',
        title: "Tita Grace's visa interview",
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        day: 1,
        hoursLeft: 20,
        prayedCount: 3,
      ),
    ],
  };
  int _nextPrayerRequestId = 0;

  static final _discoverSeed = [
    const Circle(
      id: 'c4',
      name: 'Cebu Grace Fellowship',
      visibility: CircleVisibility.public,
      language: 'English',
      place: 'Cebu',
      country: 'Philippines',
      scene: Scene.dusk,
      versesVoiced: 4300,
      timesFinished: 0,
      memberIds: ['p3', 'p7'],
      joined: false,
      role: null,
    ),
    const Circle(
      id: 'c5',
      name: 'Onnuri Youth Circle',
      visibility: CircleVisibility.public,
      language: 'Korean',
      place: 'Seoul',
      country: 'South Korea',
      scene: Scene.lake,
      versesVoiced: 600,
      timesFinished: 0,
      memberIds: ['p1'],
      joined: false,
      role: null,
    ),
  ];

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  int _indexOf(String id) => _circles.indexWhere((c) => c.id == id);

  Circle _find(String id) {
    final index = _indexOf(id);
    if (index == -1) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    return _circles[index];
  }

  CirclePage _slice(List<Circle> all, int page, int pageSize) {
    final start = (page - 1) * pageSize;
    final items = start >= all.length
        ? const <Circle>[]
        : all.skip(start).take(pageSize).toList();
    return CirclePage(
      items: items,
      total: all.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<CirclePage> fetchMyCircles({int page = 1, int pageSize = 20}) =>
      _respond(
        () => _slice(_circles.where((c) => c.joined).toList(), page, pageSize),
      );

  @override
  Future<CirclePage> discover({
    String q = '',
    int page = 1,
    int pageSize = 20,
  }) => _respond(() {
    final term = q.trim().toLowerCase();
    final found = _circles
        .where((c) => c.visibility == CircleVisibility.public)
        .where((c) => term.isEmpty || c.name.toLowerCase().contains(term))
        .toList();
    return _slice(found, page, pageSize);
  });

  @override
  Future<Circle> create({
    required String name,
    String? description,
    required CircleVisibility visibility,
    String? language,
    String? country,
  }) => _respond(() {
    final id = 'mock-circle-${_nextCircleId++}';
    final circle = Circle(
      id: id,
      name: name,
      description: description,
      visibility: visibility,
      language: language ?? '',
      country: country ?? '',
      scene: sceneForId(id),
      role: CircleRole.owner,
      joined: true,
    );
    _circles.insert(0, circle);
    return circle;
  });

  @override
  Future<Circle> fetchDetail(String id) => _respond(() => _find(id));

  @override
  Future<CircleJoinResult> joinPublic(String id) => _respond(() {
    final index = _indexOf(id);
    if (index == -1) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    final circle = _circles[index];
    if (circle.joined) return CircleJoinResult(circle: circle, joined: false);
    final joined = circle.copyWith(joined: true, role: CircleRole.member);
    _circles[index] = joined;
    return CircleJoinResult(circle: joined, joined: true);
  });

  @override
  Future<void> leave(String id) => _respond(() {
    final index = _indexOf(id);
    if (index == -1) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    final circle = _circles[index];
    if (circle.role == CircleRole.owner) {
      throw const Conflict(
        'Transfer Circle ownership before leaving.',
        'owner_transfer_required',
      );
    }
    _circles[index] = circle.copyWith(joined: false, role: null);
  });

  @override
  Future<CircleJoinResult> redeemInvite(String code) => _respond(() {
    for (final entry in _invites.entries) {
      final invite = entry.value.where((i) => i.code == code).firstOrNull;
      if (invite == null) continue;
      if (!invite.usable) {
        throw const NotFound(
          'This invitation code is invalid or unavailable.',
          'invite_invalid',
        );
      }
      final index = _indexOf(entry.key);
      if (index == -1) continue;
      final circle = _circles[index];
      if (circle.joined) return CircleJoinResult(circle: circle, joined: false);
      invite.uses++;
      final joined = circle.copyWith(joined: true, role: CircleRole.member);
      _circles[index] = joined;
      return CircleJoinResult(circle: joined, joined: true);
    }
    throw const NotFound(
      'This invitation code is invalid or unavailable.',
      'invite_invalid',
    );
  });

  @override
  Future<CircleInvite> createInvite({
    required String circleId,
    required CircleInviteType type,
    DateTime? expiresAt,
    int? maxUses,
    bool rotate = false,
  }) => _respond(() {
    _find(circleId);
    final list = _invites.putIfAbsent(circleId, () => []);
    if (rotate) {
      for (final invite in list) {
        invite.active = false;
      }
    }
    final invite = _Invite(
      id: 'mock-invite-${_nextInviteId++}',
      code: _generateCode(),
      type: type,
      expiresAt: expiresAt,
      maxUses: maxUses,
    );
    list.add(invite);
    return CircleInvite(
      id: invite.id,
      code: invite.code,
      type: invite.type,
      expiresAt: invite.expiresAt,
      maxUses: invite.maxUses,
    );
  });

  @override
  Future<void> revokeInvite({
    required String circleId,
    required String inviteId,
  }) => _respond(() {
    final invite = _invites[circleId]
        ?.where((i) => i.id == inviteId)
        .firstOrNull;
    if (invite != null) invite.active = false;
  });

  @override
  Future<CircleMembersPage> fetchMembers({
    required String circleId,
    int page = 1,
    int pageSize = 20,
  }) => _respond(() {
    final circle = _find(circleId);
    final overrides = _memberRoleOverrides[circleId] ?? const {};
    // "You" goes last, before sorting: an elevated role still floats you to the top (Santos
    // Family's admin), but an ordinary member stays wherever insertion order puts you (after every
    // named member, matching Davao Victory Church's screenshot).
    final unsorted = [
      for (final id in circle.memberIds)
        CircleMember(
          userId: id,
          displayName: personById(id).name,
          role: overrides[id] ?? CircleRole.member,
          joinedAt: DateTime.now(),
          versesRead: _versesReadByPersonId[id],
        ),
      if (circle.role != null)
        CircleMember(
          userId: 'me',
          displayName: 'You',
          role: circle.role!,
          joinedAt: DateTime.now(),
          versesRead: _meVersesRead,
        ),
    ];
    int rank(CircleRole role) => switch (role) {
      CircleRole.owner => 0,
      CircleRole.admin => 1,
      CircleRole.member => 2,
    };
    // `List.sort` is not stable, so the original (insertion) order is carried along explicitly as
    // a tiebreaker, rather than relying on one.
    final indexed = unsorted.indexed.toList()
      ..sort((a, b) {
        final byRank = rank(a.$2.role).compareTo(rank(b.$2.role));
        return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
      });
    final members = [for (final (_, member) in indexed) member];
    final start = (page - 1) * pageSize;
    final items = start >= members.length
        ? const <CircleMember>[]
        : members.skip(start).take(pageSize).toList();
    return CircleMembersPage(
      items: items,
      page: page,
      pageSize: pageSize,
      hasMore: start + items.length < members.length,
    );
  });

  @override
  Future<Circle> update({
    required String circleId,
    required String name,
    String description = '',
    required CircleVisibility visibility,
    String language = '',
    String country = '',
  }) => _respond(() {
    final index = _indexOf(circleId);
    if (index == -1) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    final updated = _circles[index].copyWith(
      name: name,
      description: description.isEmpty ? null : description,
      visibility: visibility,
      language: language,
      country: country,
    );
    _circles[index] = updated;
    return updated;
  });

  @override
  Future<List<CircleMilestone>> fetchRecentMilestones() => _respond(
    () => [
      CircleMilestone(
        id: 'milestone-c1-round-3',
        circleId: 'c1',
        circleName: 'Davao Victory Church',
        message: 'Our Bible was finished for the 3rd time. Round 4 has begun.',
        occurredAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ],
  );

  @override
  Future<List<CircleBookProgress>> fetchBookProgress(String circleId) => _respond(() {
    _find(circleId);
    final genesisVerses = _genesisVersesReadByCircle[circleId] ?? 0;
    return [
      for (var i = 0; i < MockBibleData.canon.length; i++)
        CircleBookProgress(
          bookId: MockBibleData.canon[i].$1.toLowerCase().replaceAll(' ', ''),
          name: MockBibleData.canon[i].$1,
          order: i + 1,
          chapters: MockBibleData.canon[i].$3,
          totalVerses: MockBibleData.canon[i].$4,
          // The circles have each barely started their current round: only Genesis has any
          // voicing to show yet, matching the prototype's screenshots.
          versesRead: i == 0 ? genesisVerses : 0,
        ),
    ];
  });

  @override
  Future<CircleUpdatePage> fetchPrayerUpdates(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) => _respond(() {
    _find(circleId);
    final all = switch (circleId) {
      'c1' => [
        CircleUpdate(
          kind: CircleUpdateKind.prayerAsked,
          personName: 'Pastor Ben',
          message: 'Strength for Pastor Ben this Sunday',
          occurredAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        CircleUpdate(
          kind: CircleUpdateKind.prayerAnswered,
          personName: 'Joshua Reyes',
          message: "Maria's request",
          occurredAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
      ],
      'c2' => [
        CircleUpdate(
          kind: CircleUpdateKind.prayerAsked,
          personName: 'Grace Lim',
          message: "Tita Grace's visa interview",
          occurredAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
      _ => const <CircleUpdate>[],
    };
    final slice = _pageSlice(all, page, pageSize);
    return CircleUpdatePage(items: slice, total: all.length, page: page, pageSize: pageSize);
  });

  @override
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) => _respond(() {
    _find(circleId);
    final all = _prayerRequests[circleId] ?? const <CirclePrayerRequest>[];
    final slice = _pageSlice(all, page, pageSize);
    return CirclePrayerPage(items: slice, total: all.length, page: page, pageSize: pageSize);
  });

  /// Slices [all] the way a paginated endpoint would, so the example data exercises the same
  /// load-more path the live API will.
  static List<T> _pageSlice<T>(List<T> all, int page, int pageSize) {
    final start = (page - 1) * pageSize;
    if (start >= all.length) {
      return List<T>.unmodifiable(<T>[]);
    }
    return List<T>.unmodifiable(all.skip(start).take(pageSize));
  }

  @override
  Future<CirclePrayerRequest> postPrayerRequest({required String circleId, required String title}) =>
      _respond(() {
        _find(circleId);
        final request = CirclePrayerRequest(
          id: 'mock-circle-prayer-${_nextPrayerRequestId++}',
          circleId: circleId,
          authorName: 'You',
          mine: true,
          place: '',
          title: title,
          createdAt: DateTime.now(),
          day: 1,
          hoursLeft: 24,
        );
        final list = _prayerRequests.putIfAbsent(circleId, () => []);
        list.insert(0, request);
        return request;
      });

  @override
  bool get supportsPrayerActions => true;

  CirclePrayerRequest _updateRequest(
    String circleId,
    String requestId,
    CirclePrayerRequest Function(CirclePrayerRequest) update,
  ) {
    final list = _prayerRequests[circleId];
    final index = list?.indexWhere((r) => r.id == requestId) ?? -1;
    if (list == null || index < 0) {
      throw const NotFound('Prayer request not found.', 'circle_prayer_request_not_found');
    }
    return list[index] = update(list[index]);
  }

  @override
  Future<CirclePrayResult> prayFor({required String circleId, required String requestId}) => _respond(() {
    final row = _updateRequest(circleId, requestId, (r) {
      if (r.mine) throw const Forbidden('You cannot pray for your own request.', 'circle_prayer_own_request');
      return r.prayedByMe ? r : r.copyWith(prayedByMe: true, prayedCount: r.prayedCount + 1);
    });
    return (prayedCount: row.prayedCount, prayedByMe: row.prayedByMe);
  });

  @override
  Future<bool> toggleSaved({required String circleId, required String requestId}) => _respond(() {
    return _updateRequest(circleId, requestId, (r) => r.copyWith(savedByMe: !r.savedByMe)).savedByMe;
  });

  @override
  Future<CirclePrayerRequest> markAnswered({required String circleId, required String requestId}) =>
      _respond(() => _updateRequest(circleId, requestId, (request) {
        if (!request.mine) {
          throw const Forbidden('Only the author can mark this request answered.', 'circle_prayer_not_author');
        }
        if (request.status == CirclePrayerStatus.answered) return request;
        return request.copyWith(status: CirclePrayerStatus.answered, answeredAt: DateTime.now().toUtc());
      }));

  @override
  Future<void> removeMember({required String circleId, required String userId}) => _respond(() {
    final index = _indexOf(circleId);
    if (index == -1) {
      throw const NotFound('Circle not found.', 'circle_not_found');
    }
    final circle = _circles[index];
    _circles[index] = circle.copyWith(
      memberIds: circle.memberIds.where((id) => id != userId).toList(),
    );
  });

  static String _generateCode() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
    final seed = DateTime.now().microsecondsSinceEpoch;
    return List.generate(
      43,
      (i) => chars[(seed + i * 7) % chars.length],
    ).join();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
