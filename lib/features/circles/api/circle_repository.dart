import '../models/circle.dart';

export '../models/circle.dart';

/// One page of Circles, as `GET /v1/circles` and `GET /v1/circles/discover` return it.
class CirclePage {
  const CirclePage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<Circle> items;
  final int total;
  final int page;
  final int pageSize;
}

/// One row of a Circle's member list: only what bible-and-pray-api's member responses ever carry
/// (user id, display name, role, join time). Never a member count.
class CircleMember {
  const CircleMember({
    required this.userId,
    required this.displayName,
    required this.role,
    required this.joinedAt,
  });

  final String userId;
  final String displayName;
  final CircleRole role;
  final DateTime joinedAt;
}

/// A page of a Circle's members. Deliberately has no `total`, so nothing here can expose a member
/// count; `hasMore` is how a caller knows whether to ask for another page.
class CircleMembersPage {
  const CircleMembersPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  final List<CircleMember> items;
  final int page;
  final int pageSize;
  final bool hasMore;
}

/// What joining a Circle (directly, or by redeeming an invitation) returns: the Circle as it now
/// stands, and whether this call actually joined you (false when you already belonged).
class CircleJoinResult {
  const CircleJoinResult({required this.circle, required this.joined});

  final Circle circle;
  final bool joined;
}

/// How many times an invitation code can be redeemed.
enum CircleInviteType { reusable, singleUse }

/// An invitation to a private Circle. The raw [code] is only ever returned once, by the call that
/// created or rotated it.
class CircleInvite {
  const CircleInvite({
    required this.id,
    required this.code,
    required this.type,
    this.expiresAt,
    this.maxUses,
  });

  final String id;
  final String code;
  final CircleInviteType type;
  final DateTime? expiresAt;
  final int? maxUses;
}

/// Circle membership and access: lists, creation, joining (public or by invitation code), leaving,
/// invitation management, member listing and settings updates.
///
/// Mirrors bible-and-pray-api's Phase 1 Circles contract one method at a time (see that repo's
/// `docs/CIRCLES_API.md`). That phase has no role-promotion, member-removal, ownership-transfer,
/// archive or suspension endpoint, and tracks no Circle Bible progress, so no method here offers
/// them. [ApiCircleRepository] talks to the live API; [MockCircleRepository] serves the
/// prototype's example circles.
abstract interface class CircleRepository {
  /// Circles you belong to, including archived ones you already belong to.
  Future<CirclePage> fetchMyCircles({int page = 1, int pageSize = 20});

  /// Active public Circles whose name contains [q] (every active public Circle when [q] is empty).
  Future<CirclePage> discover({String q = '', int page = 1, int pageSize = 20});

  /// Creates a Circle. The caller becomes its owner.
  Future<Circle> create({
    required String name,
    String? description,
    required CircleVisibility visibility,
    String? language,
    String? country,
  });

  /// A Circle's own details: public Circles for anyone, private or archived ones for members only.
  Future<Circle> fetchDetail(String id);

  /// Joins an active public Circle immediately. Idempotent: joining again just confirms membership.
  Future<CircleJoinResult> joinPublic(String id);

  /// Leaves a Circle you are not the owner of. History is kept; you can rejoin a public Circle, or
  /// a private one with a fresh invitation.
  Future<void> leave(String id);

  /// Redeems a private Circle's invitation code.
  Future<CircleJoinResult> redeemInvite(String code);

  /// Creates a private Circle invitation. Owner/admin only. [rotate] revokes the Circle's earlier
  /// invitations first.
  Future<CircleInvite> createInvite({
    required String circleId,
    required CircleInviteType type,
    DateTime? expiresAt,
    int? maxUses,
    bool rotate = false,
  });

  /// Revokes one invitation. Owner/admin only.
  Future<void> revokeInvite({required String circleId, required String inviteId});

  /// A page of a Circle's members. Active members only.
  Future<CircleMembersPage> fetchMembers({
    required String circleId,
    int page = 1,
    int pageSize = 20,
  });

  /// Updates a Circle's name, description, visibility, language and/or country. Owner/admin only.
  /// [description], [language] and [country] clear the field when passed empty.
  Future<Circle> update({
    required String circleId,
    required String name,
    String description = '',
    required CircleVisibility visibility,
    String language = '',
    String country = '',
  });
}
