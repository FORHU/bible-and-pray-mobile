import '../../../app/api/api_exception.dart';
import '../../../shared/audio/recorder.dart';
import '../../../shared/people.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/recent_reading.dart';
import '../models/recording_agreement.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'bible_repository.dart';
import 'mock_bible_data.dart';

export 'bible_repository.dart';

/// One voice-over in the example data.
class _Voice {
  _Voice({
    required this.id,
    required this.version,
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.readerId,
    required this.seconds,
    this.status = VoiceOverStatus.active,
    Set<String>? reporters,
    this.reasons = const {},
  }) : reporters = reporters ?? {};

  final String id;
  final String version;
  final String bookId;
  final int chapter;
  final int verse;

  /// An example person's id, or null for you.
  final String? readerId;
  final int seconds;
  VoiceOverStatus status;

  /// Who reported it ("me" for you) and why, counting reports made before the example starts.
  final Set<String> reporters;
  Map<ReportReason, int> reasons;
  final notes = <String>[];

  bool get mine => readerId == null;
  int get reportCount => reasons.values.fold(0, (a, b) => a + b);
}

/// Serves example data with a short delay, like a network would, and keeps the API's rules: one
/// voice per verse, one per reader per book, one report per listener, flagged at six reports, and
/// chapters marked read per translation.
class MockBibleRepository implements BibleRepository {
  MockBibleRepository({this.latency = const Duration(milliseconds: 250)}) {
    _seed();
  }

  final Duration latency;

  /// Whether the example reader has accepted the recording agreement. Accepted by default, so the
  /// example app records straight away; tests set it to false to walk through the agreement.
  bool agreedToRecording = true;

  /// The agreement's version in the example data. Tests change it to act out new wording.
  String recordingAgreementVersion = 'example-1';

  RecordingAgreement get _agreement => RecordingAgreement(
    version: recordingAgreementVersion,
    title: 'Before you record',
    body: const [
      'You agree to share your recording of this verse with other readers of Bible and Pray.',
      "Your recording can be saved on readers' phones to listen offline.",
    ],
    accepted: agreedToRecording,
  );

  static const _me = 'me';
  static const flagAt = 6;

  final _voices = <_Voice>[];

  /// Chapters you marked read: version → book → chapters.
  final _read = <String, Map<String, Set<int>>>{
    'en-asv': MockBibleData.myReading(),
  };
  var _nextId = 0;
  var _removedThisWeek = 2;

  void _seed() {
    _Voice add(
      String version,
      String bookId,
      int chapter,
      int verse,
      String? reader, {
      VoiceOverStatus status = VoiceOverStatus.active,
      Map<ReportReason, int> reasons = const {},
    }) {
      final voice = _Voice(
        id: 'vo-${_nextId++}',
        version: version,
        bookId: bookId,
        chapter: chapter,
        verse: verse,
        readerId: reader,
        seconds: 4 + verse % 7,
        status: status,
        reasons: reasons,
      );
      _voices.add(voice);
      return voice;
    }

    for (var v = 1; v <= MockBibleData.genesis1Asv.length; v++) {
      if (MockBibleData.genesisVoiced(v)) {
        add('en-asv', 'genesis', 1, v, MockBibleData.genesisReader(v));
      }
    }
    add('en-asv', 'psalms', 23, 1, MockBibleData.verseOfTheDayReader);
    for (final (bookId, chapter, verse) in MockBibleData.myVoiceOvers) {
      add('en-asv', bookId, chapter, verse, null);
    }
    // The moderation queue: Genesis 1:7 reached six reports; two more are being reviewed.
    _voices.firstWhere((v) => v.bookId == 'genesis' && v.verse == 7)
      ..status = VoiceOverStatus.flagged
      ..reasons = {
        ReportReason.unclear: 3,
        ReportReason.wrongVerse: 2,
        ReportReason.other: 1,
      }
      ..notes.add('Music plays over the reading');
    add(
      'en-asv',
      'psalms',
      51,
      3,
      'p7',
      status: VoiceOverStatus.underReview,
      reasons: {ReportReason.profanity: 4, ReportReason.inappropriate: 3},
    );
    add(
      'en-asv',
      'john',
      3,
      8,
      'p3',
      status: VoiceOverStatus.flagged,
      reasons: {ReportReason.wrongVerse: 6},
    );
  }

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  /// German names for de-tkw; English for the others (the Arabic example keeps English book names).
  static String _name(String version, (String, String, int, int) book) =>
      version == 'de-tkw' ? book.$2 : book.$1;

