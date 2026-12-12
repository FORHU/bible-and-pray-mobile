import '../../../shared/people.dart';
import '../../../shared/scene.dart';
import '../../../shared/audio/recorder.dart';
import '../models/prayer_request.dart';
import 'prayer_repository.dart';

export 'prayer_repository.dart';

/// Serves the prototype's example prayer requests with a short delay, like a network would.
class MockPrayerRepository implements PrayerRepository {
  MockPrayerRepository({
    this.latency = const Duration(milliseconds: 250),
    this.myRequestCount = 3,
  });

  final Duration latency;

  /// How many of the three example requests of yours are open (fewer lets you post a new one).
  final int myRequestCount;
  int _nextId = 0;
  final Set<String> _saved = {};
  final Set<String> _prayed = {};
  final Map<String, List<VoicePrayer>> _submittedPrayers = {};
  final List<PrayerRequest> _createdRequests = [];

  /// Ids withdrawn via [cancelRequest]. Checked by every fetch below instead of deleting the
  /// underlying fixture/created data, so a cancelled request stays gone on refresh without
  /// disturbing the sample content it came from.
  final Set<String> _cancelled = {};

  /// The written request actually typed for a created request, keyed by its id. Absent (not just
  /// null) for requests that never went through the written-request-required form, such as a
  /// "Pray again" repost, so those keep showing no written-request block, exactly as before.
  final Map<String, String> _createdRequestText = {};

  @override
  bool get supportsHistory => true;

  @override
  bool get supportsHistoryActions => true;

  @override
  bool get simulatesMissingRequestAudio => true;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  /// The one example prayer you can actually hear: a short clip synthesised for this project and
  /// bundled as `assets/audio/sample-prayer.wav`. Without it every example prayer is transcript-only
  /// and plays on SimulatedPlaybackEngine, which moves the waveform but makes no sound. Given to the
  /// first voice of each request, so there is always one audible prayer to demonstrate; the rest stay
  /// simulated, which keeps that path in use. The path is relative to audioplayers' `assets/` prefix.
  static const samplePrayerAsset = 'audio/sample-prayer.wav';

  /// The words in [samplePrayerAsset], so the caption matches what is heard.
  static const samplePrayerTranscript =
      'Heavenly Father, thank You for the gift of this day. Please guide our steps, give us '
      'patience, and help us care for one another. May Your peace be with everyone who needs '
      'comfort today. Amen.';

  /// How long [samplePrayerAsset] runs, so the duration on screen matches the clip.
  static const samplePrayerSeconds = 17;

  static const _prayerTexts = [
    'Lord Jesus, I lift up this little one to you. Touch her body and give her parents your peace tonight. Amen.',
    'Father, you are the great physician. Bring healing and strength, and let this family feel how loved they are. In Jesus name.',
    'God, we stand together from far away. Calm every fear and restore health completely. Amen.',
    'Heavenly Father, hold this family close. Guide the doctors hands and give rest to the tired parents. Amen.',
    'Lord, nothing is impossible for you. We ask for a full recovery and for joy in this home again. Amen.',
  ];

  static const _historyEntries = [
    HistoryEntry(
      id: 'h1',
      title: 'Pray for Billy to get married',
      answered: false,
      round: 3,
      people: 214,
      since: 'Mar 2',
      lastPosted: 'Nov 30',
      prayerIds: ['p1', 'p4', 'p6', 'p2'],
      isExample: true,
    ),
    HistoryEntry(
      id: 'h2',
      title: 'Lose weight this year',
      answered: true,
      round: 1,
      people: 38,
      since: 'Sep 14',
      lastPosted: 'Sep 15',
      prayerIds: ['p0', 'p3', 'p7', 'p5'],
      isExample: true,
    ),
    HistoryEntry(
      id: 'h3',
      title: 'A new job for my husband',
      answered: true,
      round: 2,
      people: 52,
      since: 'Jun 8',
      lastPosted: 'Jun 10',
      prayerIds: ['p5', 'p2', 'p1', 'p6'],
      gifted: true,
      isExample: true,
    ),
  ];

