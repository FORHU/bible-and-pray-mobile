import 'dart:convert';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/features/library/api/api_library_repository.dart';
import 'package:biblenprayer/features/library/models/purchase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class StaticTokens implements TokenAccess {
  @override
  String? get accessToken => 'access-1';

  @override
  Future<bool> refreshTokens() async => false;
}

const purchase = {'id': 'p1', 'bookId': 'ruth', 'amountCents': 99, 'currency': 'USD', 'status': 'pending', 'provider': 'sandbox'};

void main() {
  late List<http.Request> sent;
  late ApiLibraryRepository repo;

  void serve(Map<String, Object? Function(http.Request)> routes) {
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request);
        final route = routes['${request.method} ${request.url.path.replaceFirst('/api', '')}${request.url.hasQuery ? '?${request.url.query}' : ''}'];
        if (route == null) return http.Response(jsonEncode({'message': 'Not found.'}), 404);
        return http.Response.bytes(utf8.encode(jsonEncode({'message': route(request)})), 200);
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = StaticTokens();
    repo = ApiLibraryRepository(client);
  }

  setUp(() => sent = []);

  test('the catalog lists prices and what you own, for the signed-in user', () async {
    serve({
      'GET /v1/store/books': (_) => [
        {'bookId': 'ruth', 'name': 'Ruth', 'amountCents': 149, 'currency': 'USD', 'forSale': true, 'owned': false, 'pendingPurchaseId': null},
        {'bookId': 'john', 'name': 'John', 'amountCents': 99, 'currency': 'EUR', 'forSale': true, 'owned': true, 'pendingPurchaseId': null},
      ],
    });

    final books = await repo.fetchCatalog();

    expect(books.map((b) => [b.bookId, b.priceLabel, b.owned]), [
      ['ruth', r'$1.49', false],
      ['john', '€0.99', true],
    ]);
    expect(sent.single.headers['authorization'], 'Bearer access-1');
  });

  test('buying starts a purchase and returns the checkout; confirming asks the server', () async {
    serve({
      'POST /v1/store/books/ruth/purchases': (_) => {'purchase': purchase, 'checkout': {'provider': 'sandbox', 'paymentId': 'sbx_1'}},
      'POST /v1/store/purchases/p1/confirm': (_) => {...purchase, 'status': 'completed'},
      'POST /v1/payments/sandbox/payments/sbx_1/succeeded': (_) => {'status': 'succeeded'},
    });

    final start = await repo.startPurchase('ruth');
    await repo.sandboxPay(start.checkout.paymentId, PaymentOutcome.succeeded);
    final done = await repo.confirmPurchase(start.purchase.id);

    expect(start.checkout.paymentId, 'sbx_1');
    expect(done.status, PurchaseStatus.completed);
    expect(sent.map((r) => r.url.path), ['/api/v1/store/books/ruth/purchases', '/api/v1/payments/sandbox/payments/sbx_1/succeeded', '/api/v1/store/purchases/p1/confirm']);
  });

  test('downloads the book bundle for a translation', () async {
    serve({
      'GET /v1/store/books/ruth/download?version=de-tkw': (_) => {
        'format': 'biblenprayer.book.v1',
        'translation': {'id': 'de-tkw', 'abbreviation': 'TKW'},
        'book': {'id': 'ruth', 'name': 'Ruth', 'order': 8, 'chapters': 1},
        'chapters': [
          {
            'chapter': 1,
            'verses': [
              {'verse': 1, 'text': 'Zur Zeit, als die Richter richteten.'},
            ],
          },
        ],
      },
    });

    final book = await repo.download('ruth', 'de-tkw');

    expect(book.version, 'de-tkw');
    expect(book.chapter(1)!.verses.single.text, 'Zur Zeit, als die Richter richteten.');
  });
}
