import 'dart:ui' show TextDirection;

import '../../../app/api/api_exception.dart';
import '../../../shared/audio/recorder.dart';
import '../../../shared/loadable_store.dart';
import '../../library/offline/offline_library.dart';
import '../api/bible_repository.dart';
import '../models/reading.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'bible_store.dart';

/// One chapter on screen: its verses and the one voice-over of each voiced verse.
///
/// The text comes from a downloaded copy when there is one (so the chapter reads offline), else
/// from the API. Voices always come from the API; offline they are simply unavailable.
class ChapterStore extends LoadableStore {
  ChapterStore({
    required this._repository,
    required this._bible,
    required this.version,
    required this.bookId,
    required this.number,
    this._offline,
  });

  final BibleRepository _repository;
  final BibleStore _bible;
  final OfflineLibrary? _offline;
  final String version;
  final String bookId;
  final int number;

  Chapter? _chapter;
  Map<int, Reading> _readings = const {};
  int? _downloadedChapterCount;
  bool _voicesUnavailable = false;
  TextDirection _textDirection = TextDirection.ltr;

  @override
  Future<void> fetch() async {
    final book = await _offline?.read(version, bookId);
    final downloaded = book?.chapter(number);
    _downloadedChapterCount = downloaded == null ? null : book!.chapters.length;
    _textDirection = book?.textDirection ?? _translationDirection();
    if (downloaded != null) {
      _chapter = downloaded;
      try {
        _readings = await _repository.fetchReadings(version, bookId, number);
        _voicesUnavailable = false;
      } on NetworkError {
        _readings = const {};
        _voicesUnavailable = true;
      }
      return;
    }
    // Future.wait rethrows the first failure as it is, so a NetworkError stays a NetworkError.
    final results = await Future.wait<Object>([
      _repository.fetchChapter(version, bookId, number),
      _repository.fetchReadings(version, bookId, number),
    ]);
    final chapter = results[0] as Chapter;
    final readings = results[1] as Map<int, Reading>;
    _chapter = chapter;
    _readings = readings;
    _voicesUnavailable = false;
  }

  Chapter get chapter => _chapter!;

  /// Read from the copy saved on this device.
  bool get isFromDownload => _downloadedChapterCount != null;

  int? get downloadedChapterCount => _downloadedChapterCount;

  /// Offline: the text is here but the voices are not.
  bool get voicesUnavailable => _voicesUnavailable;

  /// Which way this chapter's text runs: from the downloaded copy, else from its translation.
  TextDirection get textDirection => _textDirection;

  TextDirection _translationDirection() {
    for (final edition in _bible.editions) {
      if (edition.id == version) return edition.textDirection;
    }
    return TextDirection.ltr;
  }

  Reading? readingOf(int verse) => _readings[verse];

  /// The first verse still waiting for a voice, or null when every verse has one.
  int? get nextOpenVerse {
    for (final v in chapter.verses) {
      if (!_readings.containsKey(v.number)) return v.number;
    }
    return null;
  }

  /// One verse per book: you can voice a verse here until you have voiced one in this book.
  bool get canRead => _bible.canRead(bookId);

  /// Uploads your reading of [verse]. First come, first served: when the server refuses, the
  /// chapter (or your voice-overs) are reloaded so the screen shows why.
  Future<Reading> upload(int verse, RecordedClip clip) async {
    final target = chapter.verse(verse)!;
    try {
      final reading = await _repository.uploadReading(version: version, verse: target, clip: clip);
      _readings = {..._readings, verse: reading};
      _bible.recordMine(MyVoiceOver(bookId: bookId, version: version, chapter: number, verse: verse, status: reading.status));
      notifyListeners();
      return reading;
    } on Conflict catch (e) {
      if (e.code == 'book_limit') {
        await _bible.reloadMine();
      } else {
        await _refreshReadings();
      }
      rethrow;
    }
  }

  Future<void> _refreshReadings() async {
    try {
      _readings = await _repository.fetchReadings(version, bookId, number);
      notifyListeners();
    } on ApiException {
      // Keep what is shown; the error that brought us here is what the user needs to see.
    }
  }

  /// Reports the voice-over of [verse] once. A second report is refused by the server.
  Future<ReportOutcome> report(int verse, ReportReason reason, {String? description}) async {
    final reading = _readings[verse]!;
    try {
      final outcome = await _repository.reportRecording(reading, reason, description: description);
      _readings = {..._readings, verse: reading.copyWith(reportedByMe: true, status: outcome.status)};
      notifyListeners();
      return outcome;
    } on Conflict {
      _readings = {..._readings, verse: reading.copyWith(reportedByMe: true)};
      notifyListeners();
      rethrow;
    }
  }
}
