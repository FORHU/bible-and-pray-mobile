import '../../../app/api/api_exception.dart';
import '../../../shared/bidi.dart';
import '../../../shared/loadable_store.dart';
import '../api/bible_preferences.dart';
import '../api/bible_repository.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/recent_reading.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'read_chapters_store.dart';

/// Bible text size on the chapter screen: the verse size, and the size of the "A" that picks it.
enum TextSize {
  small(16, 13),
  medium(19, 16),
  large(24, 20);

  const TextSize(this.verse, this.button);

  final double verse;
  final double button;
}

/// Bible state shared by every screen: the translations (English first, the default), the chosen
/// one, its 66 books with the chapters you read, your voice-overs (one per book, 66 at most), the
/// verse of the day and, for moderators, the report queue. A chapter's verses and voices live in a
/// `ChapterStore`; the chapters you marked read in [reading].
class BibleStore extends LoadableStore {
  BibleStore(
    this._repository, {
    BiblePreferences? preferences,
    bool Function()? isStaff,
    ReadChaptersStore? reading,
  }) : _preferences = preferences ?? MemoryBiblePreferences(),
       _isStaff = isStaff ?? (() => false),
       reading = reading ?? ReadChaptersStore(_repository) {
    this.reading.addListener(notifyListeners);
  }

  /// English, the default language.
  static const defaultVersion = 'en-asv';

  final BibleRepository _repository;
  final BiblePreferences _preferences;
  final bool Function() _isStaff;

  BibleRepository get repository => _repository;

  /// The chapters you marked read (your reading, separate from voice-overs).
  final ReadChaptersStore reading;

  List<Edition> _editions = const [];
  List<String> _languages = const [];
  String _version = defaultVersion;
  final _books = <String, List<Book>>{};
  final _circleEditions = <String, String>{};
  bool _booksLoading = false;
  Object? _booksError;
  List<MyVoiceOver> _mine = const [];
  VerseOfTheDay? _verseOfTheDay;
  List<ChurchStanding> _race = const [];
  List<RecentReading> _recentReadings = const [];
  List<ReportedRecording> _reports = const [];
  int _removedThisWeek = 0;
  int _totalReports = 0;
  TextSize _textSize = TextSize.medium;

  @override
  Future<void> fetch() async {
    // What this device remembers of your reading shows even when the rest cannot load (offline).
    await reading.restore();
    final saved = await _preferences.readVersion();
    _editions = await _repository.fetchEditions();
    _languages = List.unmodifiable(
      _editions.map((edition) => edition.language).toSet(),
    );
    _version = _pick(saved);
    final staff = _isStaff();
    // Future.wait rethrows the first failure as it is, so the screen can tell offline from broken.
    final results = await Future.wait<Object?>([
      _repository.fetchBooks(_version),
      _myVoiceOvers(),
      _optional(() => _repository.fetchVerseOfTheDay(_version)),
      _repository.fetchChurchRace(),
      staff
          ? _optional(_repository.fetchReportQueue)
          : Future<ReportQueue?>.value(),
      reading.sync(_version),
      _optional(_repository.fetchRecentReadings),
    ]);
    _books[_version] = results[0] as List<Book>;
    _mine = results[1] as List<MyVoiceOver>;
    _verseOfTheDay = results[2] as VerseOfTheDay?;
    _race = results[3] as List<ChurchStanding>;
    _applyQueue(results[4] as ReportQueue?);
    _recentReadings = results[6] as List<RecentReading>? ?? const [];
  }

  /// The saved translation if the API still offers it, else English, else the first.
  String _pick(String? saved) {
    bool offered(String? id) => _editions.any((e) => e.id == id);
    if (offered(saved)) return saved!;
    if (offered(defaultVersion)) return defaultVersion;
    return _editions.first.id;
  }

  /// Without an account (or with an expired one) you have voiced nothing yet.
  Future<List<MyVoiceOver>> _myVoiceOvers() async {
    try {
      return await _repository.fetchMyVoiceOvers();
    } on Unauthorized {
      return const [];
    }
  }