  static PrayerRequest _request(
    String id,
    String title,
    String author,
    String place,
    int hoursLeft,
    int count,
    String said,
    List<int> prayers, {
    RequestKind kind = RequestKind.voice,
    String? category,
  }) => PrayerRequest(
    id: id,
    title: title,
    author: author,
    place: place,
    hoursLeft: hoursLeft,
    prayedCount: count,
    transcript: said,
    text: kind == RequestKind.text ? said : null,
    kind: kind,
    voices: [
      for (var k = 0; k < prayers.length; k++)
        VoicePrayer(
          personId: mockPeople[prayers[k]].id,
          seconds: k == 0 ? samplePrayerSeconds : 15 + k * 2,
          transcript: k == 0
              ? samplePrayerTranscript
              : _prayerTexts[(k + prayers[k]) % _prayerTexts.length],
          audioAsset: k == 0 ? samplePrayerAsset : null,
          isExamplePerson: true,
        ),
    ],
    requestSeconds: 12 + title.length % 15,
    createdAt: _seedCreatedAt(id),
    roundId: 'demo-$id-round-1',
    category: category,
  );

  static DateTime _seedCreatedAt(String id) {
    final match = RegExp(r'(\d+)$').firstMatch(id);
    final index = int.tryParse(match?.group(1) ?? '') ?? 0;
    return DateTime.utc(2000).subtract(Duration(minutes: index));
  }

  static int _newestRequestFirst(PrayerRequest a, PrayerRequest b) {
    final aCreatedAt =
        a.createdAt ??
        a.roundStartedAt ??
        a.day ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final bCreatedAt =
        b.createdAt ??
        b.roundStartedAt ??
        b.day ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final byCreatedAt = bCreatedAt.compareTo(aCreatedAt);
    return byCreatedAt != 0 ? byCreatedAt : b.id.compareTo(a.id);
  }

  static MyRequest _mine(
    String id,
    String title, {
    required RequestKind kind,
    required bool anonymous,
    required int count,
    required int newCount,
    required int hoursLeft,
    required List<int> people,
    required Scene artwork,
    String? text,
  }) => MyRequest(
    id: id,
    kind: kind,
    title: title,
    anonymous: anonymous,
    text: text,
    prayedCount: count,
    newCount: newCount,
    hoursLeft: hoursLeft,
    artwork: artwork,
    createdAt: _seedCreatedAt(id),
    roundId: 'demo-$id-round-1',
    voices: [
      for (var i = 0; i < people.length && i < count && i < 8; i++)
        VoicePrayer(
          personId: mockPeople[people[i]].id,
          seconds: i == 0 ? samplePrayerSeconds : 14 + (i * 3) % 7,
          transcript: i == 0
              ? samplePrayerTranscript
              : _prayerTexts[(i + title.length) % _prayerTexts.length],
          audioAsset: i == 0 ? samplePrayerAsset : null,
          isExamplePerson: true,
        ),
    ],
  );

