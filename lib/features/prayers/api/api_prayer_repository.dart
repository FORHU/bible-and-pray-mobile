import 'package:intl/intl.dart';

import '../../../app/api/api_client.dart';
import '../../../shared/audio/recorder.dart';
import '../../../shared/scene.dart';
import '../models/prayer_request.dart';
import 'prayer_repository.dart';

/// Prayer Wall calls backed by the authenticated Prayer API.
class ApiPrayerRepository implements PrayerRepository {
  ApiPrayerRepository(this._client);

  final ApiClient _client;

  @override
  bool get supportsHistory => true;

  @override
  bool get supportsHistoryActions => true;

  @override
  bool get simulatesMissingRequestAudio => false;

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final query = <String, String>{
      'q': filters.search,
      'sort': filters.sort == PrayerWallSort.newest ? 'newest' : 'endingSoon',
      if (filters.savedOnly) 'saved': 'true',
      if (filters.notPrayedToday) 'notPrayedToday': 'true',
      if (filters.category != null) 'category': filters.category!,
      if (filters.minimumPrayerCount != null)
        'minPrayerCount': '${filters.minimumPrayerCount}',
      if (filters.maximumPrayerCount != null)
        'maxPrayerCount': '${filters.maximumPrayerCount}',
      'page': '${filters.page}',
      'pageSize': '50',
    };
    final response = _map(
      await _client.get(
        '/v1/prayers/wall?${Uri(queryParameters: query).query}',
        auth: true,
      ),
    );
    final rawItems = response['items'];
    final rawCategories = response['categories'];
    final total = response['total'];
    final page = response['page'];
    final pageSize = response['pageSize'];
    if (rawItems is! List ||
        rawCategories is! List ||
        !rawCategories.every((category) => category is String) ||
        total is! num ||
        page is! num ||
        pageSize is! num ||
        total < 0 ||
        total.toInt() != total ||
        page.toInt() != page ||
        page.toInt() != filters.page ||
        pageSize.toInt() != pageSize ||
        pageSize.toInt() != 50 ||
        filters.page < 1 ||
        rawItems.length !=
            _expectedPageLength(
              total: total.toInt(),
              page: page.toInt(),
              pageSize: pageSize.toInt(),
            )) {
      throw const FormatException(
        'Prayer wall response is missing items or has invalid pagination details.',
      );
    }
    return PrayerWallPage(
      items: rawItems.map((item) => _prayer(_map(item))).toList(),
      categories: rawCategories.cast<String>(),
      total: total.toInt(),
      page: page.toInt(),
      pageSize: pageSize.toInt(),
    );
  }

  @override
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  }) async {
    final query = Uri(
      queryParameters: {
        'roundId': roundId,
        'page': '$page',
        'pageSize': '$pageSize',
      },
    ).query;
    final response = _map(
      await _client.get(
        '/v1/prayers/requests/$requestId/prayers?$query',
        auth: true,
      ),
    );
    final rawItems = response['items'];
    final total = response['total'];
    final responsePage = response['page'];
    final responsePageSize = response['pageSize'];
    if (rawItems is! List ||
        total is! num ||
        responsePage is! num ||
        responsePageSize is! num ||
        responsePageSize <= 0 ||
        total < 0 ||
        total.toInt() != total ||
        responsePage.toInt() != responsePage ||
        responsePageSize.toInt() != responsePageSize ||
        responsePage.toInt() < 1 ||
        responsePageSize.toInt() < 1 ||
        rawItems.length > responsePageSize.toInt() ||
        rawItems.length !=
            _expectedPageLength(
              total: total.toInt(),
              page: responsePage.toInt(),
              pageSize: responsePageSize.toInt(),
            )) {
      throw const FormatException(
        'Prayer response page is missing items or pagination details.',
      );
    }
    if (responsePage.toInt() != page || responsePageSize.toInt() != pageSize) {
      throw const FormatException(
        'Prayer response page returned unexpected pagination details.',
      );
    }
    return PrayerVoicePage(
      items: rawItems.map((item) => _voice(_map(item))).toList(),
      total: total.toInt(),
      page: responsePage.toInt(),
      pageSize: responsePageSize.toInt(),
    );
  }

  @override
  Future<List<PrayerRequest>> fetchOpenRequests() async =>
      (await fetchWall(const PrayerWallFilters())).items;

  @override
  Future<List<MyRequest>> fetchMyRequests() async {
    const pageSize = 50;
    final ownedRequests = <Map<String, dynamic>>[];
    int? total;
    var page = 1;

    while (total == null || ownedRequests.length < total) {
      final response = _map(
        await _client.get(
          '/v1/prayers/mine?activeOnly=true&page=$page&pageSize=$pageSize',
          auth: true,
        ),
      );
      final rawItems = response['items'];
      final rawTotal = response['total'];
      final responsePage = response['page'];
      final responsePageSize = response['pageSize'];
      if (rawItems is! List ||
          rawTotal is! num ||
          responsePage is! num ||
          responsePageSize is! num ||
          responsePageSize <= 0 ||
          rawTotal < 0 ||
          rawTotal.toInt() != rawTotal ||
          responsePage.toInt() != responsePage ||
          responsePageSize.toInt() != responsePageSize ||
          responsePage.toInt() < 1 ||
          responsePageSize.toInt() != pageSize ||
          rawItems.length !=
              _expectedPageLength(
                total: rawTotal.toInt(),
                page: responsePage.toInt(),
                pageSize: responsePageSize.toInt(),
              )) {
        throw const FormatException(
          'Owned prayer response is missing items or pagination details.',
        );
      }
      if (responsePage.toInt() != page ||
          responsePageSize.toInt() != pageSize) {
        throw const FormatException(
          'Owned prayer response returned unexpected pagination details.',
        );
      }

      total = rawTotal.toInt();
      final pageItems = rawItems.map((item) => _map(item)).toList();
      if (pageItems.isEmpty && ownedRequests.length < total) {
        throw const FormatException(
          'Owned prayer response ended before all requests were loaded.',
        );
      }
      ownedRequests.addAll(pageItems);
      page++;
    }

    return [
      for (final item in ownedRequests)
        if (_string(item['status']) == 'active') _myRequest(item),
    ];
  }

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async {
    final response = _map(
      await _client.get(
        '/v1/prayers/history?page=$page&pageSize=$pageSize',
        auth: true,
      ),
    );
    final rawItems = response['items'];
    final total = response['total'];
    final responsePage = response['page'];
    final responsePageSize = response['pageSize'];
    if (rawItems is! List ||
        total is! num ||
        responsePage is! num ||
        responsePageSize is! num ||
        responsePageSize <= 0) {
      throw const FormatException(
        'Prayer history response is missing items or pagination details.',
      );
    }
    if (responsePage.toInt() != page) {
      throw const FormatException(
        'Prayer history response returned an unexpected page number.',
      );
    }
    return PrayerHistoryPage(
      items: rawItems.map((item) => _historyEntry(_map(item))).toList(),
      total: total.toInt(),
      page: responsePage.toInt(),
      pageSize: responsePageSize.toInt(),
    );
  }

  @override
  Future<void> sendPrayer(
    String requestId,
    Duration length, {
    String? roundId,
    RecordedClip? clip,
    String? responderId,
    String? responderName,
  }) async {
    final audio = await _audio(clip);
    await _client.postBytes(
      '/v1/prayers/requests/$requestId/prayers?roundId=$roundId',
      audio,
      contentType: clip!.mimeType,
      auth: true,
    );
  }

  @override
  Future<bool> setSaved(String requestId, bool saved) async {
    final response = saved
        ? await _client.put('/v1/prayers/requests/$requestId/saved', auth: true)
        : await _client.delete(
            '/v1/prayers/requests/$requestId/saved',
            auth: true,
          );
    return _map(response)['saved'] as bool;
  }

  /// The voice-upload endpoint's optional written-text header. Percent-encoded (UTF-8-safe, via
  /// [Uri.encodeComponent]) so prayer text never has to go in the URL, matching the backend's own
  /// `encodeURIComponent`/`decodeURIComponent` contract (`PRAYER_TEXT_HEADER` server-side).
  static const _prayerTextHeader = 'x-prayer-text';

  @override
  Future<PrayerRequest> postRequest({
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
    final response = switch (kind) {
      RequestKind.text => await _client.post(
        '/v1/prayers/requests',
        auth: true,
        body: {
          'title': title,
          'category': category,
          'kind': 'text',
          'text': text,
          'anonymous': anonymous,
        },
      ),
      RequestKind.voice => await _client.postBytes(
        '/v1/prayers/requests/voice?${Uri(queryParameters: {'title': title, 'category': ?category, 'anonymous': '$anonymous'}).query}',
        await _audio(clip),
        contentType: clip!.mimeType,
        auth: true,
        headers: text == null || text.trim().isEmpty
            ? null
            : {_prayerTextHeader: Uri.encodeComponent(text.trim())},
      ),
    };
    return _prayer(_map(response));
  }

  @override
  Future<void> markAnswered(String requestId) async {
    await _client.put('/v1/prayers/requests/$requestId/answered', auth: true);
  }

  @override
  Future<void> cancelRequest(String requestId) async {
    await _client.put('/v1/prayers/requests/$requestId/cancelled', auth: true);
  }

  @override
  Future<PrayerRequest> prayAgain(
    String historyId, {
    required int round,
    required String authorName,
    required String place,
  }) async {
    final response = _map(
      await _client.post(
        '/v1/prayers/requests/$historyId/rounds',
        auth: true,
        body: const {},
      ),
    );
    final request = _prayer(response);
    if (request.round != round ||
        request.roundId == null ||
        request.roundStartedAt == null ||
        request.expiresAt == null) {
      throw const FormatException(
        'Pray Again response does not match the approved round contract.',
      );
    }
    return request;
  }

  static Future<List<int>> _audio(RecordedClip? clip) async {
    if (clip?.read == null) {
      throw StateError('A real recording is required to send a prayer.');
    }
    return (await clip!.read!()).toList();
  }

  PrayerRequest _prayer(Map<String, dynamic> json) {
    final requester = _map(json['requester']);
    final prayers = (json['prayers'] as List<dynamic>? ?? const [])
        .map((raw) => _voice(_map(raw)))
        .toList();
    final created = DateTime.tryParse(_string(json['day']));
    final expires = DateTime.tryParse(_string(json['expiresAt']));
    final hoursLeft = expires == null
        ? PrayerRequest.openHours
        : ((expires.difference(DateTime.now()).inSeconds / 3600).ceil()).clamp(
            0,
            PrayerRequest.openHours,
          );
    final kind = _string(json['kind']) == 'text'
        ? RequestKind.text
        : RequestKind.voice;
    final requestAudioUrl = _url(json['requestAudioUrl']);
    return PrayerRequest(
      id: _string(json['id']),
      title: _string(json['title']),
      author: _string(requester['name']),
      place: _string(requester['location']),
      hoursLeft: hoursLeft,
      prayedCount: _int(json['prayerCount']),
      transcript: _string(json['text']).isNotEmpty
          ? _string(json['text'])
          : _string(json['title']),
      text: _string(json['text']).isNotEmpty ? _string(json['text']) : null,
      voices: prayers,
      requestSeconds: (_int(json['requestDurationMs']) / 1000).round(),
      kind: kind,
      category: json['category'] as String?,
      day: created,
      saved: json['saved'] == true,
      prayedToday: json['prayedToday'] == true,
      requestAudioUrl: requestAudioUrl,
      requestAudioRequiresAuthentication:
          requestAudioUrl != null && _client.isApiUrl(requestAudioUrl),
      createdAt: DateTime.tryParse(_string(json['createdAt'])),
      isMine: json['isMine'] == true,
      round: _int(json['roundNumber']) > 0
          ? _int(json['roundNumber'])
          : (_int(json['round']) > 0 ? _int(json['round']) : 1),
      roundId: _string(json['roundId']).isEmpty
          ? null
          : _string(json['roundId']),
      roundStartedAt:
          DateTime.tryParse(
            _string(json['dayStartedAt']).isNotEmpty
                ? _string(json['dayStartedAt'])
                : _string(json['startedAt']),
          ) ??
          DateTime.tryParse(_string(json['createdAt'])),
      expiresAt: expires,
    );
  }

  MyRequest _myRequest(Map<String, dynamic> json) {
    final request = _prayer(json);
    return MyRequest(
      originalRequest: request,
      id: request.id,
      kind: request.kind,
      title: request.title,
      anonymous: json['anonymous'] == true,
      text: _string(json['text']).isEmpty ? null : _string(json['text']),
      prayedCount: request.prayedCount,
      newCount: request.voices.length,
      hoursLeft: request.hoursLeft,
      voices: request.voices,
      artwork: Scene.lake,
      createdAt: request.createdAt,
      category: request.category,
      round: request.round,
      roundId: request.roundId,
      roundStartedAt: request.roundStartedAt,
      expiresAt: request.expiresAt,
    );
  }

  HistoryEntry _historyEntry(Map<String, dynamic> json) {
    final rawRounds = json['rounds'];
    if (rawRounds is! List) {
      throw const FormatException(
        'Prayer history item is missing its rounds list.',
      );
    }
    final rounds = rawRounds.map((raw) => _historyRound(_map(raw))).toList()
      ..sort((a, b) => a.roundNumber.compareTo(b.roundNumber));
    final latest = rounds.isEmpty ? null : rounds.last;
    final created =
        DateTime.tryParse(_string(json['since'])) ??
        DateTime.tryParse(_string(json['createdAt'])) ??
        (rounds.isEmpty ? null : rounds.first.startedAt);
    final lastPosted =
        DateTime.tryParse(_string(json['lastPosted'])) ??
        latest?.startedAt ??
        created;
    final rawPrayerIds = json['prayerIds'];
    final answered =
        latest?.status == PrayerRoundStatus.answered ||
        (latest == null && json['answered'] == true);
    final kind = switch (_string(json['kind'])) {
      'text' => RequestKind.text,
      'voice' => RequestKind.voice,
      _ => throw const FormatException(
        'Prayer history request has an unknown kind.',
      ),
    };
    return HistoryEntry(
      id: _string(json['id']),
      title: _string(json['title']),
      answered: answered,
      round: latest?.roundNumber ?? _int(json['round']),
      people: _int(json['people']),
      since: created == null
          ? ''
          : DateFormat('MMM d').format(created.toLocal()),
      lastPosted: lastPosted == null
          ? ''
          : DateFormat('MMM d').format(lastPosted.toLocal()),
      prayerIds: rawPrayerIds is List
          ? rawPrayerIds.whereType<String>().toList()
          : const [],
      postedToday: json['postedToday'] == true,
      rounds: rounds,
      hasActiveRound: rounds.any(
        (round) => round.status == PrayerRoundStatus.active,
      ),
      category: json['category'] as String?,
      kind: kind,
      text: json['text'] as String?,
      anonymous: json['anonymous'] == true,
    );
  }

  HistoryRound _historyRound(Map<String, dynamic> json) {
    final startedAt = DateTime.tryParse(_string(json['startedAt']));
    final expiresAt = DateTime.tryParse(_string(json['expiresAt']));
    final status = switch (_string(json['status'])) {
      'active' => PrayerRoundStatus.active,
      'answered' => PrayerRoundStatus.answered,
      'expired' => PrayerRoundStatus.expired,
      'cancelled' => PrayerRoundStatus.cancelled,
      _ => throw const FormatException(
        'Prayer history round has an unknown status.',
      ),
    };
    final roundNumber = _int(json['roundNumber']);
    final rawPrayers = json['prayers'];
    if (startedAt == null ||
        expiresAt == null ||
        roundNumber < 1 ||
        rawPrayers is! List) {
      throw const FormatException(
        'Prayer history round is missing required fields.',
      );
    }
    final answeredAt = DateTime.tryParse(_string(json['answeredAt']));
    final canPlay =
        status != PrayerRoundStatus.expired &&
        expiresAt.isAfter(DateTime.now());
    final prayers = rawPrayers.map((raw) {
      final prayer = _map(raw);
      return _voice(
        prayer,
        allowExpired: prayer['audioAvailable'] == true || canPlay,
      );
    }).toList();
    return HistoryRound(
      id: _string(json['id']),
      roundNumber: roundNumber,
      startedAt: startedAt,
      expiresAt: expiresAt,
      prayerCount: _int(json['prayerCount']),
      answeredAt: answeredAt,
      status: status,
      prayers: prayers,
    );
  }

  VoicePrayer _voice(Map<String, dynamic> json, {bool allowExpired = true}) {
    final responder = _map(json['responder']);
    final contributor = _map(json['contributor']);
    final name = _string(contributor['name']).isNotEmpty
        ? _string(contributor['name'])
        : _string(responder['name']);
    final audioUrl = allowExpired ? _url(json['audioUrl']) : null;
    return VoicePrayer(
      personId: _string(json['id']),
      seconds: (_int(json['durationMs']) / 1000).round(),
      transcript: '',
      name: name.isEmpty ? null : name,
      city: _string(responder['location']).isEmpty
          ? null
          : _string(responder['location']),
      audioExpiresAt: DateTime.tryParse(_string(json['audioExpiresAt'])),
      createdAt: DateTime.tryParse(_string(json['createdAt'])),
      audioUrl: audioUrl,
      requiresAuthentication: audioUrl != null && _client.isApiUrl(audioUrl),
    );
  }

  @override
  /// The backend has no endpoint for this yet, so the Home feed's thank-you cards simply show
  /// none in live mode, the same way the church race and recent readings do.
  Future<List<ThankYouNotice>> fetchRecentThankYous() async => const [];

  String? _url(Object? value) =>
      value is String ? _client.resolve(value) : null;

  static int _expectedPageLength({
    required int total,
    required int page,
    required int pageSize,
  }) {
    final remaining = total - (page - 1) * pageSize;
    return remaining.clamp(0, pageSize).toInt();
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic>
      ? value
      : value is Map
      ? value.cast<String, dynamic>()
      : <String, dynamic>{};

  static String _string(Object? value) => value is String ? value : '';

  static int _int(Object? value) => value is num ? value.toInt() : 0;
}