  /// Parts of the screen that may be missing without failing the whole Bible tab.
  static Future<T?> _optional<T>(Future<T> Function() load) async {
    try {
      return await load();
    } on ApiException {
      return null;
    }
  }

  // Translations and languages

  List<Edition> get editions => _editions;
  String get version => _version;
  Edition get edition => _editions.firstWhere((e) => e.id == _version);
  String get language => edition.language;

  /// Each language once, in the API's order.
  List<String> get languages => _languages;

  List<Edition> editionsIn(String language) => [
    for (final e in _editions)
      if (e.language == language) e,
  ];

  Future<void> setLanguage(String language) async {
    if (language == this.language) return;
    final first = editionsIn(language);
    if (first.isNotEmpty) await setVersion(first.first.id);
  }

  /// Chooses a translation, remembers it, and loads its books if they are not loaded yet.
  Future<void> setVersion(String id) async {
    if (id == _version || !_editions.any((e) => e.id == id)) return;
    _version = id;
    // Loading and failure belong to the translation left behind, not to this one.
    _booksLoading = false;
    _booksError = null;
    notifyListeners();
    await Future.wait([
      _preferences.writeVersion(id),
      if (!_books.containsKey(id)) _loadBooks(id),
      _reloadVerseOfTheDay(id),
      reading.sync(id),
    ]);
  }

