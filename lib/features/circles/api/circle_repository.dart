import '../models/circle.dart';
import '../models/circle_experience.dart';

export '../models/circle.dart';
export '../models/circle_experience.dart';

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
    this.versesRead,
  });

  final String userId;
  final String displayName;
  final CircleRole role;
  final DateTime joinedAt;

  /// Verses this member has personally voiced, for the Members tab. Null for a Circle loaded from
  /// the API: Phase 1 tracks no per-Circle Bible activity at all (see [Circle.percent]'s note).
  final int? versesRead;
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

/// A Circle finishing a round of its own Bible ("Our Bible was finished for the 3rd time. Round 4
/// has begun."), for the Home feed's All tab. Phase 1 tracks no per-Circle Bible progress (see the
/// interface note below), so this is mock data only until that exists.
class CircleMilestone {
  const CircleMilestone({
    required this.id,
    required this.circleId,
    required this.circleName,
    required this.message,
    required this.occurredAt,
  });

  final String id;
  final String circleId;
  final String circleName;
  final String message;
  final DateTime occurredAt;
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
/// Mirrors bible-and-pray-api's Circles contract one method at a time (see that repo's
/// `docs/CIRCLES_API.md`). It still has no role-promotion, ownership-transfer, archive or
/// suspension endpoint, and tracks no Circle Bible progress, so no method here offers them.
/// [ApiCircleRepository] talks to the live API; [MockCircleRepository] serves the prototype's
/// example circles.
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
  Future<void> revokeInvite({
    required String circleId,
    required String inviteId,
  });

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

  /// Recent round-finished milestones for Circles you belong to, newest first, for the Home
  /// feed. Mock data only for now; the live API returns none (see [CircleMilestone]).
  Future<List<CircleMilestone>> fetchRecentMilestones();

  /// Every book's collective progress in the Circle's current round, in canon order. Empty when
  /// progress is not tracked (always empty for a Circle loaded from the API; see [Circle.percent]).
  Future<List<CircleBookProgress>> fetchBookProgress(String circleId);

  /// One page of the Circle's own activity feed for its Updates tab, newest first.
  ///
  /// Verse-readings are not part of this: they come from [BibleStore.recentReadings], filtered to
  /// this Circle's members. Backed by `GET /v1/circles/:id/updates`, which paginates; the live
  /// implementation still answers with an empty page until that milestone lands.
  Future<CircleUpdatePage> fetchPrayerUpdates(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  });

  /// One page of a Circle's own prayer requests, in the order the board serves them (newest
  /// first). Backed by `GET /v1/circles/:id/prayers`, for a Circle's active members only.
  ///
  /// [page] is sent on every call rather than defaulted on the wire: the endpoint requires it.
  /// [pageSize] is capped at 50 by the API and defaults to 20 there as it does here.
  ///
  /// Throws [NotFound] (`circle_not_found`) for a Circle you cannot see or are no longer an active
  /// member of — the API answers the same way for both, on purpose.
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  });

  /// Posts a new request to the Circle's own board and returns it as created, so a caller can
  /// show it without re-reading the page. Backed by `POST /v1/circles/:id/prayers`.
  ///
  /// [title] must be non-empty once trimmed and at most [circlePrayerTitleMax] characters; the API
  /// enforces exactly that and answers [BadRequest] (`invalid_request`) otherwise. Also throws
  /// [Conflict] (`circle_unavailable`) for an archived or suspended Circle, which is read-only,
  /// and [NotFound] (`circle_not_found`) when you are not an active member.
  Future<CirclePrayerRequest> postPrayerRequest({required String circleId, required String title});

  /// Whether [prayFor] and [toggleSaved] actually do anything here.
  ///
  /// False for the live API until those endpoints are wired up, and a caller must not offer Pray
  /// or Save where it is false — the methods throw. Asked of the repository rather than inferred
  /// from mock mode, so wiring the endpoints up is the only change needed to bring the controls
  /// back, and so a caller cannot get the answer wrong by guessing from the wrong signal.
  bool get supportsPrayerActions;

  /// Marks one of the Circle's own requests as prayed for by you. Throws where
  /// [supportsPrayerActions] is false.
  Future<void> prayFor({required String circleId, required String requestId});

  /// Toggles whether you have saved one of the Circle's own requests. Throws where
  /// [supportsPrayerActions] is false; see [prayFor].
  Future<void> toggleSaved({required String circleId, required String requestId});

  /// Removes an active member from the Circle. Owner/admin only, and the owner can never be
  /// removed by anyone. Backed by `DELETE /v1/circles/:id/members/:userId`.
  ///
  /// Throws [Forbidden] (`owner_cannot_be_removed`) for the owner's own row, and [NotFound]
  /// (`circle_not_found`) when [userId] is no longer an active member — the API deliberately does
  /// not confirm who is or is not a member, so a caller should treat that as "refresh the list".
  Future<void> removeMember({required String circleId, required String userId});
}
