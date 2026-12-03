import '../../../app/api/api_exception.dart';
import '../../bible/api/mock_bible_data.dart';
import '../../bible/api/mock_bible_repository.dart';
import '../models/offline_book.dart';
import '../models/purchase.dart';
import 'library_repository.dart';

export 'library_repository.dart';

/// A store in memory with a pretend payment provider (no money moves), keeping the server's
/// rules: prices come from here, you own a book only after a confirmed payment, and downloads
/// never charge. You start owning Matthew.
class MockLibraryRepository implements LibraryRepository {
  MockLibraryRepository({this.latency = const Duration(milliseconds: 250), MockBibleRepository? bible})
    : _bible = bible ?? MockBibleRepository(latency: Duration.zero);

  final Duration latency;
  final MockBibleRepository _bible;

  final _owned = <String>{'matthew'};
  final _pending = <String, Purchase>{};
  final _payments = <String, PaymentOutcome?>{};
  final _paymentOf = <String, String>{};
  var _next = 0;

  /// Purchases started, and downloads served (for tests).
  int purchases = 0;
  int downloads = 0;

  /// Behaves as if no one is signed in.
  bool signedOut = false;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (signedOut) throw const Unauthorized('Unauthorized');
    return value();
  }

  @override
  Future<List<StoreBook>> fetchCatalog() => _respond(() => [
    for (final b in MockBibleData.canon)
      () {
        final id = MockBibleData.idOf(b.$1);
        final pending = _pending.values.where((p) => p.bookId == id).firstOrNull;
        return StoreBook(bookId: id, name: b.$1, amountCents: 99, currency: 'USD', forSale: true, owned: _owned.contains(id), pendingPurchaseId: pending?.id);
      }(),
  ]);

  @override
  Future<PurchaseStart> startPurchase(String bookId) => _respond(() {
    if (_owned.contains(bookId)) {
      throw const Conflict('You already own this book. You can download it again without purchasing it.', 'already_owned');
    }
    final existing = _pending.values.where((p) => p.bookId == bookId).firstOrNull;
    if (existing != null) return PurchaseStart(purchase: existing, checkout: Checkout(provider: 'sandbox', paymentId: _paymentOf[existing.id]!));
    purchases++;
    final purchase = Purchase(id: 'purchase-${_next++}', bookId: bookId, amountCents: 99, currency: 'USD', status: PurchaseStatus.pending, provider: 'sandbox');
    final paymentId = 'sbx_${_next++}';
    _pending[purchase.id] = purchase;
    _payments[paymentId] = null;
    _paymentOf[purchase.id] = paymentId;
    return PurchaseStart(purchase: purchase, checkout: Checkout(provider: 'sandbox', paymentId: paymentId));
  });

  @override
  Future<void> sandboxPay(String paymentId, PaymentOutcome outcome) => _respond(() {
    if (!_payments.containsKey(paymentId)) throw const NotFound('Payment not found.');
    _payments[paymentId] = outcome;
  });

  @override
  Future<Purchase> confirmPurchase(String purchaseId, {String? proof}) => _respond(() {
    final pending = _pending[purchaseId] ?? (throw const NotFound('Purchase not found.'));
    final status = switch (_payments[_paymentOf[purchaseId]]) {
      null => PurchaseStatus.pending,
      PaymentOutcome.succeeded => PurchaseStatus.completed,
      PaymentOutcome.failed => PurchaseStatus.failed,
      PaymentOutcome.cancelled => PurchaseStatus.cancelled,
    };
    final settled = Purchase(id: pending.id, bookId: pending.bookId, amountCents: pending.amountCents, currency: pending.currency, status: status, provider: pending.provider);
    if (status != PurchaseStatus.pending) _pending.remove(purchaseId);
    if (status == PurchaseStatus.completed) _owned.add(pending.bookId);
    return settled;
  });

  @override
  Future<OfflineBook> download(String bookId, String version, {void Function(double progress)? onProgress}) async {
    await _respond(() {
      if (!_owned.contains(bookId)) throw const Forbidden('Purchase this book to download it.', 'not_owned');
    });
    downloads++;
    final books = await _bible.fetchBooks(version);
    final book = books.firstWhere((b) => b.id == bookId);
    final chapters = <int, List<(int, String)>>{};
    for (var c = 1; c <= book.chapters; c++) {
      final chapter = await _bible.fetchChapter(version, bookId, c);
      chapters[c] = [for (final v in chapter.verses) (v.number, v.text)];
      onProgress?.call(c / book.chapters);
    }
    final edition = MockBibleData.editions.firstWhere((e) => e.id == version);
    return OfflineBook(
      version: version,
      bookId: bookId,
      bookName: book.name,
      translation: edition.translation,
      textDirection: edition.textDirection,
      chapters: chapters,
      downloadedAt: DateTime.now(),
    );
  }
}