  Future<void> _loadBooks(String id) async {
    _booksLoading = true;
    _booksError = null;
    notifyListeners();
    try {
      _books[id] = await _repository.fetchBooks(id);
    } catch (e) {
      if (id == _version && !_books.containsKey(id)) _booksError = e;
    } finally {
      // A slower answer for a translation left behind says nothing about the chosen one.
      if (id == _version) _booksLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadVerseOfTheDay(String id) async {
    final votd = await _optional(() => _repository.fetchVerseOfTheDay(id));
    if (id != _version) return;
    _verseOfTheDay = votd;
    notifyListeners();
  }

  bool get booksLoading => _booksLoading;
  Object? get booksError => _booksError;

  Future<void> retryBooks() => _loadBooks(_version);

  /// The chosen translation's books, each with the chapters you read and your voiced verse in it.
  List<Book> get books {
    final list = _books[_version] ?? const <Book>[];
    return [for (final book in list) _withReadingProgress(book)];
  }

  Book _withReadingProgress(Book b) => b.copyWith(
    chaptersRead: reading
        .chaptersIn(_version, b.id)
        .where((c) => c <= b.chapters)
        .length,
    myVerse: switch (_liveIn(b.id)) {
      final mine? =>
        '${isolateDirection(b.name)} ${mine.chapter}:${mine.verse}',
      null => null,
    },
  );

  Book? bookById(String id) {
    for (final b in _books[_version] ?? const <Book>[]) {
      if (b.id == id) return _withReadingProgress(b);
    }
    return null;
  }

  /// How many chapters [bookId] has in [version], once that translation's books have loaded.
  int? chapterCountIn(String version, String bookId) {
    for (final b in _books[version] ?? const <Book>[]) {
      if (b.id == bookId) return b.chapters;
    }
    return null;
  }

  /// The translation to open a circle's reading in: the one you last switched to in a reading the
  /// circle set in [assigned], else [assigned] itself. Kept until the app closes.
  String circleEditionFor(String assigned) {
    final chosen = _circleEditions[assigned];
    return _editions.any((e) => e.id == chosen) ? chosen! : assigned;
  }

  void rememberCircleEdition(String assigned, String chosen) =>
      _circleEditions[assigned] = chosen;

  // Your voice-overs

  List<MyVoiceOver> get myVoiceOvers => _mine;

  MyVoiceOver? _liveIn(String bookId) {
    for (final m in _mine) {
      if (m.bookId == bookId && m.isLive) return m;
    }
    return null;
  }

  /// "Psalms 23:4" when you voiced a verse of [bookId] (named in the chosen translation).
  String? myVerseIn(String bookId) => bookById(bookId)?.myVerse;

  /// The chapter holding the verse you voiced in [bookId] (still live), or null. Distinct from
  /// [ReadChaptersStore.chaptersIn]: reading and voicing are different completion states.
  int? myVoicedChapterIn(String bookId) => _liveIn(bookId)?.chapter;

  /// One verse per book: you can voice a verse of [bookId] until you have voiced one.
  /// (Voicing, not reading: the chapters you read are in [reading].)
  bool canRead(String bookId) => _liveIn(bookId) == null;

  int get booksVoiced => {
    for (final m in _mine)
      if (m.isLive) m.bookId,
  }.length;
  Level get level => Level.forBooks(booksVoiced);
  int? get booksToNextLevel => Level.booksToNext(booksVoiced);

  /// The first book, in Bible order, you have not voiced a verse in yet.
  Book? get nextBookToRead {
    for (final b in _books[_version] ?? const <Book>[]) {
      if (canRead(b.id)) return _withReadingProgress(b);
    }
    return null;
  }

  /// A voice-over you just recorded: it counts for its book, your level and its edition at once.
  void recordMine(MyVoiceOver voiceOver) {
    _mine = [
      ..._mine.where(
        (m) =>
            !(m.bookId == voiceOver.bookId &&
                m.chapter == voiceOver.chapter &&
                m.verse == voiceOver.verse &&
                m.version == voiceOver.version),
      ),
      voiceOver,
    ];
    if (voiceOver.isLive) {
      final list = _books[voiceOver.version];
      if (list != null) {
        _books[voiceOver.version] = [
          for (final b in list)
            b.id == voiceOver.bookId
                ? b.copyWith(voicedVerses: b.voicedVerses + 1)
                : b,
        ];
      }
      _editions = [
        for (final e in _editions)
          e.id == voiceOver.version ? e.withVoiced(e.voicedVerses + 1) : e,
      ];
    }
    notifyListeners();
  }

  /// Asks the server again, after it refused an upload because of a voice-over this app missed.
  Future<void> reloadMine() async {
    _mine = await _myVoiceOvers();
    notifyListeners();
  }

  VerseOfTheDay? get verseOfTheDay => _verseOfTheDay;
  List<ChurchStanding> get churchRace => _race;

  /// Recent community voice-overs, newest first, for the Home feed's Voices tab. Empty in live
  /// mode until the backend has such an endpoint (see `ApiBibleRepository.fetchRecentReadings`).
  List<RecentReading> get recentReadings => _recentReadings;

  TextSize get textSize => _textSize;

  void setTextSize(TextSize size) {
    if (size == _textSize) return;
    _textSize = size;
    notifyListeners();
  }

  // Moderation

  bool get isStaff => _isStaff();

  void _applyQueue(ReportQueue? queue) {
    _reports = queue?.items ?? const [];
    _removedThisWeek = queue?.removedThisWeek ?? 0;
    _totalReports = queue?.totalReports ?? 0;
  }

  Future<void> refreshQueue() async {
    if (!isStaff) return;
    _applyQueue(await _repository.fetchReportQueue());
    notifyListeners();
  }

  /// Waiting ones first, most reported first; decided ones at the end, in queue order.
  List<ReportedRecording> get reportQueue {
    final order = {for (var i = 0; i < _reports.length; i++) _reports[i].id: i};
    return [..._reports]..sort((a, b) {
      if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
      final byReports = a.isOpen ? b.reports.compareTo(a.reports) : 0;
      return byReports != 0 ? byReports : order[a.id]!.compareTo(order[b.id]!);
    });
  }

  int get openReports => _reports.where((r) => r.isOpen).length;
  int get totalReports => _totalReports;
  int get removedThisWeek => _removedThisWeek;

  ReportedRecording reportById(String id) =>
      _reports.firstWhere((r) => r.id == id);

  Future<void> moderate(String id, ModerationAction action) async {
    final status = await _repository.moderate(id, action);
    _reports = [
      for (final r in _reports) r.id == id ? r.copyWith(status: status) : r,
    ];
    if (status == VoiceOverStatus.removed) _removedThisWeek++;
    notifyListeners();
  }

  @override
  void dispose() {
    reading.removeListener(notifyListeners);
    super.dispose();
  }
}
