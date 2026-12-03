import 'package:intl/intl.dart';

/// A book in the store: its price (set on the server) and whether you own it.
class StoreBook {
  const StoreBook({
    required this.bookId,
    required this.name,
    required this.forSale,
    required this.owned,
    this.amountCents,
    this.currency,
    this.pendingPurchaseId,
  });

  factory StoreBook.fromJson(Map<String, dynamic> json) => StoreBook(
    bookId: json['bookId'] as String,
    name: json['name'] as String,
    amountCents: json['amountCents'] as int?,
    currency: json['currency'] as String?,
    forSale: json['forSale'] as bool? ?? false,
    owned: json['owned'] as bool? ?? false,
    pendingPurchaseId: json['pendingPurchaseId'] as String?,
  );

  final String bookId;

  /// The English name (the store's catalog is not per translation).
  final String name;
  final int? amountCents;
  final String? currency;
  final bool forSale;
  final bool owned;

  /// A purchase you started and did not finish.
  final String? pendingPurchaseId;

  /// "$0.99", "€1.99".
  String get priceLabel => formatPrice(amountCents ?? 0, currency ?? 'USD');

  StoreBook copyWith({bool? owned, String? pendingPurchaseId, bool clearPending = false}) => StoreBook(
    bookId: bookId,
    name: name,
    amountCents: amountCents,
    currency: currency,
    forSale: forSale,
    owned: owned ?? this.owned,
    pendingPurchaseId: clearPending ? null : pendingPurchaseId ?? this.pendingPurchaseId,
  );
}

String formatPrice(int cents, String currency) => NumberFormat.simpleCurrency(name: currency, locale: 'en_US').format(cents / 100);

enum PurchaseStatus {
  pending,
  completed,
  failed,
  cancelled,
  refunded,
  refundRequired;

  static PurchaseStatus parse(String? value) => switch (value) {
    'completed' => completed,
    'failed' => failed,
    'cancelled' => cancelled,
    'refunded' => refunded,
    'refund_required' => refundRequired,
    _ => pending,
  };
}

class Purchase {
  const Purchase({required this.id, required this.bookId, required this.amountCents, required this.currency, required this.status, required this.provider});

  factory Purchase.fromJson(Map<String, dynamic> json) => Purchase(
    id: json['id'] as String,
    bookId: json['bookId'] as String,
    amountCents: json['amountCents'] as int,
    currency: json['currency'] as String,
    status: PurchaseStatus.parse(json['status'] as String?),
    provider: json['provider'] as String,
  );

  final String id;
  final String bookId;
  final int amountCents;
  final String currency;
  final PurchaseStatus status;
  final String provider;

  String get priceLabel => formatPrice(amountCents, currency);
}

/// What the app needs to take the payment: which provider, and its payment id.
class Checkout {
  const Checkout({required this.provider, required this.paymentId});

  factory Checkout.fromJson(Map<String, dynamic> json) => Checkout(provider: json['provider'] as String, paymentId: json['paymentId'] as String);

  final String provider;
  final String paymentId;

  /// The development sandbox: no money moves.
  bool get isSandbox => provider == 'sandbox';
}

class PurchaseStart {
  const PurchaseStart({required this.purchase, required this.checkout});

  final Purchase purchase;
  final Checkout checkout;
}

/// The payer's decision at the payment provider.
enum PaymentOutcome {
  succeeded('succeeded'),
  failed('failed'),
  cancelled('cancelled');

  const PaymentOutcome(this.apiValue);

  final String apiValue;
}