  @override
  Future<List<PrayerRequest>> fetchOpenRequests() => _respond(() {
    final items = [
      ..._createdRequests,
      _request(
        'r1',
        'Healing for my 6-year-old daughter',
        'Anonymous',
        'Davao, Philippines',
        18,
        23,
        'Please pray for my daughter Ana. She has had a high fever for five days and the doctors are running tests. I am scared.',
        [0, 1, 2, 3, 4, 5, 6],
        category: 'Health',
      ),
      _request(
        'r2',
        'Job interview on Friday',
        'Joshua R.',
        'Cebu, Philippines',
        9,
        41,
        'I have a job interview this Friday. My family depends on it. Pray for calm and wisdom.',
        [2, 4, 6],
        kind: RequestKind.text,
        category: 'Work',
      ),
      _request(
        'r3',
        'Father in surgery tomorrow',
        'Anonymous',
        'Seoul, Korea',
        22,
        100,
        'My father has heart surgery tomorrow morning. Please pray for the surgeons and for his recovery.',
        [1, 3, 5, 7, 0, 2],
        category: 'Health',
      ),
      _request(
        'r4',
        'Bar exam results next week',
        'Anonymous',
        'Manila, Philippines',
        4,
        67,
        'I took the bar exam and results come next week. Pray for peace whatever the outcome.',
        [0, 5],
        category: 'Exams',
      ),
      _request(
        'r5',
        'Reconciliation with my brother',
        'Grace L.',
        'Singapore',
        15,
        18,
        'My brother and I have not spoken in three years. Pray that God softens both our hearts.',
        [6, 2],
        kind: RequestKind.text,
        category: 'Family',
      ),
    ];
    final open = items
        .where((request) => !_cancelled.contains(request.id))
        .toList();
    open.sort(_newestRequestFirst);
    return open;
  });

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    final all = (await fetchOpenRequests()).map(_withState).toList();
    var items = all.where((request) {
      final q = filters.search.trim().toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          '${request.title} ${request.author} ${request.place} ${request.transcript} ${request.category ?? ''}'
              .toLowerCase()
              .contains(q);
      final matchesCategory =
          filters.category == null || request.category == filters.category;
      final matchesSaved = !filters.savedOnly || _saved.contains(request.id);
      final matchesPrayed =
          !filters.notPrayedToday || !_prayed.contains(request.id);
      final matchesMinimum =
          filters.minimumPrayerCount == null ||
          request.prayedCount >= filters.minimumPrayerCount!;
      final matchesMaximum =
          filters.maximumPrayerCount == null ||
          request.prayedCount <= filters.maximumPrayerCount!;
      return matchesSearch &&
          matchesCategory &&
          matchesSaved &&
          matchesPrayed &&
          matchesMinimum &&
          matchesMaximum;
    }).toList();
    if (filters.sort == PrayerWallSort.endingSoon) {
      items.sort((a, b) {
        final byExpiry = a.hoursLeft.compareTo(b.hoursLeft);
        return byExpiry != 0 ? byExpiry : a.id.compareTo(b.id);
      });
    } else {
      items.sort(_newestRequestFirst);
    }
    const pageSize = 50;
    final start = (filters.page - 1) * pageSize;
    return PrayerWallPage(
      items: items.skip(start).take(pageSize).toList(),
      categories:
          items
              .map((request) => request.category)
              .whereType<String>()
              .toSet()
              .toList()
            ..sort(),
      total: items.length,
      page: filters.page,
      pageSize: pageSize,
    );
  }

  @override
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  }) async {
    List<VoicePrayer>? voices;
    for (final request in await fetchOpenRequests()) {
      if (request.id == requestId && request.roundId == roundId) {
        voices = request.voices;
        break;
      }
    }
    if (voices == null) {
      for (final request in await fetchMyRequests()) {
        if (request.id == requestId && request.roundId == roundId) {
          voices = request.voices;
          break;
        }
      }
    }
    final all = voices ?? const <VoicePrayer>[];
    final start = (page - 1) * pageSize;
    return _respond(
      () => PrayerVoicePage(
        items: all.skip(start).take(pageSize).toList(),
        total: all.length,
        page: page,
        pageSize: pageSize,
      ),
    );
  }

  PrayerRequest _withState(PrayerRequest request) => PrayerRequest(
    id: request.id,
    title: request.title,
    author: request.author,
    place: request.place,
    hoursLeft: request.hoursLeft,
    prayedCount: request.prayedCount + (_prayed.contains(request.id) ? 1 : 0),
    transcript: request.transcript,
    text: request.text,
    voices: [...request.voices, ...?_submittedPrayers[request.id]],
    requestSeconds: request.requestSeconds,
    kind: request.kind,
    round: request.round,
    category: request.category,
    day: request.day,
    createdAt: request.createdAt,
    saved: _saved.contains(request.id),
    prayedToday: _prayed.contains(request.id),
    requestAudioUrl: request.requestAudioUrl,
    requestAudioRequiresAuthentication:
        request.requestAudioRequiresAuthentication,
    requestAudioLocalPath: request.requestAudioLocalPath,
    isMine: request.isMine,
    roundId: request.roundId,
    roundStartedAt: request.roundStartedAt,
    expiresAt: request.expiresAt,
  );

  @override
  Future<List<MyRequest>> fetchMyRequests() => _respond(() {
    final fixtures = [
      _mine(
        'm1',
        'Healing for my 6-year-old daughter',
        kind: RequestKind.voice,
        anonymous: true,
        count: 23,
        newCount: 3,
        hoursLeft: 18,
        people: [0, 1, 2, 3, 4, 5, 6, 7],
        artwork: Scene.meadow,
      ),
      _mine(
        'm2',
        'Wisdom for our move to Manila',
        kind: RequestKind.text,
        anonymous: false,
        text:
            'We are moving the whole family to Manila next month for my husband’s work. Pray for a good school '
            'for our kids and a church to call home.',
        count: 57,
        newCount: 0,
        hoursLeft: 6,
        people: [3, 5, 1, 6, 0, 2, 7, 4],
        artwork: Scene.olive,
      ),
      _mine(
        'm3',
        'My first week at a new church',
        kind: RequestKind.voice,
        anonymous: true,
        count: 4,
        newCount: 1,
        hoursLeft: 23,
        people: [2, 7, 4, 1],
        artwork: Scene.dawn,
      ),
    ].take(myRequestCount).toList();
    final created = [
      for (final request in _createdRequests)
        MyRequest(
          id: request.id,
          kind: request.kind,
          title: request.title,
          anonymous: request.author == 'Anonymous',
          originalRequest: _withState(request),
          text: _createdRequestText[request.id],
          category: request.category,
          createdAt: request.createdAt,
          round: request.round,
          roundId: request.roundId,
          roundStartedAt: request.roundStartedAt,
          expiresAt: request.expiresAt,
          prayedCount: request.prayedCount,
          newCount: _submittedPrayers[request.id]?.length ?? 0,
          hoursLeft: request.hoursLeft,
          voices: [...?_submittedPrayers[request.id]],
          artwork: Scene.lake,
        ),
    ];
    final all = [
      ...created,
      ...fixtures,
    ].where((m) => !_cancelled.contains(m.id)).toList();
    all.sort((a, b) {
      final byCreatedAt =
          (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
          );
      return byCreatedAt != 0 ? byCreatedAt : b.id.compareTo(a.id);
    });
    return all;
  });

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) => _respond(() {
    final start = (page - 1) * pageSize;
    return PrayerHistoryPage(
      items: _historyEntries.skip(start).take(pageSize).toList(),
      total: _historyEntries.length,
      page: page,
      pageSize: pageSize,
    );
  });

  @override
  Future<void> sendPrayer(
    String requestId,
    Duration length, {
    String? roundId,
    RecordedClip? clip,
    String? responderId,
    String? responderName,
  }) => _respond(() {
    _prayed.add(requestId);
    final name = responderName?.trim();
    _submittedPrayers
        .putIfAbsent(requestId, () => [])
        .add(
          VoicePrayer(
            personId: responderId?.trim().isNotEmpty == true
                ? responderId!.trim()
                : 'submitted-${_nextId++}',
            name: name == null || name.isEmpty ? null : name,
            seconds: length.inSeconds,
            transcript: '',
            localPath: clip?.path,
          ),
        );
  });

  @override
  Future<bool> setSaved(String requestId, bool saved) => _respond(() {
    if (saved) {
      _saved.add(requestId);
    } else {
      _saved.remove(requestId);
    }
    return saved;
  });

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
  }) => _respond(() {
    final createdAt = DateTime.now();
    final request = PrayerRequest(
      id: 'new${_nextId++}',
      title: title,
      author: anonymous ? 'Anonymous' : authorName,
      place: place,
      hoursLeft: PrayerRequest.openHours,
      prayedCount: 0,
      transcript: text ?? title,
      text: text,
      kind: kind,
      voices: const [],
      requestSeconds: length?.inSeconds ?? 0,
      category: category,
      isMine: true,
      day: createdAt,
      createdAt: createdAt,
      roundId: 'demo-new-round-$_nextId',
      requestAudioLocalPath: kind == RequestKind.voice ? clip?.path : null,
    );
    if (text != null) _createdRequestText[request.id] = text;
    _createdRequests.insert(0, request);
    return request;
  });

  @override
  Future<void> markAnswered(String requestId) => _respond(() {});

  @override
  Future<void> cancelRequest(String requestId) => _respond(() {
    _cancelled.add(requestId);
  });

  @override
  Future<PrayerRequest> prayAgain(
    String historyId, {
    required int round,
    required String authorName,
    required String place,
  }) => _respond(() {
    final title = _historyEntries
        .firstWhere((entry) => entry.id == historyId)
        .title;
    final createdAt = DateTime.now();
    final request = PrayerRequest(
      id: 'again${_nextId++}',
      title: title,
      author: authorName,
      place: place,
      hoursLeft: PrayerRequest.openHours,
      prayedCount: 0,
      transcript: title,
      round: round,
      voices: const [],
      requestSeconds: 12 + title.length % 15,
      day: createdAt,
      createdAt: createdAt,
      roundId: 'demo-again-round-$_nextId',
    );
    _createdRequests.insert(0, request);
    return request;
  });

  @override
  Future<List<ThankYouNotice>> fetchRecentThankYous() => _respond(
    () => [
      ThankYouNotice(
        id: 'thanks-r3',
        requestTitle: 'Father in surgery tomorrow',
        message: 'Thank you all for praying. The surgery went well and my father is home. God is good.',
        points: 12,
        occurredAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ],
  );
}