  (String, String, int, int)? _canon(String bookId) {
    for (final b in MockBibleData.canon) {
      if (MockBibleData.idOf(b.$1) == bookId) return b;
    }
    return null;
  }

  Edition _edition(String version) => MockBibleData.editions.firstWhere(
    (e) => e.id == version,
    orElse: () => throw const NotFound('Version not found.'),
  );

  List<_Voice> _live(String version) => [
    for (final v in _voices)
      if (v.version == version && v.status != VoiceOverStatus.removed) v,
  ];

  int _added(String version, [String? bookId]) => _voices
      .where(
        (v) =>
            v.version == version &&
            v.mine &&
            v.id.startsWith('new-') &&
            (bookId == null || v.bookId == bookId),
      )
      .length;

  @override
  Future<RecordingAgreement> fetchRecordingAgreement() => _respond(() => _agreement);

  @override
  Future<RecordingAgreement> acceptRecordingAgreement(String version) => _respond(() {
    if (version != recordingAgreementVersion) {
      throw const Conflict('The recording agreement has changed. Read the new one and agree again.', 'agreement_outdated');
    }
    agreedToRecording = true;
    return _agreement;
  });

  @override
  Future<List<Edition>> fetchEditions() => _respond(
    () => [
      for (final e in MockBibleData.editions)
        e.withVoiced(e.voicedVerses + _added(e.id)),
    ],
  );

  @override
  Future<List<Book>> fetchBooks(String version) => _respond(() {
    final edition = _edition(version);
    final share = edition.voicedVerses / Edition.defaultTotalVerses;
    return [
      for (var i = 0; i < MockBibleData.canon.length; i++)
        () {
          final b = MockBibleData.canon[i];
          final id = MockBibleData.idOf(b.$1);
          final chapters = version == 'de-tkw'
              ? MockBibleData.germanChapters[id] ?? b.$3
              : b.$3;
          // Matthew is finished; the rest have a share of voices like their edition.
          final voiced = id == 'matthew'
              ? b.$4
              : (b.$4 * share).round() + _added(version, id);
          return Book(
            id: id,
            name: _name(version, b),
            order: i + 1,
            chapters: chapters,
            totalVerses: b.$4,
            voicedVerses: voiced,
          );
        }(),
    ];
  });

  List<String> _text(String version, String bookId, int chapter) {
    if (bookId == 'genesis' && chapter == 1) {
      return switch (version) {
        'de-tkw' => MockBibleData.genesis1Tkw,
        'arb-kehm' => MockBibleData.genesis1Kehm,
        _ => MockBibleData.genesis1Asv,
      };
    }
    if (bookId == 'psalms' && chapter == 23 && version == 'en-asv') {
      return MockBibleData.psalm23Asv;
    }
    final name = _name(version, _canon(bookId)!);
    return [
      for (var v = 1; v <= 12; v++)
        '$name $chapter:$v (example text; the app shows the real text from the API).',
    ];
  }

  /// The book, after checking [version] has [chapter] in it (German Joel has four, English three).
  (String, String, int, int) _bookWith(
    String version,
    String bookId,
    int chapter,
  ) {
    _edition(version);
    final book = _canon(bookId);
    final chapters = book == null
        ? 0
        : (version == 'de-tkw'
              ? MockBibleData.germanChapters[bookId] ?? book.$3
              : book.$3);
    if (book == null || chapter < 1 || chapter > chapters) {
      throw const NotFound('Book or chapter not found.');
    }
    return book;
  }

