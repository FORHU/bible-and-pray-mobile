import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_config.dart';
import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../models/purchase.dart';

Future<void> showPurchaseSheet(BuildContext context, {required String bookId, required String bookName}) =>
    showAppSheet<void>(context, (_) => PurchaseSheet(bookId: bookId, bookName: bookName));

enum _Step { intro, starting, payment, confirming, done }

/// Buying a book: the price (from the server), the payment, then the server's confirmation.
/// You own the book only when the server has verified the payment with the provider.
class PurchaseSheet extends StatefulWidget {
  const PurchaseSheet({super.key, required this.bookId, required this.bookName});

  final String bookId;
  final String bookName;

  @override
  State<PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends State<PurchaseSheet> {
  bool get _localTest => kDebugMode && const bool.fromEnvironment('OFFLINE_SANDBOX') && Uri.parse(ApiConfig.baseUrl).host == '127.0.0.1';

  _Step _step = _Step.intro;
  PurchaseStart? _start;
  Purchase? _result;
  String? _problem;

  Future<void> _testDownload() async {
    final version = services.bible.version;
    final library = services.library;
    setState(() {
      _step = _Step.starting;
      _problem = null;
    });
    try {
      if (!library.owns(widget.bookId)) {
        try {
          final start = await library.buy(widget.bookId);
          if (!start.checkout.isSandbox) {
            throw StateError('The local API must use the sandbox provider.');
          }
          final purchase = await library.pay(start, PaymentOutcome.succeeded);
          if (purchase.status != PurchaseStatus.completed) {
            throw StateError('The sandbox has not confirmed this book. Try again.');
          }
        } on Conflict catch (e) {
          if (e.code != 'already_owned') rethrow;
        }
      }
      await library.download(widget.bookId, version);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _Step.intro;
        _problem = e is ApiException
            ? _explain(e)
            : e is StateError
            ? e.message
            : 'Could not save this book. Try again.';
      });
    }
  }

  Future<void> _begin() async {
    setState(() {
      _step = _Step.starting;
      _problem = null;
    });
    try {
      final start = await services.library.buy(widget.bookId);
      if (!mounted) return;
      setState(() {
        _start = start;
        _step = start.checkout.isSandbox ? _Step.payment : _Step.intro;
        if (!start.checkout.isSandbox) _problem = 'Payments are not available on this device yet.';
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e is Conflict && e.code == 'already_owned') {
        setState(() {
          _step = _Step.done;
          _problem = e.message;
        });
        return;
      }
      setState(() {
        _step = _Step.intro;
        _problem = _explain(e);
      });
    }
  }

  Future<void> _pay(PaymentOutcome outcome) async {
    setState(() => _step = _Step.confirming);
    try {
      final purchase = await services.library.pay(_start!, outcome);
      if (!mounted) return;
      setState(() {
        _result = purchase;
        _step = _Step.done;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _step = _Step.payment;
        _problem = _explain(e);
      });
    }
  }

  static String _explain(ApiException e) => switch (e) {
    NetworkError() => 'You are offline. Connect and try again.',
    Unauthorized() => 'Sign in with your email account to buy books.',
    _ => e.message,
  };

  @override
  Widget build(BuildContext context) {
    final book = services.library.book(widget.bookId);
    final price = book?.priceLabel ?? '';
    return SheetBody(
      children: [
        SheetHeader(kicker: 'Read offline', title: widget.bookName),
        ...switch (_step) {
          _Step.intro || _Step.starting when _localTest => [
            Text(
              'Save ${widget.bookName} (${services.bible.edition.translation}) on this device using the local sandbox.',
              style: AppText.small,
            ),
            if (_problem != null) _Problem(_problem!),
            AppButton(
              key: const Key('test-download'),
              label: _step == _Step.starting
                  ? 'Saving book…'
                  : 'Test download (no charge)',
              expand: true,
              onPressed: _step == _Step.starting ? null : _testDownload,
            ),
          ],
          _Step.intro || _Step.starting => [
            Panel(
              gap: 4,
              children: [
                SummaryRow(label: 'Price', value: price),
                const SummaryRow(label: 'Translations', value: 'All, now and later'),
                const SummaryRow(label: 'Downloads', value: 'Free, any time', last: true),
              ],
            ),
            const Text('You pay once. Reinstalling the app or signing in on another phone keeps the book yours.', style: AppText.small),
            if (_problem != null) _Problem(_problem!),
            AppButton(
              key: const Key('purchase-continue'),
              label: _step == _Step.starting ? 'Starting…' : 'Continue to payment',
              expand: true,
              onPressed: _step == _Step.starting ? null : _begin,
            ),
          ],
          _Step.payment => [
            const KeepNote('Test payment (sandbox): no money moves. Real payments will use the App Store or Google Play.'),
            Text('Pay $price for ${widget.bookName}?', style: AppText.h3),
            if (_problem != null) _Problem(_problem!),
            AppButton(key: const Key('sandbox-pay'), label: 'Pay $price', expand: true, onPressed: () => _pay(PaymentOutcome.succeeded)),
            Row(
              children: gapped([
                Expanded(
                  child: AppButton(
                    key: const Key('sandbox-decline'),
                    label: 'Card declined',
                    small: true,
                    expand: true,
                    variant: AppButtonVariant.white,
                    onPressed: () => _pay(PaymentOutcome.failed),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    key: const Key('sandbox-cancel'),
                    label: 'Cancel',
                    small: true,
                    expand: true,
                    variant: AppButtonVariant.white,
                    onPressed: () => _pay(PaymentOutcome.cancelled),
                  ),
                ),
              ], 10, axis: Axis.horizontal),
            ),
          ],
          _Step.confirming => [
            const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
            const Text('Confirming the payment with the provider…', textAlign: TextAlign.center, style: AppText.muted),
          ],
          _Step.done => _outcome(),
        },
      ],
    );
  }

  List<Widget> _outcome() {
    final purchase = _result;
    if (purchase == null) {
      // Already owned: nothing was charged.
      return [
        SuccessView(title: 'You already own it', body: _problem ?? 'Download it from the book page.'),
      ];
    }
    return switch (purchase.status) {
      PurchaseStatus.completed => [
        SuccessView(title: '${widget.bookName} is yours', body: 'Paid ${purchase.priceLabel}. Download it now to read without internet; downloading again is always free.'),
      ],
      PurchaseStatus.pending => [
        const _Problem('The payment is still being processed. Your book appears here as soon as the provider confirms it.'),
        AppButton(label: 'Check again', expand: true, onPressed: () => _confirmAgain(purchase.id)),
      ],
      PurchaseStatus.failed => [
        const _Problem('The payment was declined, so nothing was charged and the book is not yours yet.'),
        AppButton(label: 'Try again', expand: true, onPressed: _begin),
      ],
      PurchaseStatus.cancelled => [
        const _Problem('You cancelled the payment. Nothing was charged.'),
        AppButton(label: 'Try again', expand: true, onPressed: _begin),
      ],
      PurchaseStatus.refunded || PurchaseStatus.refundRequired => [
        const _Problem('This payment will be refunded: you already own this book.'),
      ],
    };
  }

  Future<void> _confirmAgain(String purchaseId) async {
    setState(() => _step = _Step.confirming);
    try {
      final purchase = await services.library.confirm(purchaseId);
      if (!mounted) return;
      setState(() {
        _result = purchase;
        _step = _Step.done;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _problem = _explain(e);
        _step = _Step.done;
      });
    }
  }
}

class _Problem extends StatelessWidget {
  const _Problem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(14)),
      child: Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.warmText)),
    );
  }
}
