import '../../../app/api/api_client.dart';
import 'circle_repository.dart';

/// Circle calls backed by bible-and-pray-api's Circles API (`/v1/circles`).
class ApiCircleRepository implements CircleRepository {
  ApiCircleRepository(this._client);

  final ApiClient _client;

  @override
  Future<CirclePage> fetchMyCircles({int page = 1, int pageSize = 20}) => _page(
    '/v1/circles?${Uri(queryParameters: {'page': '$page', 'pageSize': '$pageSize'}).query}',
  );

  @override
  Future<CirclePage> discover({
    String q = '',
    int page = 1,
    int pageSize = 20,
  }) => _page(
    '/v1/circles/discover?${Uri(queryParameters: {'q': q, 'page': '$page', 'pageSize': '$pageSize'}).query}',
  );

  Future<CirclePage> _page(String path) async {
    final response = _map(await _client.get(path, auth: true));
    final rawItems = response['items'];
    final total = response['total'];
    final page = response['page'];
    final pageSize = response['pageSize'];
    if (rawItems is! List ||
        total is! num ||
        page is! num ||
        pageSize is! num) {
      throw const FormatException(
        'Circle list response is missing items or pagination details.',
      );
    }
    return CirclePage(
      items: rawItems.map((item) => Circle.fromApi(_map(item))).toList(),
      total: total.toInt(),
      page: page.toInt(),
      pageSize: pageSize.toInt(),
    );
  }

  @override
  Future<Circle> create({
    required String name,
    String? description,
    required CircleVisibility visibility,
    String? language,
    String? country,
  }) async {
    final response = await _client.post(
      '/v1/circles',
      auth: true,
      body: {
        'name': name,
        'description': description,
        'visibility': _visibility(visibility),
        'language': language,
        'country': country,
      },
    );
    return Circle.fromApi(_map(response));
  }

  @override
  Future<Circle> fetchDetail(String id) async =>
      Circle.fromApi(_map(await _client.get('/v1/circles/$id', auth: true)));

  @override
  Future<CircleJoinResult> joinPublic(String id) async =>
      _joinResult(await _client.post('/v1/circles/$id/membership', auth: true));

  @override
  Future<void> leave(String id) async {
    final response = _map(
      await _client.delete('/v1/circles/$id/membership', auth: true),
    );
    if (response['left'] != true) {
      throw const FormatException(
        'Leave Circle response did not confirm the change.',
      );
    }
  }

  @override
  Future<CircleJoinResult> redeemInvite(String code) async => _joinResult(
    await _client.post(
      '/v1/circles/invitations/redeem',
      auth: true,
      body: {'code': code},
    ),
  );

  CircleJoinResult _joinResult(Object? raw) {
    final response = _map(raw);
    final circle = response['circle'];
    final joined = response['joined'];
    if (circle is! Map || joined is! bool) {
      throw const FormatException(
        'Join Circle response is missing its Circle or joined flag.',
      );
    }
    return CircleJoinResult(
      circle: Circle.fromApi(_map(circle)),
      joined: joined,
    );
  }

  @override
  Future<CircleInvite> createInvite({
    required String circleId,
    required CircleInviteType type,
    DateTime? expiresAt,
    int? maxUses,
    bool rotate = false,
  }) async {
    final response = _map(
      await _client.post(
        '/v1/circles/$circleId/invitations',
        auth: true,
        body: {
          'type': type == CircleInviteType.singleUse
              ? 'single_use'
              : 'reusable',
          'expiresAt': expiresAt?.toUtc().toIso8601String(),
          'maxUses': maxUses,
          'rotate': rotate,
        },
      ),
    );
    final id = response['id'];
    final code = response['code'];
    final typeRaw = response['type'];
    if (id is! String || code is! String || typeRaw is! String) {
      throw const FormatException(
        'Invitation response is missing its id, code or type.',
      );
    }
    return CircleInvite(
      id: id,
      code: code,
      type: typeRaw == 'single_use'
          ? CircleInviteType.singleUse
          : CircleInviteType.reusable,
      expiresAt: DateTime.tryParse(_string(response['expiresAt'])),
      maxUses: response['maxUses'] is num
          ? (response['maxUses'] as num).toInt()
          : null,
    );
  }

  @override
  Future<void> revokeInvite({
    required String circleId,
    required String inviteId,
  }) async {
    final response = _map(
      await _client.delete(
        '/v1/circles/$circleId/invitations/$inviteId',
        auth: true,
      ),
    );
    if (response['revoked'] != true) {
      throw const FormatException(
        'Revoke invitation response did not confirm the change.',
      );
    }
  }