  @override
  Future<Chapter> fetchChapter(String version, String bookId, int chapter) =>
      _respond(() {
        final book = _bookWith(version, bookId, chapter);
        final name = _name(version, book);
        final text = _text(version, bookId, chapter);
        return Chapter(
          book: name,
          bookId: bookId,
          number: chapter,
          verses: [
            for (var i = 0; i < text.length; i++)
              Verse(
                book: name,
                bookId: bookId,
                chapter: chapter,
                number: i + 1,
                text: text[i],
              ),
          ],
        );
      });

  Reading _reading(_Voice v) {
    final person = v.readerId == null ? null : personById(v.readerId!);
    return Reading(
      id: v.id,
      readerName: person?.name ?? 'You',
      readerId: v.readerId,
      seconds: v.seconds,
      status: v.status,
      mine: v.mine,
      reportedByMe: v.reporters.contains(_me),
    );
  }

  @override
  Future<Map<int, Reading>> fetchReadings(
    String version,
    String bookId,
    int chapter,
  ) => _respond(
    () => {
      for (final v in _live(version))
        if (v.bookId == bookId && v.chapter == chapter) v.verse: _reading(v),
    },
  );

  @override
  Future<List<MyVoiceOver>> fetchMyVoiceOvers() => _respond(
    () => [
      for (final v in _voices)
        if (v.mine)
          MyVoiceOver(
            bookId: v.bookId,
            version: v.version,
            chapter: v.chapter,
            verse: v.verse,
            status: v.status,
          ),
    ],
  );

  @override
  Future<Reading> uploadReading({
    required String version,
    required Verse verse,
    required RecordedClip clip,
  }) => _respond(() {
    if (_voices.any(
      (v) =>
          v.mine &&
          v.bookId == verse.bookId &&
          v.status != VoiceOverStatus.removed,
    )) {
      throw const Conflict(
        'You have already contributed a voice-over for this book.',
        'book_limit',
      );
    }
    if (_live(version).any(
      (v) =>
          v.bookId == verse.bookId &&
          v.chapter == verse.chapter &&
          v.verse == verse.number,
    )) {
      throw const Conflict(
        'This verse already has a voice-over contributed by another user.',
        'verse_taken',
      );
    }
    final seconds = clip.length.inMilliseconds < 3000
        ? 3
        : (clip.length.inMilliseconds / 1000).round();
    final voice = _Voice(
      id: 'new-${_nextId++}',
      version: version,
      bookId: verse.bookId,
      chapter: verse.chapter,
      verse: verse.number,
      readerId: null,
      seconds: seconds,
    );
    _voices.add(voice);
    return _reading(voice);
  });

  _Voice _find(String id) => _voices.firstWhere(
    (v) => v.id == id && v.status != VoiceOverStatus.removed,
    orElse: () => throw const NotFound('Voice-over not found.'),
  );

  @override
  Future<ReportOutcome> reportRecording(
    Reading reading,
    ReportReason reason, {
    String? description,
  }) => _respond(() {
    final voice = _find(reading.id);
    if (voice.mine) {
      throw const Forbidden(
        'You cannot report your own voice-over.',
        'own_voice_over',
      );
    }
    if (!voice.reporters.add(_me)) {
      throw const Conflict(
        'You have already reported this voice-over.',
        'already_reported',
      );
    }
    voice.reasons = {
      ...voice.reasons,
      reason: (voice.reasons[reason] ?? 0) + 1,
    };
    final note = description?.trim();
    if (reason == ReportReason.other && note != null && note.isNotEmpty) {
      voice.notes.add(note);
    }
    if (voice.reportCount >= flagAt && voice.status == VoiceOverStatus.active) {
      voice.status = VoiceOverStatus.flagged;
    }
    return ReportOutcome(reportCount: voice.reportCount, status: voice.status);
  });

  // Other people, for the example and tests: someone else voices a verse, or reports one.

  /// [readerId] (an example person) voices a verse, as another reader might at any moment.
  void addExampleVoice(
    String version,
    String bookId,
    int chapter,
    int verse,
    String readerId,
  ) {
    _voices.add(
      _Voice(
        id: 'vo-${_nextId++}',
        version: version,
        bookId: bookId,
        chapter: chapter,
        verse: verse,
        readerId: readerId,
        seconds: 5,
      ),
    );
  }

