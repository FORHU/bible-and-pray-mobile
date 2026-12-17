import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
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

  test('any book downloads free for offline reading, in any translation, as often as you like', () async {
    await loaded();
    final progress = <double>[];
    store.addListener(() {
      final p = store.progressOf('ruth', 'en-asv');
      if (p != null) progress.add(p);
    });

    await store.download('ruth', 'en-asv');
    await store.download('ruth', 'en-asv');
    await store.download('ruth', 'de-tkw');

    expect(store.isDownloaded('ruth', 'en-asv'), isTrue);
    expect(store.isDownloaded('ruth', 'de-tkw'), isTrue);
    expect((await offline.read('en-asv', 'ruth'))!.chapters, hasLength(4));
    expect(progress, isNotEmpty);
    expect(store.progressOf('ruth', 'en-asv'), isNull);
    expect(repo.downloads, 3);
  });

  test('removing the copy on this device lets you download it again', () async {
    await loaded();
    await store.download('ruth', 'en-asv');

    await store.removeDownload('ruth', 'en-asv');
    expect(store.isDownloaded('ruth', 'en-asv'), isFalse);

    await store.download('ruth', 'en-asv');
    expect(store.isDownloaded('ruth', 'en-asv'), isTrue);
  });

  test('loading lists the books already on this device, without asking the server', () async {
    await loaded();
    await store.download('ruth', 'en-asv');
    repo.signedOut = true;

    await loaded();

    expect(store.isDownloaded('ruth', 'en-asv'), isTrue);
    expect(store.needsAccount, isFalse);
  });

  test('without an account nothing downloads, but books on the device still read', () async {
    await loaded();
    await store.download('ruth', 'en-asv');
    repo.signedOut = true;

    await expectLater(store.download('john', 'en-asv'), throwsA(isA<Unauthorized>()));

    expect(store.needsAccount, isTrue);
    expect(store.isDownloaded('john', 'en-asv'), isFalse);
    expect((await offline.read('en-asv', 'ruth'))!.chapters, hasLength(4));
  });
}