  @override
  Future<CircleMembersPage> fetchMembers({
    required String circleId,
    int page = 1,
    int pageSize = 20,
  }) async {
    final query = Uri(
      queryParameters: {'page': '$page', 'pageSize': '$pageSize'},
    ).query;
    final response = _map(
      await _client.get('/v1/circles/$circleId/members?$query', auth: true),
    );
    final rawItems = response['items'];
    final responsePage = response['page'];
    final responsePageSize = response['pageSize'];
    final hasMore = response['hasMore'];
    if (rawItems is! List ||
        responsePage is! num ||
        responsePageSize is! num ||
        hasMore is! bool) {
      throw const FormatException(
        'Circle members response is missing items or pagination details.',
      );
    }
    return CircleMembersPage(
      items: rawItems.map((item) => _member(_map(item))).toList(),
      page: responsePage.toInt(),
      pageSize: responsePageSize.toInt(),
      hasMore: hasMore,
    );
  }

  CircleMember _member(Map<String, dynamic> json) {
    final userId = json['userId'];
    final displayName = json['displayName'];
    final role = json['role'];
    final joinedAt = DateTime.tryParse(_string(json['joinedAt']));
    if (userId is! String ||
        displayName is! String ||
        role is! String ||
        joinedAt == null) {
      throw const FormatException('Circle member is missing required fields.');
    }
    return CircleMember(
      userId: userId,
      displayName: displayName,
      role: switch (role) {
        'owner' => CircleRole.owner,
        'admin' => CircleRole.admin,
        _ => CircleRole.member,
      },
      joinedAt: joinedAt,
    );
  }

  @override
  Future<Circle> update({
    required String circleId,
    required String name,
    String description = '',
    required CircleVisibility visibility,
    String language = '',
    String country = '',
  }) async {
    final response = await _client.patch(
      '/v1/circles/$circleId',
      auth: true,
      body: {
        'name': name,
        'description': description,
        'visibility': _visibility(visibility),
        'language': language,
        'country': country,
      },
    );
    return Circle.fromApi(_map(response));
  }

  @override
  /// Phase 1 tracks no per-Circle Bible progress, so there is no milestone to report yet (see
  /// [CircleMilestone]); the Home feed's All tab simply shows none in live mode.
  Future<List<CircleMilestone>> fetchRecentMilestones() async => const [];

  @override
  Future<CircleReadingSelection?> fetchReadingSelection(String circleId) async {
    final data = await _client.get('/v1/circles/$circleId/reading', auth: true, envelope: false);
    if (data is! Map<String, dynamic> || !data.containsKey('message')) {
      throw const FormatException('Missing Circle reading response.');
    }
    final value = data['message'];
    return value == null ? null : CircleReadingSelection.fromApi(_map(value));
  }

  @override
  Future<CircleReadingSelection> setReadingSelection(String circleId, CircleReadingReference reference) async {
    final value = await _client.post('/v1/circles/$circleId/reading', auth: true, body: {
      'version': reference.version, 'bookId': reference.bookId, 'chapter': reference.chapter,
    });
    final selection = CircleReadingSelection.fromApi(_map(value));
    if (selection.reference != reference) throw const FormatException('Unexpected Circle reading confirmation.');
    return selection;
  }

  @override
  /// Phase 1 tracks no per-Circle Bible progress at all; the Bible tab simply shows "not tracked
  /// yet" in live mode, the same as the Circle list and detail's overall progress.
  Future<List<CircleBookProgress>> fetchBookProgress(String circleId) async => const [];

  @override
  Future<CircleUpdatePage> fetchPrayerUpdates(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final query = Uri(queryParameters: {'page': '$page', 'pageSize': '$pageSize'}).query;
    final response = _map(await _client.get('/v1/circles/$circleId/updates?$query', auth: true));
    final items = response['items'];
    final total = response['total'];
    final currentPage = response['page'];
    final size = response['pageSize'];
    if (items is! List || total is! int || total < 0 ||
        currentPage is! int || currentPage != page || size is! int || size < 1) {
      throw const FormatException('Invalid Circle updates page.');
    }
    return CircleUpdatePage(
      items: [
        for (final item in items)
          ?CircleUpdate.tryFromApi(_map(item)),
      ],
      total: total,
      page: currentPage,
      pageSize: size,
    );
  }