  /// Another listener reports [voiceOverId].
  Future<void> addExampleReport(String voiceOverId, ReportReason reason) async {
    final voice = _find(voiceOverId);
    voice.reporters.add('listener-${voice.reporters.length}');
    voice.reasons = {
      ...voice.reasons,
      reason: (voice.reasons[reason] ?? 0) + 1,
    };
    if (voice.reportCount >= flagAt && voice.status == VoiceOverStatus.active) {
      voice.status = VoiceOverStatus.flagged;
    }
  }

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String version) async {
    final chapter = await fetchChapter(version, 'psalms', 23);
    final readings = await fetchReadings(version, 'psalms', 23);
    return VerseOfTheDay(verse: chapter.verses.first, reading: readings[1]);
  }

  @override
  Future<Map<String, Set<int>>> fetchReadChapters(String version) =>
      _respond(() {
        _edition(version);
        return {
          for (final MapEntry(:key, :value) in (_read[version] ?? {}).entries)
            if (value.isNotEmpty) key: {...value},
        };
      });

  @override
  Future<Set<int>> setChapterRead(
    String version,
    String bookId,
    int chapter, {
    required bool read,
  }) => _respond(() {
    _bookWith(version, bookId, chapter);
    final chapters = (_read[version] ??= {})[bookId] ??= {};
    read ? chapters.add(chapter) : chapters.remove(chapter);
    return {...chapters};
  });

  @override
  Future<List<ChurchStanding>> fetchChurchRace() =>
      _respond(() => MockBibleData.churchRace);

  @override
  Future<List<RecentReading>> fetchRecentReadings() async {
    const version = 'en-asv';
    const bookId = 'genesis';
    const chapterNumber = 1;
    final chapter = await fetchChapter(version, bookId, chapterNumber);
    final readings = await fetchReadings(version, bookId, chapterNumber);
    final voiced = [
      for (final verse in chapter.verses)
        if (readings[verse.number] case final reading?) (verse, reading),
    ]..sort((a, b) => b.$1.number.compareTo(a.$1.number));
    final now = DateTime.now();
    return [
      for (var i = 0; i < voiced.length; i++)
        RecentReading(
          verse: voiced[i].$1,
          reading: voiced[i].$2,
          occurredAt: now.subtract(Duration(minutes: 9 + i * 18)),
        ),
    ];
  }

  String _reference(_Voice v) =>
      '${_name(v.version, _canon(v.bookId)!)} ${v.chapter}:${v.verse}';

  @override
  Future<ReportQueue> fetchReportQueue() => _respond(() {
    final items = [
      for (final v in _voices)
        if (v.status.awaitingReview) v,
    ]..sort((a, b) => b.reportCount.compareTo(a.reportCount));
    return ReportQueue(
      items: [
        for (final v in items)
          ReportedRecording(
            id: v.id,
            reference: _reference(v),
            readerName: v.readerId == null
                ? 'You'
                : personById(v.readerId!).name,
            readerId: v.readerId,
            reasons: v.reasons,
            status: v.status,
            notes: List.of(v.notes),
            bookId: v.bookId,
            chapter: v.chapter,
            verse: v.verse,
          ),
      ],
      awaitingReview: items.length,
      totalReports: _voices.fold(0, (sum, v) => sum + v.reportCount),
      removedThisWeek: _removedThisWeek,
    );
  });

  @override
  Future<VoiceOverStatus> moderate(
    String voiceOverId,
    ModerationAction action,
  ) => _respond(() {
    final voice = _find(voiceOverId);
    final allowed = switch (action) {
      ModerationAction.review => voice.status == VoiceOverStatus.flagged,
      ModerationAction.approve => voice.status != VoiceOverStatus.approved,
      ModerationAction.remove => true,
    };
    if (!allowed) {
      throw const Conflict(
        'This voice-over cannot change that way.',
        'invalid_transition',
      );
    }
    voice.status = switch (action) {
      ModerationAction.review => VoiceOverStatus.underReview,
      ModerationAction.approve => VoiceOverStatus.approved,
      ModerationAction.remove => VoiceOverStatus.removed,
    };
    if (action == ModerationAction.remove) _removedThisWeek++;
    return voice.status;
  });
}
