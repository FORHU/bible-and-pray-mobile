import '../../../app/api/api_exception.dart';
import '../../../shared/loadable_store.dart';
import '../api/library_repository.dart';
import '../models/offline_book.dart';
import '../offline/offline_library.dart';

/// Your offline books: the copies on this device and downloads in progress. Downloads are free
/// for every signed-in reader.
class LibraryStore extends LoadableStore {
  LibraryStore(this._repository, this._offline);

  final LibraryRepository _repository;
  final OfflineLibrary _offline;

  OfflineLibrary get offline => _offline;

  List<OfflineBookInfo> _downloads = const [];
  bool _needsAccount = false;
  final _progress = <String, double>{};

  static String _key(String bookId, String version) => '$version/$bookId';

  @override
  Future<void> fetch() async {
    _downloads = await _offline.list();
  }

  /// The server said no one is signed in, so nothing can be downloaded. Books already on the
  /// device still read.
  bool get needsAccount => _needsAccount;

  List<OfflineBookInfo> get downloads => _downloads;

  bool isDownloaded(String bookId, String version) => _downloads.any((d) => d.bookId == bookId && d.version == version);

  /// How far a download has come (0 to 1), or null when none is running.
  double? progressOf(String bookId, String version) => _progress[_key(bookId, version)];

  /// Downloads [bookId] in [version] and keeps it on this device. Free, as often as needed.
  Future<void> download(String bookId, String version) async {
    final key = _key(bookId, version);
    if (_progress.containsKey(key)) return;
    _progress[key] = 0;
    notifyListeners();
    try {
      final book = await _repository.download(bookId, version, onProgress: (p) {
        _progress[key] = p;
        notifyListeners();
      });
      await _offline.save(book);
      _downloads = await _offline.list();
      _needsAccount = false;
    } on Unauthorized {
      _needsAccount = true;
      rethrow;
    } finally {
      _progress.remove(key);
      notifyListeners();
    }
  }

  /// Lists the books on this device again, without asking the server: after another account
  /// signs in, since each account keeps its own downloads.
  Future<void> refreshDownloads() async {
    _downloads = await _offline.list();
    notifyListeners();
  }

  /// Deletes the copy on this device. It can be downloaded again any time, free.
  Future<void> removeDownload(String bookId, String version) async {
    await _offline.remove(version, bookId);
    _downloads = await _offline.list();
    notifyListeners();
  }
}
