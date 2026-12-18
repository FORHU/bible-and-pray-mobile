import '../../../app/api/api_client.dart';
import '../../../app/api/api_exception.dart';
import '../../../shared/audio/recorder.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/recent_reading.dart';
import '../models/recording_agreement.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'bible_repository.dart';

export 'bible_repository.dart';

/// The Bible on bible-and-pray-api: scripture from wldeh/bible-api (through the API), the chapters
/// you marked read, community voice-overs, reports and the moderation queue.
///
/// The scripture routes (`/versions`, `/books`, `/chapters`) answer with bare JSON; the others wrap
/// it in `{message}` like the rest of the API.
///
/// Church standings have no API yet; they stay the example data.
class ApiBibleRepository implements BibleRepository {
  ApiBibleRepository(this._client);

  final ApiClient _client;

  /// Book lists by version, for naming books in chapters (they never change).
  final _books = <String, Future<List<Book>>>{};

  static Map<String, dynamic> _map(Object? value) =>
      value as Map<String, dynamic>;
  static List<Map<String, dynamic>> _list(Object? value) => [
    for (final item in value as List<dynamic>) item as Map<String, dynamic>,
  ];

  String _bible(String version) => '/v1/bible/${Uri.encodeComponent(version)}';
  String _chapter(String version, String bookId, int chapter) =>
      '${_bible(version)}/books/${Uri.encodeComponent(bookId)}/chapters/$chapter';

  @override
  Future<RecordingAgreement> fetchRecordingAgreement() async {
    try {
      return RecordingAgreement.fromJson(_map(await _client.get('/v1/voice-overs/agreement', auth: true)));
    } on NotFound catch (error) {
      // A server from before the agreement existed answers a bare 404 (no code): it has nothing
      // to agree to and offers no recording offline, so recording goes on as it always did.
      if (error.code != null) rethrow;
      return RecordingAgreement.notRequired;
    }
  }

  @override
  Future<RecordingAgreement> acceptRecordingAgreement(String version) async => RecordingAgreement.fromJson(
    _map(await _client.post('/v1/voice-overs/agreement', body: {'version': version}, auth: true)),
  );

  @override
  Future<List<Edition>> fetchEditions() async {
    final versions = _list(
      await _client.get(
        '/v1/bible/versions?includeProgress=true',
        envelope: false,
      ),
    );
    return Future.wait(
      versions.map((version) async {
        // Older servers return just translation metadata.
        final counts = version.containsKey('voicedVerses')
            ? version
            : await _progress(version['id'] as String);
        return Edition.fromJson(
          version,
          voicedVerses: counts['voicedVerses'] as int,
          totalVerses: counts['totalVerses'] as int?,
        );
      }),
    );
  }

  Future<Map<String, dynamic>> _progress(String version) async =>
      _map(await _client.get('${_bible(version)}/progress'));

  @override
  Future<List<Book>> fetchBooks(String version) {
    final cached = _books[version];
    if (cached != null) return cached;
    final loading = _loadBooks(version);
    _books[version] = loading;
    // A failed load is not kept: the next call tries again.
    loading.catchError((Object _) {
      _books.remove(version);
      return const <Book>[];
    });
    return loading;
  }

  Future<List<Book>> _loadBooks(String version) async {
    // Future.wait (not a record's .wait) rethrows the failure as it is: a NetworkError stays one.
    final results = await Future.wait<Object?>([
      _client.get('${_bible(version)}/books', envelope: false),
      _progress(version),
    ]);
    final voiced = {
      for (final b in _list(_map(results[1])['books']))
        b['id'] as String: b['voiced'] as int,
    };
    return [
      for (final row in _list(results[0]))
        Book.fromJson(row, voiced: voiced[row['id']] ?? 0),
    ];
  }

  Future<String> _bookName(String version, String bookId) async {
    for (final b in await fetchBooks(version)) {
      if (b.id == bookId) return b.name;
    }
    return bookId;
  }

  /// Korean responses may carry source/canonical mapping and absence-note metadata alongside
  /// `verses`. The reader builds rows only from the source `verses` array; it never folds an
  /// absence note into Scripture or uses crosswalk metadata to alter rows.
  @override
  Future<Chapter> fetchChapter(
    String version,
    String bookId,
    int chapter,
  ) async {
    final results = await Future.wait<Object?>([
      _client.get(_chapter(version, bookId, chapter), envelope: false),
      _bookName(version, bookId),
    ]);
    final body = results[0];
    final name = results[1] as String;
    return Chapter(
      book: name,
      bookId: bookId,
      number: chapter,
      verses: [
        for (final v in _list(_map(body)['verses']))
          Verse(
            book: name,
            bookId: bookId,
            chapter: chapter,
            number: v['verse'] as int,
            text: v['text'] as String,
          ),
      ],
    );
  }

  @override
  Future<Map<int, Reading>> fetchReadings(
    String version,
    String bookId,
    int chapter,
  ) async {
    // Signed in, the API marks which ones are yours and which you reported.
    final rows = _list(
      await _client.get(
        '${_chapter(version, bookId, chapter)}/voice-overs',
        auth: true,
      ),
    );
    return {
      for (final row in rows)
        row['verse'] as int: Reading.fromJson(
          row,
          resolve: _client.resolve,
          isAuthenticatedAudioUrl: _client.isApiUrl,
        ),
    };
  }

