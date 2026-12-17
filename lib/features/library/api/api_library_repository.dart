import '../../../app/api/api_client.dart';
import '../models/offline_book.dart';
import '../models/purchase.dart';
import '../models/voice_pack.dart';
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

  @override
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag}) async {
    final answer = await _client.getIfChanged(
      '/v1/store/books/${Uri.encodeComponent(bookId)}/voices?version=${Uri.encodeQueryComponent(version)}',
      etag: etag,
      auth: true,
    );
    if (answer == null) return null;
    return VoiceManifest.fromJson(_map(answer.body), etag: answer.etag);
  }

  /// A public route: it sends the file or redirects to storage, which the HTTP client follows.
  @override
  Future<List<int>> downloadVoice(VoiceFile file) async =>
      (await _client.getBytesFromUrl(_client.resolve(file.audioUrl), limit: const Duration(minutes: 2))).bytes;
}
