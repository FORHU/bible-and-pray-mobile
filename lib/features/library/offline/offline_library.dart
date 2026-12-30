import 'dart:convert';

import '../models/offline_book.dart';

/// The device ran out of space while saving a book or its voices. Whatever was saved before stays.
class OfflineStorageFull implements Exception {
  const OfflineStorageFull();

  @override
  String toString() => 'OfflineStorageFull: not enough space on this device';
}

/// Downloaded books on this device. Removing one keeps ownership: it can be downloaded again.
abstract interface class OfflineLibrary {
  Future<List<OfflineBookInfo>> list();

  Future<OfflineBook?> read(String version, String bookId);

  Future<void> save(OfflineBook book);

  Future<void> remove(String version, String bookId);
}

/// The saved list of downloaded books. A list from before the app kept whether a translation is a
/// draft is completed from the books themselves, through [read]; [completed] then says to save it.
Future<({List<OfflineBookInfo> infos, bool completed})> readOfflineIndex(
  String raw,
  Future<OfflineBook?> Function(String version, String bookId) read,
) async {
  final infos = <OfflineBookInfo>[];
  var completed = false;
  for (final entry in (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>()) {
    var info = OfflineBookInfo.fromJson(entry);
    if (!entry.containsKey(OfflineBookInfo.draftKey)) {
      try {
        info = (await read(info.version, info.bookId))?.info ?? info;
        completed = true;
      } on Object {
        // The book does not read: it stays listed as it was.
      }
    }
    infos.add(info);
  }
  return (infos: infos, completed: completed);
}

/// Keeps books in memory: tests, and platforms without storage.
class MemoryOfflineLibrary implements OfflineLibrary {
  final _books = <String, OfflineBook>{};

  static String _key(String version, String bookId) => '$version/$bookId';

  @override
  Future<List<OfflineBookInfo>> list() async => [for (final b in _books.values) b.info];

  @override
  Future<OfflineBook?> read(String version, String bookId) async => _books[_key(version, bookId)];

  @override
  Future<void> save(OfflineBook book) async => _books[_key(book.version, book.bookId)] = book;

  @override
  Future<void> remove(String version, String bookId) async => _books.remove(_key(version, bookId));
}