  @override
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    // `page` goes on the wire every time, never left to a default: the endpoint's own validator
    // marks it required, so omitting it is a 400 rather than page one (see the API's
    // `docs/CIRCLES_API.md`). `pageSize` is genuinely optional there, but sending it keeps the
    // page we accumulate and the page the server slices the same size.
    final query = Uri(queryParameters: {'page': '$page', 'pageSize': '$pageSize'}).query;
    final response = _map(
      await _client.get('/v1/circles/$circleId/prayers?$query', auth: true),
    );
    final rawItems = response['items'];
    final total = response['total'];
    final responsePage = response['page'];
    final responsePageSize = response['pageSize'];
    if (rawItems is! List || total is! num || responsePage is! num || responsePageSize is! num) {
      throw const FormatException(
        'Circle prayer board response is missing items or pagination details.',
      );
    }
    return CirclePrayerPage(
      // The server orders the board newest first; nothing is re-sorted here, so what the Prayers
      // tab accumulates stays in the server's own order until the UI applies one of its sort
      // chips.
      items: rawItems
          .map((item) => CirclePrayerRequest.fromApi(_map(item)))
          .toList(growable: false),
      total: total.toInt(),
      page: responsePage.toInt(),
      pageSize: responsePageSize.toInt(),
    );
  }

  @override
  Future<CirclePrayerRequest> postPrayerRequest({
    required String circleId,
    required String title,
  }) async {
    // 201, with the created request in full and in the same shape the list sends, so the caller
    // can show it without a second read.
    final response = await _client.post(
      '/v1/circles/$circleId/prayers',
      auth: true,
      body: {'title': title},
    );
    return CirclePrayerRequest.fromApi(_map(response));
  }

  @override
  bool get supportsPrayerActions => true;

  @override
  Future<CirclePrayResult> prayFor({required String circleId, required String requestId}) async {
    final result = _map(await _client.post('/v1/circles/$circleId/prayers/$requestId/pray', auth: true));
    final count = result['prayedCount'];
    final prayed = result['prayedByMe'];
    if (count is! int || count < 0 || prayed is! bool || !prayed) {
      throw const FormatException('Invalid Circle prayer confirmation.');
    }
    return (prayedCount: count, prayedByMe: prayed);
  }

  @override
  Future<bool> toggleSaved({required String circleId, required String requestId}) async {
    final result = _map(await _client.post('/v1/circles/$circleId/prayers/$requestId/save', auth: true));
    final saved = result['savedByMe'];
    if (saved is! bool) throw const FormatException('Invalid Circle bookmark confirmation.');
    return saved;
  }

  @override
  Future<CirclePrayerRequest> markAnswered({required String circleId, required String requestId}) async {
    final response = await _client.post(
      '/v1/circles/$circleId/prayers/$requestId/answer',
      auth: true,
    );
    final json = _map(response);
    // The list parser has defaults for older rows. A write must confirm the fields it replaces.
    if (json['authorId'] is! String || json['authorName'] is! String ||
        json['prayedCount'] is! int || json['prayedByMe'] is! bool || json['savedByMe'] is! bool) {
      throw const FormatException('Incomplete Circle answer confirmation.');
    }
    final request = CirclePrayerRequest.fromApi(json);
    if (request.id != requestId || request.circleId != circleId ||
        request.status != CirclePrayerStatus.answered || request.answeredAt == null || !request.mine) {
      throw const FormatException('Invalid Circle answer confirmation.');
    }
    return request;
  }

  @override
  Future<void> removeMember({required String circleId, required String userId}) async {
    final response = _map(
      await _client.delete('/v1/circles/$circleId/members/$userId', auth: true),
    );
    if (response['removed'] != true) {
      throw const FormatException(
        'Remove member response did not confirm the change.',
      );
    }
  }

  static String _visibility(CircleVisibility visibility) =>
      visibility == CircleVisibility.private ? 'private' : 'public';

  /// A JSON object from a response body, with null preserved as null.
  ///
  /// Some Circle reads answer `{message: null}` to mean "nothing is set at all" — the shared
  /// reading selection does (`GET /v1/circles/:id/reading`). Flattening that to an empty map would
  /// turn "no selection" into a selection whose every field happens to be missing, so callers that
  /// can be told "nothing" must read it through here and branch on null themselves.
  static Map<String, dynamic>? mapOrNull(Object? value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    return <String, dynamic>{};
  }

  /// [mapOrNull] for the responses that must be an object: an absent body reads as empty, which
  /// then fails the explicit field checks at each call site rather than passing silently.
  static Map<String, dynamic> _map(Object? value) => mapOrNull(value) ?? <String, dynamic>{};

  static String _string(Object? value) => value is String ? value : '';
}
