import 'package:flutter/foundation.dart';

import '../../../app/api/api_exception.dart';
import '../../bible/models/reading.dart';
import '../api/library_repository.dart';
import '../models/voice_pack.dart';
import '../offline/voice_pack_storage.dart';

/// The voices of a downloaded chapter, for the chapter screen when it reads offline.
abstract interface class OfflineVoiceSource {
  /// The saved voices of [chapter] as readings that play from this device, by verse. Empty when
  /// the book's voices are not downloaded (or no one is signed in).
  Future<Map<int, Reading>> offlineReadings(String version, String bookId, int chapter);
}

/// How far a voice download has come.
class VoiceDownloadProgress {
  const VoiceDownloadProgress({required this.done, required this.total, this.cancelling = false});

  /// Files saved, those from an earlier, stopped download included.
  final int done;
  final int total;

  /// Cancel was pressed; files already downloading finish first.
  final bool cancelling;

  double get fraction => total == 0 ? 0 : done / total;
}

class _Job {
  int done = 0;
  int total = 0;
  bool cancelled = false;

  VoiceDownloadProgress get progress => VoiceDownloadProgress(done: done, total: total, cancelling: cancelled);
}

/// Voice packs: the readers' voices of a book you own, kept on this device so they play offline.
///
/// A download fetches the book's manifest, then its files, [concurrency] at a time, checking each
/// against its checksum. Cancel stops it; the files already saved stay, so the next download
/// starts where it stopped. The pack is listed (and plays) only once every file is saved.
///
/// [syncAll] keeps packs current: the server answers "nothing changed" (an ETag match) in a few
/// bytes; otherwise new voices download and removed ones are deleted. When the server says you no
/// longer own the book (for example after a refund), its packs are deleted and [onNotOwned] runs,
/// so its text goes too. When a translation's voices can no longer be downloaded (its rights
/// switch was turned off), its packs are deleted.
class OfflineVoicesStore extends ChangeNotifier implements OfflineVoiceSource {
  OfflineVoicesStore(
    this._repository,
    this._storage, {
    required String? Function() account,
    this.concurrency = 4,
    this.onNotOwned,
  }) : _account = account;

  final LibraryRepository _repository;
  final VoicePackStorage _storage;
  final String? Function() _account;
  final int concurrency;

  /// Runs when the server says the signed-in account no longer owns a book.
  Future<void> Function(String bookId)? onNotOwned;

  final _jobs = <String, _Job>{};
  Map<String, VoicePack> _packs = const {};
  String? _loadedFor;

  static String _key(String bookId, String version) => '$version/$bookId';

  /// False on the web, where voices keep streaming.
  bool get supported => _storage.supported;

  /// Reads which packs the signed-in account has on this device. Call again after the account
  /// changes: another account's packs are never listed.
  Future<void> load() async {
    final who = _account();
    if (!supported || who == null) {
      if (_packs.isEmpty && _loadedFor == null) return;
      _packs = const {};
      _loadedFor = null;
    } else {
      final packs = await _storage.list(who);
      if (_account() != who) return;
      _packs = {for (final p in packs) _key(p.bookId, p.version): p};
      _loadedFor = who;
    }
    notifyListeners();
  }

  /// The pack of [bookId] in [version], when it is on this device.
  VoicePack? pack(String bookId, String version) => _loadedFor != null && _loadedFor == _account() ? _packs[_key(bookId, version)] : null;

  bool isDownloaded(String bookId, String version) => pack(bookId, version) != null;

  /// How far a download (or an update) of [bookId] in [version] has come, or null when none runs.
  VoiceDownloadProgress? progressOf(String bookId, String version) => _jobs[_key(bookId, version)]?.progress;

  /// Downloads the voices of a book you own. True when the pack is complete; false when it was
  /// cancelled, or when another download of it is already running.
  ///
  /// Throws `Forbidden` (`not_owned`), `Conflict` (`offline_voices_unavailable`), a network
  /// error, `VoiceFileMismatch` (a file arrived damaged twice) or `OfflineStorageFull`. Whatever
  /// was saved before a failure stays for the next try.
  Future<bool> download(String bookId, String version) async {
    final who = _account();
    if (who == null) throw const Unauthorized('Sign in to download voices.');
    final key = _key(bookId, version);
    if (_jobs.containsKey(key)) return false;
    final job = _jobs[key] = _Job();
    notifyListeners();
    try {
      final manifest = await _repository.fetchVoiceManifest(bookId, version);
      if (manifest == null) return false;
      return await _fill(who, manifest, job);
    } on Forbidden catch (e) {
      if (e.code == 'not_owned') await _notOwned(who, bookId);
      rethrow;
    } finally {
      _jobs.remove(key);
      notifyListeners();
    }
  }

  /// Stops a download. Files already saved stay on the device for the next download.
  void cancel(String bookId, String version) {
    final job = _jobs[_key(bookId, version)];
    if (job == null) return;
    job.cancelled = true;
    notifyListeners();
  }

