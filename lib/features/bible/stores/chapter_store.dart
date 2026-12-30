import 'dart:ui' show TextDirection;

import '../../../app/api/api_exception.dart';
import '../../../shared/audio/recorder.dart';
import '../../../shared/loadable_store.dart';
import '../../library/models/offline_book.dart';
import '../../library/offline/offline_library.dart';
import '../../library/stores/offline_voices_store.dart';
import '../api/bible_repository.dart';
import '../models/reading.dart';
import '../models/recording_agreement.dart';
import '../models/report.dart';
import '../models/verse.dart';
import 'bible_store.dart';

/// One chapter on screen: its verses and the one voice-over of each voiced verse.
///
/// The text comes from a downloaded copy when there is one (so the chapter reads offline), else
/// from the API. Voices come from the API; offline, they play from the book's downloaded voices
/// when there are some, and are unavailable otherwise. Online, a voice that is also saved on the
/// device plays from the device.
class ChapterStore extends LoadableStore {
  ChapterStore({
    required this._repository,
    required this._bible,
    required this.version,
    required this.bookId,
    required this.number,
    this._offline,
    this._voices,
  });

  final BibleRepository _repository;
  final BibleStore _bible;
  final OfflineLibrary? _offline;
  final OfflineVoiceSource? _voices;
  final String version;
  final String bookId;
  final int number;

  Chapter? _chapter;
  Map<int, Reading> _readings = const {};
  OfflineBookInfo? _download;
  bool _voicesUnavailable = false;
  bool _voiceServiceUnavailable = false;
  bool _voicesFromDownload = false;
  TextDirection _textDirection = TextDirection.ltr;
  String? _downloadCitation;

  @override
  Future<void> fetch() async {
    final book = await _offline?.read(version, bookId);
    final downloaded = book?.chapter(number);
    _download = downloaded == null ? null : book!.info;
    _textDirection = book?.textDirection ?? _translationDirection();
    _downloadCitation = book?.citation;
    _voicesFromDownload = false;
    if (downloaded != null) {
      _chapter = downloaded;
      final readings = await _loadReadings(offlineText: true);
      if (_voicesUnavailable) {
        final saved = await _savedReadings();
        if (saved.isNotEmpty) {
          _readings = saved;
          _voicesUnavailable = false;
          _voicesFromDownload = true;
          return;
        }
      }
      _readings = await _withSaved(readings);
      return;
    }
    // Text is required; voice-over lookup is optional. The helper catches only failures from that
    // optional request, so a Bible text error still reaches LoadableStore and the retry screen.
    final results = await Future.wait<Object>([
      _repository.fetchChapter(version, bookId, number),
      _loadReadings(offlineText: false),
    ]);
    final chapter = results[0] as Chapter;
    final readings = results[1] as Map<int, Reading>;
    _chapter = chapter;
    _readings = await _withSaved(readings);
    _voicesUnavailable = false;
  }

  /// This chapter's downloaded voices, if any. A failure here only means none.
  Future<Map<int, Reading>> _savedReadings() async {
    try {
      return await _voices?.offlineReadings(version, bookId, number) ?? const {};
    } on Object catch (_) {
      return const {};
    }
  }

  /// [readings] with the device's copy attached to each voice that is also downloaded.
  Future<Map<int, Reading>> _withSaved(Map<int, Reading> readings) async {
    if (_voices == null || readings.isEmpty) return readings;
    final saved = await _savedReadings();
    if (saved.isEmpty) return readings;
    final merged = <int, Reading>{};
    for (final MapEntry(key: verse, value: reading) in readings.entries) {
      final copy = saved[verse];
      final path = copy?.localPath;
      // Only the very same recording: a voice replaced since the download streams the new one.
      merged[verse] = copy != null && copy.id == reading.id && path != null ? reading.copyWith(localPath: path) : reading;
    }
    return merged;
  }

  Future<Map<int, Reading>> _loadReadings({required bool offlineText}) async {
    _voicesUnavailable = false;
    _voiceServiceUnavailable = false;
    try {
      return await _repository.fetchReadings(version, bookId, number);
    } on NetworkError {
      if (offlineText) {
        _voicesUnavailable = true;
      } else {
        _voiceServiceUnavailable = true;
      }
      return const {};
    } on ApiException {
      _voiceServiceUnavailable = true;
      return const {};
    } on Object catch (_) {
      // A malformed or otherwise failed optional voice response must not hide readable Bible text.
      _voiceServiceUnavailable = true;
      return const {};
    }
  }

  Chapter get chapter => _chapter!;

  /// Read from the copy saved on this device.
  bool get isFromDownload => _download != null;

  /// The downloaded copy this chapter is read from, which names its translation when the catalogue
  /// of translations cannot load (offline). Null when read from the API.
  OfflineBookInfo? get download => _download;

  int? get downloadedChapterCount => _download?.chapterCount;

  /// Offline, playing the voices downloaded with the book (recording waits for a connection).
  bool get voicesFromDownload => _voicesFromDownload;

  /// Offline: the text is here but the voices are not.
  bool get voicesUnavailable => _voicesUnavailable;

  /// The voice-over request failed while the chapter text remains available.
  bool get voiceServiceUnavailable => _voiceServiceUnavailable;

  bool get voiceUnavailable => _voicesUnavailable || _voiceServiceUnavailable;

  /// The translation's credit line saved with the downloaded copy, for when the catalogue of
  /// translations cannot load (offline). Null when not read from a download, or saved without one.
  String? get downloadCitation => _downloadCitation;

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

  /// The agreement a signed-in reader accepts before recording, and whether they have.
  Future<RecordingAgreement> recordingAgreement() => _repository.fetchRecordingAgreement();

  /// Accepts [version] of the recording agreement, the one the reader was shown.
  Future<RecordingAgreement> acceptRecordingAgreement(String version) => _repository.acceptRecordingAgreement(version);

  /// One verse per book: you can voice a verse here until you have voiced one in this book.
  bool get canRead => _bible.canRead(bookId);

  /// Uploads your reading of [verse]. First come, first served: when the server refuses, the
  /// chapter (or your voice-overs) are reloaded so the screen shows why.
  Future<Reading> upload(int verse, RecordedClip clip) async {
    final target = chapter.verse(verse)!;
    try {
      final reading = await _repository.uploadReading(
        version: version,
        verse: target,
        clip: clip,
      );
      _readings = {..._readings, verse: reading};
      _bible.recordMine(
        MyVoiceOver(
          bookId: bookId,
          version: version,
          chapter: number,
          verse: verse,
          status: reading.status,
        ),
      );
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
  Future<ReportOutcome> report(
    int verse,
    ReportReason reason, {
    String? description,
  }) async {
    final reading = _readings[verse]!;
    try {
      final outcome = await _repository.reportRecording(
        reading,
        reason,
        description: description,
      );
      _readings = {
        ..._readings,
        verse: reading.copyWith(reportedByMe: true, status: outcome.status),
      };
      notifyListeners();
      return outcome;
    } on Conflict {
      _readings = {..._readings, verse: reading.copyWith(reportedByMe: true)};
      notifyListeners();
      rethrow;
    }
  }
}
