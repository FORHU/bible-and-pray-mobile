import '../models/offline_book.dart';
import '../models/purchase.dart';
import '../models/voice_pack.dart';

/// Paid offline books. Buying (a purchase the server verifies with the payment provider) and
/// downloading (free once you own the book) are separate; a download never creates a purchase.
abstract interface class LibraryRepository {
  /// Every book with its price and whether you own it. Needs an account.
  Future<List<StoreBook>> fetchCatalog();

  /// Starts (or resumes) buying [bookId]. Throws `Conflict` (`already_owned`) for a book you own.
  Future<PurchaseStart> startPurchase(String bookId);

  /// Asks the server to check the payment with the provider and settle the purchase.
  Future<Purchase> confirmPurchase(String purchaseId, {String? proof});

  /// Development sandbox only: what the payer does on the provider's payment screen.
  Future<void> sandboxPay(String paymentId, PaymentOutcome outcome);

  /// The whole book in [version]. Throws `Forbidden` when you do not own it.
  Future<OfflineBook> download(String bookId, String version, {void Function(double progress)? onProgress});

  /// The voices of [bookId] in [version] that can be kept for offline listening. Null when [etag]
  /// (from an earlier answer) still matches: nothing changed. Throws `Forbidden` (`not_owned`)
  /// when you do not own the book, and `Conflict` (`offline_voices_unavailable`) when the
  /// translation's voices cannot be downloaded yet.
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag});

  /// The bytes of one voice file from a manifest.
  Future<List<int>> downloadVoice(VoiceFile file);
}