  /// Deletes the voices of [bookId] in [version] from this device (the text stays).
  Future<void> remove(String bookId, String version) async {
    cancel(bookId, version);
    final who = _account();
    if (who == null) return;
    await _storage.remove(who, version, bookId);
    if (_account() == who) {
      _packs = Map.of(_packs)..remove(_key(bookId, version));
      notifyListeners();
    }
  }

  /// Deletes the voices of [bookId] in every translation (the book was removed from the device).
  Future<void> removeBook(String bookId) async {
    for (final p in _packs.values.where((p) => p.bookId == bookId).toList()) {
      await remove(p.bookId, p.version);
    }
  }

  Future<void>? _syncing;

  /// Brings every pack of the signed-in account up to date. Never throws: offline, or when the
  /// server has trouble, the packs simply stay as they are. A call while one runs joins it.
  Future<void> syncAll() => _syncing ??= _syncAll().whenComplete(() => _syncing = null);

  Future<void> _syncAll() async {
    final who = _account();
    if (!supported || who == null) return;
    try {
      await load();
    } on Object catch (e) {
      debugPrint('Offline voices could not be listed: $e');
      return;
    }
    for (final p in _packs.values.toList()) {
      if (_account() != who) return;
      try {
        await _sync(who, p);
      } on Object catch (e) {
        // A full disk or a damaged file: this pack stays as it was; the others still update.
        debugPrint('Offline voices of ${p.bookId} (${p.version}) did not update: $e');
      }
    }
  }

  Future<void> _sync(String who, VoicePack pack) async {
    final key = _key(pack.bookId, pack.version);
    if (_jobs.containsKey(key)) return;
    final job = _jobs[key] = _Job();
    try {
      final manifest = await _repository.fetchVoiceManifest(pack.bookId, pack.version, etag: pack.etag);
      if (manifest == null) return;
      notifyListeners();
      await _fill(who, manifest, job);
    } on Forbidden catch (e) {
      if (e.code == 'not_owned') await _notOwned(who, pack.bookId);
    } on Conflict catch (e) {
      if (e.code == 'offline_voices_unavailable') {
        await _storage.remove(who, pack.version, pack.bookId);
        _forget(who, key);
      }
    } on ApiException {
      // Offline or server trouble: keep what is saved and try at the next sync.
    } finally {
      _jobs.remove(key);
      notifyListeners();
    }
  }

  /// Saves every file of [manifest] not already saved, then lists the pack (deleting files it no
  /// longer has). False when the download was cancelled before it finished.
  Future<bool> _fill(String who, VoiceManifest manifest, _Job job) async {
    final missing = <VoiceFile>[];
    for (final file in manifest.files) {
      if (!await _storage.has(who, manifest.version, manifest.bookId, file)) missing.add(file);
    }
    job
      ..total = manifest.files.length
      ..done = manifest.files.length - missing.length;
    notifyListeners();

    var next = 0;
    (Object, StackTrace)? failure;
    Future<void> worker() async {
      while (!job.cancelled && failure == null && next < missing.length) {
        final file = missing[next++];
        try {
          await _saveOne(who, manifest, file);
          job.done++;
          notifyListeners();
        } catch (e, stack) {
          failure ??= (e, stack);
        }
      }
    }

    final workers = missing.length < concurrency ? missing.length : concurrency;
    await Future.wait([for (var i = 0; i < workers; i++) worker()]);
    final error = failure;
    if (error != null) Error.throwWithStackTrace(error.$1, error.$2);
    if (job.cancelled) return false;

    final pack = VoicePack.fromManifest(manifest);
    await _storage.commit(who, pack);
    if (_account() == who) {
      _packs = {..._packs, _key(pack.bookId, pack.version): pack};
      _loadedFor = who;
    }
    return true;
  }

  /// Downloads and saves one file, once more if it arrives damaged.
  Future<void> _saveOne(String who, VoiceManifest manifest, VoiceFile file) async {
    for (var attempt = 1; ; attempt++) {
      final bytes = await _repository.downloadVoice(file);
      try {
        await _storage.saveFile(who, manifest.version, manifest.bookId, file, bytes);
        return;
      } on VoiceFileMismatch {
        if (attempt >= 2) rethrow;
      }
    }
  }

  Future<void> _notOwned(String who, String bookId) async {
    for (final p in _packs.values.where((p) => p.bookId == bookId).toList()) {
      await _storage.remove(who, p.version, p.bookId);
      _forget(who, _key(p.bookId, p.version));
    }
    await onNotOwned?.call(bookId);
  }

  void _forget(String who, String key) {
    if (_account() != who) return;
    _packs = Map.of(_packs)..remove(key);
    notifyListeners();
  }

  @override
  Future<Map<int, Reading>> offlineReadings(String version, String bookId, int chapter) async {
    final who = _account();
    if (!supported || who == null) return const {};
    final saved = await _storage.read(who, version, bookId);
    if (saved == null) return const {};
    final readings = <int, Reading>{};
    for (final MapEntry(key: verse, value: file) in saved.chapter(chapter).entries) {
      readings[verse] = Reading(
        id: file.id,
        readerName: file.contributorName,
        seconds: (file.durationMs / 1000).round(),
        localPath: await _storage.pathOf(who, version, bookId, file),
      );
    }
    return readings;
  }
}
