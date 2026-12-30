import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/offline_book.dart';
import 'offline_library.dart';

/// Whether [error] means the disk is full (ENOSPC, the same number on Android and iOS).
bool isOutOfSpace(FileSystemException error) => error.osError?.errorCode == 28;

/// A folder name from an account id: the API's ids are UUIDs, but nothing else gets through.
String safeFolderName(String value) => value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

/// Downloaded books as JSON files in the app's support folder, with a small index so the list
/// does not read every verse.
///
/// With [account], each account keeps its own folder (`offline_books/<account id>`), so another
/// account on the same phone does not see your books, and nothing lists while no one is signed
/// in. Books saved before accounts had folders move into the first account that opens them.
///
/// Saves and removals run one at a time, so two downloads finishing together cannot drop each
/// other from the index. A missing or damaged index is rebuilt from the book files.
class FileOfflineLibrary implements OfflineLibrary {
  FileOfflineLibrary({Future<Directory> Function()? root, this._account})
    : _root = root ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _root;
  final String? Function()? _account;
  Future<void> _queue = Future.value();

  /// Runs [action] after every earlier save or removal has finished.
  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  static String get _sep => Platform.pathSeparator;

  /// The folder of the signed-in account, or null when no one is signed in.
  Future<Directory?> _folder() async {
    final base = Directory('${(await _root()).path}${_sep}offline_books');
    final account = _account;
    if (account == null) {
      if (!await base.exists()) await base.create(recursive: true);
      return base;
    }
    final who = account();
    if (who == null || who.isEmpty) return null;
    final dir = Directory('${base.path}$_sep${safeFolderName(who)}');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
      await _adoptLegacy(base, dir);
    }
    return dir;
  }

  /// Moves books saved before accounts had folders into [dir].
  Future<void> _adoptLegacy(Directory base, Directory dir) async {
    await for (final entity in base.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (name == 'index.json') {
        await entity.delete();
      } else if (name.endsWith('.json')) {
        await entity.rename('${dir.path}$_sep$name');
      }
    }
  }

  /// Version and book ids are API ids (letters, digits, dashes), safe as file names.
  File _file(Directory dir, String version, String bookId) => File('${dir.path}$_sep${version}__$bookId.json');

  File _index(Directory dir) => File('${dir.path}${_sep}index.json');

  Future<List<OfflineBookInfo>> _readIndex(Directory dir) async {
    final file = _index(dir);
    if (await file.exists()) {
      try {
        final index = await readOfflineIndex(await file.readAsString(), read);
        if (index.completed) await _tryWriteIndex(dir, index.infos);
        return index.infos;
      } on Object {
        // Damaged: rebuilt below from the book files.
      }
    }
    return _rebuildIndex(dir);
  }

  /// The index from the book files themselves, for a missing or damaged index.
  Future<List<OfflineBookInfo>> _rebuildIndex(Directory dir) async {
    final infos = <OfflineBookInfo>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!name.contains('__') || !name.endsWith('.json')) continue;
      try {
        infos.add(OfflineBook.fromJson(jsonDecode(await entity.readAsString()) as Map<String, dynamic>).info);
      } on Object {
        // A file that does not read is not listed.
      }
    }
    if (infos.isNotEmpty) await _writeIndex(dir, infos);
    return infos;
  }

  Future<void> _writeIndex(Directory dir, List<OfflineBookInfo> infos) async {
    await _write(_index(dir), jsonEncode([for (final i in infos) i.toJson()]));
  }

  /// Saves a completed list, so the books are not read again. A full disk only means next time.
  Future<void> _tryWriteIndex(Directory dir, List<OfflineBookInfo> infos) async {
    try {
      await _writeIndex(dir, infos);
    } on Object {
      // The list itself is right; only saving it failed.
    }
  }

  /// Writes a temporary file and then renames it, so a crash never leaves half a file.
  static Future<void> _write(File file, String contents) async {
    final temp = File('${file.path}.part');
    try {
      await temp.writeAsString(contents, flush: true);
      await temp.rename(file.path);
    } on FileSystemException catch (e) {
      if (await temp.exists()) await temp.delete();
      if (isOutOfSpace(e)) throw const OfflineStorageFull();
      rethrow;
    }
  }

  @override
  Future<List<OfflineBookInfo>> list() => _serial(() async {
    final dir = await _folder();
    return dir == null ? const <OfflineBookInfo>[] : _readIndex(dir);
  });

  @override
  Future<OfflineBook?> read(String version, String bookId) async {
    final dir = await _folder();
    if (dir == null) return null;
    final file = _file(dir, version, bookId);
    if (!await file.exists()) return null;
    try {
      return OfflineBook.fromJson(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(OfflineBook book) => _serial(() async {
    final dir = await _folder();
    if (dir == null) throw StateError('Sign in to keep books on this device.');
    // The book first, then the index: a crash in between leaves an unlisted file (listed again
    // when the index is rebuilt), never a listed book without its text.
    await _write(_file(dir, book.version, book.bookId), jsonEncode(book.toJson()));
    final infos = (await _readIndex(dir))..removeWhere((i) => i.version == book.version && i.bookId == book.bookId);
    await _writeIndex(dir, [...infos, book.info]);
  });

  @override
  Future<void> remove(String version, String bookId) => _serial(() async {
    final dir = await _folder();
    if (dir == null) return;
    await _writeIndex(dir, (await _readIndex(dir))..removeWhere((i) => i.version == version && i.bookId == bookId));
    final file = _file(dir, version, bookId);
    if (await file.exists()) await file.delete();
  });
}

OfflineLibrary createDeviceOfflineLibrary({String? Function()? account}) => FileOfflineLibrary(account: account);
