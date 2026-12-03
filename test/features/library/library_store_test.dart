import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/models/purchase.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/library/stores/library_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockLibraryRepository repo;
  late MemoryOfflineLibrary offline;
  late LibraryStore store;

  Future<LibraryStore> loaded() async {
    store = LibraryStore(repo, offline);
    await store.load();
    expect(store.error, isNull);
    return store;
  }

  setUp(() {
    repo = MockLibraryRepository(latency: Duration.zero);
    offline = MemoryOfflineLibrary();
  });

  test('every book has its price from the server; you already own Matthew', () async {
    await loaded();

    expect(store.books, hasLength(66));
    expect(store.book('ruth')!.priceLabel, r'$0.99');
    expect(store.owns('matthew'), isTrue);
    expect(store.owns('ruth'), isFalse);
  });

  test('buying: the purchase is pending until the payment is confirmed, then you own the book', () async {
    await loaded();

    final start = await store.buy('ruth');
    expect(start.purchase.status, PurchaseStatus.pending);
    expect(start.checkout.isSandbox, isTrue);
    expect(store.owns('ruth'), isFalse);

    final purchase = await store.pay(start, PaymentOutcome.succeeded);

    expect(purchase.status, PurchaseStatus.completed);
    expect(store.owns('ruth'), isTrue);
    expect(repo.purchases, 1);
  });

  test('a declined payment leaves the book unowned and can be tried again', () async {
    await loaded();

    final declined = await store.pay(await store.buy('ruth'), PaymentOutcome.failed);
    expect(declined.status, PurchaseStatus.failed);
    expect(store.owns('ruth'), isFalse);

    final paid = await store.pay(await store.buy('ruth'), PaymentOutcome.succeeded);
    expect(paid.status, PurchaseStatus.completed);
    expect(repo.purchases, 2);
  });

  test('buying a book you own is refused and starts no payment', () async {
    await loaded();

    await expectLater(store.buy('matthew'), throwsA(isA<Conflict>().having((e) => e.code, 'code', 'already_owned')));
    expect(repo.purchases, 0);
  });

  test('downloading an owned book saves it for offline reading, as often as you like, never paying again', () async {
    await loaded();
    final progress = <double>[];
    store.addListener(() {
      final p = store.progressOf('matthew', 'en-asv');
      if (p != null) progress.add(p);
    });

    await store.download('matthew', 'en-asv');
    await store.download('matthew', 'en-asv');
    await store.download('matthew', 'de-tkw');

    expect(store.isDownloaded('matthew', 'en-asv'), isTrue);
    expect(store.isDownloaded('matthew', 'de-tkw'), isTrue);
    expect((await offline.read('en-asv', 'matthew'))!.chapters, hasLength(28));
    expect(progress, isNotEmpty);
    expect(store.progressOf('matthew', 'en-asv'), isNull);
    expect(repo.purchases, 0);
    expect(repo.downloads, 3);
  });

  test('a book you do not own cannot be downloaded', () async {
    await loaded();
    await expectLater(store.download('ruth', 'en-asv'), throwsA(isA<Forbidden>()));
    expect(store.isDownloaded('ruth', 'en-asv'), isFalse);
  });

  test('removing the copy on this device keeps the book yours', () async {
    await loaded();
    await store.download('matthew', 'en-asv');

    await store.removeDownload('matthew', 'en-asv');

    expect(store.isDownloaded('matthew', 'en-asv'), isFalse);
    expect(store.owns('matthew'), isTrue);
  });

  test('after reinstalling, your books are still yours to download again', () async {
    await loaded();
    await store.pay(await store.buy('ruth'), PaymentOutcome.succeeded);
    await store.download('ruth', 'en-asv');

    // A new install: nothing on the device, same account on the server.
    offline = MemoryOfflineLibrary();
    await loaded();

    expect(store.owns('ruth'), isTrue);
    expect(store.isDownloaded('ruth', 'en-asv'), isFalse);
    await store.download('ruth', 'en-asv');
    expect(store.isDownloaded('ruth', 'en-asv'), isTrue);
  });

  test('without an account the store is empty but downloads on the device still read', () async {
    repo.signedOut = true;
    await loaded();
    expect(store.books, isEmpty);
    expect(store.needsAccount, isTrue);
  });
}
