import 'package:flutter/foundation.dart';

import '../../../app/api/api_exception.dart';
import '../api/bible_repository.dart';
import '../api/read_chapters_journal.dart';
import '../models/read_chapters.dart';

/// The chapters you marked as read: your own reading progress, separate from voice-overs.
///
/// What you see is the server's answer with your unsent marks applied on top, so a mark shows at
/// once. Offline, marks wait on this device (per account) and go out on the next [sync] or mark.
/// A mark the server refuses is dropped, which undoes it.
class ReadChaptersStore extends ChangeNotifier {
  ReadChaptersStore(this._repository, {ReadChaptersJournal? journal, String? Function()? account})
    : _journal = journal ?? MemoryReadChaptersJournal(),
      _account = account ?? (() => null);

  final BibleRepository _repository;
  final ReadChaptersJournal _journal;

  /// The signed-in account, or null for the example reader (then nothing is kept on the device).
  final String? Function() _account;

  static const _nobody = Object();

  /// Whose reading this is; [_nobody] until the first [restore].
  Object? _owner = _nobody;
  ReadChapters _server = {};
  List<PendingMark> _pending = [];

  /// Marks the server refused while sending, by identity, for the [setRead] that is waiting.
  final _refused = Map<PendingMark, ApiException>.identity();
  Future<void>? _sending;

  /// Chapters of [bookId] you have read in [version].
  Set<int> chaptersIn(String version, String bookId) {
    final chapters = {...?_server[version]?[bookId]};
    for (final p in _pending) {
      if (p.version != version || p.bookId != bookId) continue;
      p.read ? chapters.add(p.chapter) : chapters.remove(p.chapter);
    }
    return chapters;
  }

  bool isRead(String version, String bookId, int chapter) => chaptersIn(version, bookId).contains(chapter);

  /// Marks waiting for a connection.
  bool get hasPending => _pending.isNotEmpty;

  /// Brings back what this device remembers for the signed-in account. Instant, works offline.
  Future<void> restore() async {
    final who = _account();
    if (who == _owner) return;
    _owner = who;
    _server = {};
    _pending = [];
    final saved = who == null ? null : await _journal.read(who);
    if (saved != null && _owner == who) {
      _server = {
        for (final MapEntry(key: version, value: books) in saved.server.entries)
          version: {for (final MapEntry(key: book, value: chapters) in books.entries) book: {...chapters}},
      };
      _pending = [...saved.pending];
    }
    notifyListeners();
  }

  /// Sends the marks made offline, then asks the server for [version]. Never throws: offline it
  /// keeps what the device remembers; signed out there is nothing to show.
  Future<void> sync(String version) async {
    await restore();
    await _send();
    try {
      _server[version] = await _repository.fetchReadChapters(version);
    } on NetworkError {
      return;
    } on Unauthorized {
      _server.remove(version);
    } on ApiException {
      return;
    } finally {
      notifyListeners();
    }
    await _save();
  }

  /// Marks [chapter] read (or not). It shows at once. Returns true when the server has it, false
  /// when it waits on this device for a connection. Throws the server's refusal (`Unauthorized`,
  /// `NotFound`) after undoing the mark.
  Future<bool> setRead(String version, String bookId, int chapter, {required bool read}) async {
    // Same account (the usual case): no await before the mark shows.
    if (_account() != _owner) await restore();
    final mark = PendingMark(version: version, bookId: bookId, chapter: chapter, read: read);
    _pending = [..._pending.where((p) => p.key != mark.key), mark];
    notifyListeners();
    await _save();
    await _send();
    final refusal = _refused.remove(mark);
    if (refusal != null) throw refusal;
    return !_pending.contains(mark);
  }

  /// Sends waiting marks in order until one cannot go out. One send at a time.
  Future<void> _send() => _sending ??= _drain().whenComplete(() => _sending = null);

  Future<void> _drain() async {
    while (_pending.isNotEmpty) {
      final mark = _pending.first;
      try {
        final chapters = await _repository.setChapterRead(mark.version, mark.bookId, mark.chapter, read: mark.read);
        (_server[mark.version] ??= {})[mark.bookId] = chapters;
      } on NetworkError {
        return;
      } on ApiException catch (e) {
        _refused[mark] = e;
      }
      _pending = [..._pending.where((p) => !identical(p, mark))];
      notifyListeners();
      await _save();
    }
  }

  Future<void> _save() async {
    final who = _owner;
    if (who is! String) return;
    await _journal.write(who, ReadChaptersSnapshot(server: _server, pending: _pending));
  }
}
