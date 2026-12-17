import '../../../app/api/api_exception.dart';
import '../../../shared/loadable_store.dart';
import '../api/library_repository.dart';
import '../models/offline_book.dart';
import '../models/purchase.dart';
import '../offline/offline_library.dart';

/// Your offline books: prices and ownership (from the server, so they come back after a
/// reinstall or on another device), the copies on this device, and downloads in progress.
class LibraryStore extends LoadableStore {
  LibraryStore(this._repository, this._offline);

  final LibraryRepository _repository;
  final OfflineLibrary _offline;

  OfflineLibrary get offline => _offline;

  List<StoreBook> _books = const [];
  List<OfflineBookInfo> _downloads = const [];
  bool _needsAccount = false;
  final _progress = <String, double>{};

  static String _key(String bookId, String version) => '$version/$bookId';

  @override
  Future<void> fetch() async {
    _downloads = await _offline.list();
    try {
      _books = await _repository.fetchCatalog();
      _needsAccount = false;
    } on Unauthorized {
      // Buying needs an account; books already on the device still read.
      _books = const [];
      _needsAccount = true;
    }
  }

  List<StoreBook> get books => _books;

  /// Not signed in with an account, so nothing can be bought or downloaded.
  bool get needsAccount => _needsAccount;

  StoreBook? book(String bookId) {
    for (final b in _books) {
      if (b.bookId == bookId) return b;
    }
    return null;
  }

  bool owns(String bookId) => book(bookId)?.owned ?? false;

  List<OfflineBookInfo> get downloads => _downloads;

  bool isDownloaded(String bookId, String version) => _downloads.any((d) => d.bookId == bookId && d.version == version);

  /// How far a download has come (0 to 1), or null when none is running.
  double? progressOf(String bookId, String version) => _progress[_key(bookId, version)];

  void _setOwned(String bookId, {required bool owned, bool clearPending = true}) {
    _books = [for (final b in _books) b.bookId == bookId ? b.copyWith(owned: owned, clearPending: clearPending) : b];
  }

  /// Starts (or resumes) buying [bookId]. A book you own is refused by the server
  /// (`already_owned`); the store then shows it as owned.
  Future<PurchaseStart> buy(String bookId) async {
    try {
      final start = await _repository.startPurchase(bookId);
      _books = [for (final b in _books) b.bookId == bookId ? b.copyWith(pendingPurchaseId: start.purchase.id) : b];
      notifyListeners();
      return start;
    } on Conflict catch (e) {
      if (e.code == 'already_owned') {
        _setOwned(bookId, owned: true);
        notifyListeners();
      }
      rethrow;
    }
  }

  /// The sandbox payment step, then the server's confirmation. You own the book only when the
  /// server says the purchase completed.
  Future<Purchase> pay(PurchaseStart start, PaymentOutcome outcome) async {
    await _repository.sandboxPay(start.checkout.paymentId, outcome);
    return confirm(start.purchase.id);
  }

  Future<Purchase> confirm(String purchaseId) async {
    final purchase = await _repository.confirmPurchase(purchaseId);
    switch (purchase.status) {
      case PurchaseStatus.completed:
        _setOwned(purchase.bookId, owned: true);
      case PurchaseStatus.pending:
        break;
      case PurchaseStatus.failed || PurchaseStatus.cancelled || PurchaseStatus.refunded || PurchaseStatus.refundRequired:
        _setOwned(purchase.bookId, owned: owns(purchase.bookId));
    }
    notifyListeners();
    return purchase;
  }

  /// Downloads an owned book in [version] and keeps it on this device. Free, as often as needed.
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
    } on Forbidden {
      // The server says you do not own it (for example a refund): show it as not owned.
      _setOwned(bookId, owned: false, clearPending: false);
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

  /// The server says you no longer own [bookId] (for example after a refund): it shows as not
  /// owned, and its copies leave this device.
  Future<void> forgetBook(String bookId) async {
    _setOwned(bookId, owned: false, clearPending: false);
    for (final d in _downloads.where((d) => d.bookId == bookId).toList()) {
      await _offline.remove(d.version, d.bookId);
    }
    _downloads = await _offline.list();
    notifyListeners();
  }

  /// Deletes the copy on this device. You still own the book and can download it again.
  Future<void> removeDownload(String bookId, String version) async {
    await _offline.remove(version, bookId);
    _downloads = await _offline.list();
    notifyListeners();
  }
}
