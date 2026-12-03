import '../../../app/api/api_client.dart';
import '../models/offline_book.dart';
import '../models/purchase.dart';
import 'library_repository.dart';

export 'library_repository.dart';

/// `/v1/store/*` and `/v1/payments/*` on bible-and-pray-api.
class ApiLibraryRepository implements LibraryRepository {
  ApiLibraryRepository(this._client);

  final ApiClient _client;

  static Map<String, dynamic> _map(Object? value) => value as Map<String, dynamic>;

  @override
  Future<List<StoreBook>> fetchCatalog() async => [
    for (final row in await _client.get('/v1/store/books', auth: true) as List<dynamic>) StoreBook.fromJson(row as Map<String, dynamic>),
  ];

  @override
  Future<PurchaseStart> startPurchase(String bookId) async {
    final body = _map(await _client.post('/v1/store/books/${Uri.encodeComponent(bookId)}/purchases', auth: true));
    return PurchaseStart(purchase: Purchase.fromJson(_map(body['purchase'])), checkout: Checkout.fromJson(_map(body['checkout'])));
  }

  @override
  Future<Purchase> confirmPurchase(String purchaseId, {String? proof}) async => Purchase.fromJson(
    _map(await _client.post('/v1/store/purchases/${Uri.encodeComponent(purchaseId)}/confirm', body: {'proof': ?proof}, auth: true)),
  );

  @override
  Future<void> sandboxPay(String paymentId, PaymentOutcome outcome) async {
    await _client.post('/v1/payments/sandbox/payments/${Uri.encodeComponent(paymentId)}/${outcome.apiValue}', auth: true);
  }

  @override
  Future<OfflineBook> download(String bookId, String version, {void Function(double progress)? onProgress}) async {
    final body = await _client.download(
      '/v1/store/books/${Uri.encodeComponent(bookId)}/download?version=${Uri.encodeQueryComponent(version)}',
      auth: true,
      onProgress: onProgress,
    );
    return OfflineBook.fromBundle(_map(body));
  }
}