  @override
  Future<List<MyVoiceOver>> fetchMyVoiceOvers() async {
    final body = _map(await _client.get('/v1/voice-overs/mine', auth: true));
    return [
      for (final item in _list(body['items'])) MyVoiceOver.fromJson(item),
    ];
  }

  @override
  Future<Reading> uploadReading({
    required String version,
    required Verse verse,
    required RecordedClip clip,
  }) async {
    final read = clip.read;
    if (read == null) {
      throw const BadRequest(
        'This take is simulated, so there is no audio to upload.',
        'invalid_audio',
      );
    }
    final bytes = await read();
    final path =
        '${_chapter(version, verse.bookId, verse.chapter)}/verses/${verse.number}/voice-over';
    Map<String, dynamic>? plan;
    try {
      plan = _map(await _client.post('$path/prepare', auth: true));
    } on NotFound catch (error) {
      // A server with no error code on this 404 has no /prepare route at all (an older deploy,
      // from before the presigned-upload flow existed), rather than having rejected this verse: a
      // verse-specific 404 always carries one, such as 'verse_not_found'. Fall back to posting the
      // recording directly, the same single existing route 'method: api' already uses below.
      if (error.code != null) rethrow;
    }
    final Object? body;
    if (plan == null || plan['method'] == 'api') {
      body = await _client.postBytes(
        path,
        bytes,
        contentType: clip.mimeType,
        auth: true,
      );
    } else if (plan['method'] == 's3-post') {
      await _client.uploadPresigned(
        Uri.parse(plan['url'] as String),
        Map<String, String>.from(plan['fields'] as Map),
        bytes,
      );
      body = await _client.post(
        '$path/complete',
        body: {'uploadId': plan['uploadId']},
        auth: true,
      );
    } else {
      throw const ServerError(
        'The server returned an unknown recording upload method.',
      );
    }
    return Reading.fromJson(
      _map(body),
      resolve: _client.resolve,
      isAuthenticatedAudioUrl: _client.isApiUrl,
    );
  }

  @override
  Future<ReportOutcome> reportRecording(
    Reading reading,
    ReportReason reason, {
    String? description,
  }) async {
    final note = description?.trim();
    final body = _map(
      await _client.post(
        '/v1/voice-overs/${Uri.encodeComponent(reading.id)}/reports',
        body: {
          'reason': reason.apiValue,
          if (reason == ReportReason.other && note != null && note.isNotEmpty)
            'description': note,
        },
        auth: true,
      ),
    );
    return ReportOutcome(
      reportCount: body['reportCount'] as int,
      status: VoiceOverStatus.parse(body['status'] as String?),
    );
  }

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String version) async {
    // A fixed verse until the API picks one each day.
    const bookId = 'psalms';
    final results = await Future.wait<Object>([
      fetchChapter(version, bookId, 23),
      fetchReadings(version, bookId, 23),
    ]);
    final chapter = results[0] as Chapter;
    final readings = results[1] as Map<int, Reading>;
    return VerseOfTheDay(
      verse: chapter.verses.first,
      reading: readings[chapter.verses.first.number],
    );
  }

  @override
  Future<Map<String, Set<int>>> fetchReadChapters(String version) async {
    final body = _map(
      await _client.get('${_bible(version)}/reading', auth: true),
    );
    return {
      for (final book in _list(body['books']))
        book['id'] as String: _chapters(book),
    };
  }

  @override
  Future<Set<int>> setChapterRead(
    String version,
    String bookId,
    int chapter, {
    required bool read,
  }) async {
    final path = '${_chapter(version, bookId, chapter)}/read';
    final body = read
        ? await _client.put(path, auth: true)
        : await _client.delete(path, auth: true);
    return _chapters(_map(body));
  }

  static Set<int> _chapters(Map<String, dynamic> book) => {
    for (final c in book['chapters'] as List<dynamic>) c as int,
  };

  @override
  /// The backend has no church-race endpoint yet, so there is nothing real to report. This used
  /// to answer with MockBibleData.churchRace, which put invented congregations and verse counts
  /// on Home as though the server had sent them. An empty list means unavailable, and
  /// ChurchRacePanel then leaves itself out rather than drawing an empty board. The example
  /// standings stay in MockBibleData for MockBibleRepository, so mock mode still shows the race.
  Future<List<ChurchStanding>> fetchChurchRace() async => const [];

  @override
  /// The backend has no endpoint for a cross-reader activity feed yet, so the Home feed's Voices
  /// tab simply shows none in live mode, the same way the church race does above.
  Future<List<RecentReading>> fetchRecentReadings() async => const [];

  @override
  Future<ReportQueue> fetchReportQueue() async {
    final body = _map(await _client.get('/v1/admin/voice-overs', auth: true));
    final stats = _map(body['stats']);
    return ReportQueue(
      items: [
        for (final item in _list(body['items']))
          ReportedRecording.fromJson(item, resolve: _client.resolve),
      ],
      awaitingReview: stats['awaitingReview'] as int,
      totalReports: stats['totalReports'] as int,
      removedThisWeek: stats['removedThisWeek'] as int,
    );
  }

  @override
  Future<VoiceOverStatus> moderate(
    String voiceOverId,
    ModerationAction action,
  ) async {
    final body = _map(
      await _client.post(
        '/v1/admin/voice-overs/${Uri.encodeComponent(voiceOverId)}/decision',
        body: {'action': action.apiValue},
        auth: true,
      ),
    );
    return VoiceOverStatus.parse(body['status'] as String?);
  }
}
