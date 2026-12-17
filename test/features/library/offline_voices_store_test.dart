import 'dart:convert';

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/models/voice_pack.dart';
import 'package:biblenprayer/features/library/offline/voice_pack_storage.dart';
import 'package:biblenprayer/features/library/stores/offline_voices_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// Example voices whose files can arrive damaged.
class DamagingRepository extends MockLibraryRepository {
  DamagingRepository() : super(latency: Duration.zero);

  /// How many times each listed voice arrives damaged before it arrives whole.
  final damaged = <String, int>{};

  @override
  Future<List<int>> downloadVoice(VoiceFile file) async {
    final left = damaged[file.id] ?? 0;
    if (left > 0) {
      damaged[file.id] = left - 1;
      return utf8.encode('damaged');
    }
    return super.downloadVoice(file);
  }
}

void main() {
  late DamagingRepository repo;
  late MemoryVoicePackStorage storage;
  late OfflineVoicesStore store;
  String? account;
  late List<String> lostBooks;

  setUp(() {
    repo = DamagingRepository();
    storage = MemoryVoicePackStorage();
    account = 'ana';
    lostBooks = [];
    store = OfflineVoicesStore(
      repo,
      storage,
      account: () => account,
      concurrency: 2,
      onNotOwned: (bookId) async => lostBooks.add(bookId),
    );
  });

  test('downloads every voice of a book you own and plays them from the device', () async {
    expect(await store.download('matthew', 'en-asv'), isTrue);

    final pack = store.pack('matthew', 'en-asv')!;
    expect(pack.files.map((f) => f.verse), [1, 2, 3]);
    expect(storage.files.keys, hasLength(3));
    expect(repo.voiceDownloads, 3);
    expect(store.progressOf('matthew', 'en-asv'), isNull);

    final readings = await store.offlineReadings('en-asv', 'matthew', 1);
    expect(readings.keys, [1, 2, 3]);
    expect(readings[1]!.readerName, 'Example reader');
    expect(await store.offlineReadings('en-asv', 'matthew', 2), isEmpty);
  });

  test('voices belong to the account that downloaded them; signing out hides them', () async {
    await store.download('matthew', 'en-asv');

    account = 'ben';
    await store.load();
    expect(store.pack('matthew', 'en-asv'), isNull);
    expect(await store.offlineReadings('en-asv', 'matthew', 1), isEmpty);

    account = null;
    await store.load();
    expect(store.pack('matthew', 'en-asv'), isNull);
    expect(() => store.download('matthew', 'en-asv'), throwsA(isA<Unauthorized>()));

    account = 'ana';
    await store.load();
    expect(store.pack('matthew', 'en-asv'), isNotNull);
  });

  test('a book you do not own has no voices to download', () async {
    await expectLater(store.download('ruth', 'en-asv'), throwsA(isA<Forbidden>()));
    expect(store.pack('ruth', 'en-asv'), isNull);
  });

  test('a translation whose voices are switched off has none to download', () async {
    repo.offlineVoices = false;

    await expectLater(
      store.download('matthew', 'en-asv'),
      throwsA(isA<Conflict>().having((e) => e.code, 'code', 'offline_voices_unavailable')),
    );
    expect(storage.files, isEmpty);
  });

  test('cancelling keeps the finished files, and the next download fetches only the rest', () async {
    store = OfflineVoicesStore(repo, storage, account: () => account, concurrency: 1);
    var cancelled = false;
    store.addListener(() {
      final progress = store.progressOf('matthew', 'en-asv');
      if (!cancelled && progress != null && progress.done == 1) {
        cancelled = true;
        store.cancel('matthew', 'en-asv');
      }
    });

    expect(await store.download('matthew', 'en-asv'), isFalse);
    expect(store.pack('matthew', 'en-asv'), isNull, reason: 'a stopped download is not listed');
    expect(storage.files, hasLength(1));

    expect(await store.download('matthew', 'en-asv'), isTrue);
    expect(store.pack('matthew', 'en-asv')!.files, hasLength(3));
    expect(repo.voiceDownloads, 3, reason: 'the finished file was not fetched again');
  });

  test('a failed file stops the download; the saved files stay for the next try', () async {
    repo.failVoice = 'en-asv-matthew-1-2';

    await expectLater(store.download('matthew', 'en-asv'), throwsA(isA<NetworkError>()));
    expect(store.pack('matthew', 'en-asv'), isNull);
    final saved = storage.files.length;
    expect(saved, greaterThan(0));

    repo.failVoice = null;
    expect(await store.download('matthew', 'en-asv'), isTrue);
    expect(storage.files, hasLength(3));
  });

  test('a damaged file is fetched once more; damaged twice, nothing of it is kept', () async {
    repo.damaged['en-asv-matthew-1-1'] = 1;
    expect(await store.download('matthew', 'en-asv'), isTrue);

    await store.remove('matthew', 'en-asv');
    repo.damaged['en-asv-matthew-1-1'] = 2;
    await expectLater(store.download('matthew', 'en-asv'), throwsA(isA<VoiceFileMismatch>()));
    expect(storage.files.keys, isNot(contains('ana/en-asv/matthew/en-asv-matthew-1-1')));
  });

  test('a download already running is not started twice', () async {
    final first = store.download('matthew', 'en-asv');
    expect(await store.download('matthew', 'en-asv'), isFalse);
    expect(await first, isTrue);
    expect(repo.manifests, 1);
  });

  test('removing voices deletes their files and keeps other books', () async {
    await store.download('matthew', 'en-asv');
    await store.download('matthew', 'de-tkw');

    await store.remove('matthew', 'en-asv');

    expect(store.pack('matthew', 'en-asv'), isNull);
    expect(store.pack('matthew', 'de-tkw'), isNotNull);
    expect(storage.files.keys.every((k) => k.startsWith('ana/de-tkw/')), isTrue);
  });

  group('keeping packs current', () {
    setUp(() async {
      await store.download('matthew', 'en-asv');
      repo.manifests = 0;
      repo.voiceDownloads = 0;
    });

    test('nothing changed: one small request, no files', () async {
      await store.syncAll();

      expect(repo.manifests, 1);
      expect(repo.voiceDownloads, 0);
      expect(store.pack('matthew', 'en-asv')!.files, hasLength(3));
    });

    test('a new voice downloads and a removed one is deleted', () async {
      repo.voicesPerBook = 4;
      repo.removedVoices.add('en-asv-matthew-1-2');

      await store.syncAll();

      expect(store.pack('matthew', 'en-asv')!.files.map((f) => f.verse), [1, 3, 4]);
      expect(repo.voiceDownloads, 1);
      expect(storage.files.keys, isNot(contains('ana/en-asv/matthew/en-asv-matthew-1-2')));
      expect(storage.files, hasLength(3));
    });

    test('a book you no longer own loses its voices, and its text goes too', () async {
      store = OfflineVoicesStore(_Refunded(), storage, account: () => account, onNotOwned: (bookId) async => lostBooks.add(bookId));

      await store.syncAll();

      expect(store.pack('matthew', 'en-asv'), isNull);
      expect(storage.files, isEmpty);
      expect(lostBooks, ['matthew']);
    });

    test('voices whose rights were switched off leave the device', () async {
      repo.offlineVoices = false;

      await store.syncAll();

      expect(store.pack('matthew', 'en-asv'), isNull);
      expect(storage.files, isEmpty);
    });

    test('offline, the packs stay as they are', () async {
      store = OfflineVoicesStore(_Offline(), storage, account: () => account);

      await store.syncAll();

      expect(store.pack('matthew', 'en-asv'), isNotNull);
      expect(storage.files, hasLength(3));
    });
  });
}

/// The server after a refund: you no longer own Matthew.
class _Refunded extends MockLibraryRepository {
  _Refunded() : super(latency: Duration.zero);

  @override
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag}) async =>
      throw const Forbidden('Purchase this book to download it.', 'not_owned');
}

/// No connection.
class _Offline extends MockLibraryRepository {
  _Offline() : super(latency: Duration.zero);

  @override
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag}) async =>
      throw const NetworkError('offline');
}
