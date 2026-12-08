import 'dart:async';

import '../../../app/api/api_exception.dart';
import '../../../shared/people.dart';
import '../../../shared/scene.dart';
import 'circle_repository.dart';
import 'sample_circles.dart';

export 'circle_repository.dart';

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

  final Duration latency;
  final List<Circle> _circles = [];
  final Map<String, List<_Invite>> _invites = {};
  int _nextInviteId = 0;
  int _nextCircleId = 0;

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
    if (index == -1) throw const NotFound('Circle not found.', 'circle_not_found');
    return _circles[index];
  }

  CirclePage _slice(List<Circle> all, int page, int pageSize) {
    final start = (page - 1) * pageSize;
    final items = start >= all.length ? const <Circle>[] : all.skip(start).take(pageSize).toList();
    return CirclePage(items: items, total: all.length, page: page, pageSize: pageSize);
  }

  @override
  Future<CirclePage> fetchMyCircles({int page = 1, int pageSize = 20}) =>
      _respond(() => _slice(_circles.where((c) => c.joined).toList(), page, pageSize));

  @override
  Future<CirclePage> discover({String q = '', int page = 1, int pageSize = 20}) => _respond(() {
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
    if (index == -1) throw const NotFound('Circle not found.', 'circle_not_found');
    final circle = _circles[index];
    if (circle.joined) return CircleJoinResult(circle: circle, joined: false);
    final joined = circle.copyWith(joined: true, role: CircleRole.member);
    _circles[index] = joined;
    return CircleJoinResult(circle: joined, joined: true);
  });

  @override
  Future<void> leave(String id) => _respond(() {
    final index = _indexOf(id);
    if (index == -1) throw const NotFound('Circle not found.', 'circle_not_found');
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
    throw const NotFound('This invitation code is invalid or unavailable.', 'invite_invalid');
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
  Future<void> revokeInvite({required String circleId, required String inviteId}) => _respond(() {
    final invite = _invites[circleId]?.where((i) => i.id == inviteId).firstOrNull;
    if (invite != null) invite.active = false;
  });

  @override
  Future<CircleMembersPage> fetchMembers({
    required String circleId,
    int page = 1,
    int pageSize = 20,
  }) => _respond(() {
    final circle = _find(circleId);
    final members = [
      if (circle.role != null)
        CircleMember(userId: 'me', displayName: 'You', role: circle.role!, joinedAt: DateTime.now()),
      for (final id in circle.memberIds)
        CircleMember(
          userId: id,
          displayName: personById(id).name,
          role: CircleRole.member,
          joinedAt: DateTime.now(),
        ),
    ];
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
    if (index == -1) throw const NotFound('Circle not found.', 'circle_not_found');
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

  static String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_';
    final seed = DateTime.now().microsecondsSinceEpoch;
    return List.generate(43, (i) => chars[(seed + i * 7) % chars.length]).join();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
