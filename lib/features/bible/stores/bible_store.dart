import '../../../shared/loadable_store.dart';
import '../api/bible_repository.dart';
import '../models/book.dart';
import '../models/edition.dart';
import '../models/progress.dart';
import '../models/reading.dart';
import '../models/report.dart';
import '../models/verse.dart';

/// Bible text size on the chapter screen: the verse size, and the size of the "A" that picks it.
enum TextSize {
  small(16, 13),
  medium(19, 16),
  large(24, 20);

  const TextSize(this.verse, this.button);

  final double verse;
  final double button;
}

/// Bible state: editions, books, Genesis 1 with its one reading per verse, your progress, reports
/// and the admin queue.
///
/// One voice per verse, first come, first served, and one verse per book for each reader. Your
/// Genesis reading counts everywhere at once: your level, Genesis, the English round and your
/// church's score in the race.
class BibleStore extends LoadableStore {
  BibleStore(this._repository);

  static const _myLanguage = 'English';

  final BibleRepository _repository;

  String _language = _myLanguage;
  List<Edition> _editions = const [];
  List<Book> _books = const [];
  VerseOfTheDay? _verseOfTheDay;
  Chapter? _chapter;
  Map<int, Reading> _readings = const {};
  List<ChurchStanding> _race = const [];
  int _booksBefore = 0;
  List<ReportedRecording> _reports = const [];
  int _removedThisWeek = 0;
  final Set<int> _reported = {};
  int _nextReportId = 0;
  TextSize _textSize = TextSize.medium;

  @override
  Future<void> fetch() async {
    // In parallel, and awaited together so a failure in any of them reaches load().
    final (editions, books, votd, chapter, readings, race, booksVoiced, queue) = await (
      _repository.fetchEditions(),
      _repository.fetchBooks(_language),
      _repository.fetchVerseOfTheDay(_language),
      _repository.fetchChapter(_language, 'Genesis', 1),
      _repository.fetchReadings(_language, 'Genesis', 1),
      _repository.fetchChurchRace(),
      _repository.fetchMyBooksVoiced(),
      _repository.fetchReportQueue(),
    ).wait;
    _editions = editions;
    _books = books;
    _verseOfTheDay = votd;
    _chapter = chapter;
    _readings = {...readings};
    _race = race;
    _booksBefore = booksVoiced;
    _reports = queue.items;
    _removedThisWeek = queue.removedThisWeek;
  }

  // Editions

  String get language => _language;
  List<Edition> get editions => _editions;
  Edition get edition => _editions.firstWhere((e) => e.language == _language);

  /// Verses voiced in the current round of the chosen edition, yours included.
  int get editionVoiced => edition.voicedVerses + (_language == _myLanguage && myVerse != null ? 1 : 0);

  void setLanguage(String language) {
    if (language == _language) return;
    _language = language;
    notifyListeners();
  }

  // Your progress

  /// The Genesis 1 verse you read, or null.
  int? get myVerse {
    for (final e in _readings.entries) {
      if (e.value.isMine) return e.key;
    }
    return null;
  }

  int get booksVoiced => _booksBefore + (myVerse != null ? 1 : 0);
  Level get level => Level.forBooks(booksVoiced);
  int? get booksToNextLevel => Level.booksToNext(booksVoiced);

  /// Books, with your Genesis reading added to Genesis.
  List<Book> get books => [
    for (final b in _books)
      if (b.name == 'Genesis' && myVerse != null)
        b.copyWith(voicedVerses: b.voicedVerses + 1, myVerse: 'Genesis 1:$myVerse')
      else
        b,
  ];

  List<ChurchStanding> get churchRace => [
    for (final c in _race) c.isMine && myVerse != null ? c.copyWith(verses: c.verses + 1) : c,
  ];

  VerseOfTheDay get verseOfTheDay => _verseOfTheDay!;

  // Genesis 1

  Chapter get chapter => _chapter!;

  Reading? readingOf(int verse) => _readings[verse];

  /// The first verse still waiting for a voice, or null when every verse has one.
  int? get nextOpenVerse {
    for (final v in chapter.verses) {
      if (!_readings.containsKey(v.number)) return v.number;
    }
    return null;
  }

  /// One verse per book: you can read here until you have read a verse of Genesis.
  bool get canRead => myVerse == null;

  /// The verse to open when you tap [verse]: an open verse hands you the first one in line.
  int verseToRead(int verse) {
    if (_readings.containsKey(verse) || !canRead) return verse;
    return nextOpenVerse ?? verse;
  }

  Future<void> upload(int verse, Duration length) async {
    final reading = await _repository.uploadReading(chapter.verse(verse), length);
    _readings = {..._readings, verse: reading};
    notifyListeners();
  }

  TextSize get textSize => _textSize;

  void setTextSize(TextSize size) {
    if (size == _textSize) return;
    _textSize = size;
    notifyListeners();
  }

  // Reports

  bool hasReported(int verse) => _reported.contains(verse);

  /// Reports the recording of [verse] and returns its queue item, with your report counted.
  Future<ReportedRecording> report(int verse, String reason) async {
    await _repository.reportRecording(chapter.verse(verse), reason);
    final index = _reports.indexWhere((r) => r.verse == verse && r.isOpen);
    final ReportedRecording item;
    if (index >= 0) {
      final existing = _reports[index];
      item = existing.copyWith(reasons: {...existing.reasons, reason: (existing.reasons[reason] ?? 0) + 1});
      _reports = [..._reports]..[index] = item;
    } else {
      item = ReportedRecording(
        id: 'mine-${_nextReportId++}',
        reference: chapter.verse(verse).reference,
        verse: verse,
        readerId: _readings[verse]?.readerId,
        reasons: {reason: 1},
      );
      _reports = [..._reports, item];
    }
    _reported.add(verse);
    notifyListeners();
    return item;
  }

  // Admin

  /// Open reports first, most reports first; decided ones at the end.
  List<ReportedRecording> get reportQueue {
    final list = [..._reports];
    final order = {for (var i = 0; i < list.length; i++) list[i].id: i};
    list.sort((a, b) {
      if (a.isOpen != b.isOpen) return a.isOpen ? -1 : 1;
      final byReports = b.reports.compareTo(a.reports);
      return byReports != 0 ? byReports : order[a.id]!.compareTo(order[b.id]!);
    });
    return list;
  }

  int get openReports => _reports.where((r) => r.isOpen).length;
  int get totalReports => _reports.fold(0, (sum, r) => sum + r.reports);
  int get removedThisWeek => _removedThisWeek;

  ReportedRecording reportById(String id) => _reports.firstWhere((r) => r.id == id);

  /// Takes the recording down; its verse opens for the next person.
  Future<void> removeRecording(String id) async {
    await _repository.resolveReport(id, remove: true);
    final item = reportById(id);
    _setStatus(id, ReportStatus.removed);
    _removedThisWeek++;
    if (item.verse case final verse?) {
      _readings = {..._readings}..remove(verse);
      _reported.remove(verse);
    }
    notifyListeners();
  }

  Future<void> keepRecording(String id) async {
    await _repository.resolveReport(id, remove: false);
    _setStatus(id, ReportStatus.kept);
    notifyListeners();
  }

  void _setStatus(String id, ReportStatus status) {
    _reports = [for (final r in _reports) r.id == id ? r.copyWith(status: status) : r];
  }
}
