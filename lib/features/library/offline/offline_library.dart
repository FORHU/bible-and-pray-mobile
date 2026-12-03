import '../models/offline_book.dart';

/// Downloaded books on this device. Removing one keeps ownership: it can be downloaded again.
abstract interface class OfflineLibrary {
  Future<List<OfflineBookInfo>> list();

  Future<OfflineBook?> read(String version, String bookId);

  Future<void> save(OfflineBook book);

  Future<void> remove(String version, String bookId);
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
