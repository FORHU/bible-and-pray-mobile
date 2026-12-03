import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/api/read_chapters_journal.dart';
import 'package:biblenprayer/features/bible/models/read_chapters.dart';
import 'package:biblenprayer/features/bible/stores/read_chapters_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// The example data, with a switch for the connection and for the session.
class SwitchableRepository extends MockBibleRepository {
  SwitchableRepository() : super(latency: Duration.zero);

  bool offline = false;
  bool signedOut = false;
  final sent = <String>[];

  void _check() {
    if (offline) throw const NetworkError('offline');
    if (signedOut) throw const Unauthorized('Unauthorized');
  }

  @override
  Future<Map<String, Set<int>>> fetchReadChapters(String version) async {
    _check();
    return super.fetchReadChapters(version);
  }

  @override
  Future<Set<int>> setChapterRead(String version, String bookId, int chapter, {required bool read}) async {
    _check();
    sent.add('${read ? '+' : '-'}$version/$bookId/$chapter');
    return super.setChapterRead(version, bookId, chapter, read: read);
  }
}

void main() {
  late SwitchableRepository repo;
  late MemoryReadChaptersJournal journal;
  String? account;

  ReadChaptersStore store() => ReadChaptersStore(repo, journal: journal, account: () => account);

  setUp(() {
    repo = SwitchableRepository();
    journal = MemoryReadChaptersJournal();
    account = 'ruth';
  });

  test('syncs the chapters you marked read from the server, by book', () async {
    final reading = store();

    await reading.sync('en-asv');

    expect(reading.chaptersIn('en-asv', 'ruth'), {1, 2, 3, 4});
    expect(reading.chaptersIn('en-asv', 'jonah'), {1, 2});
    expect(reading.chaptersIn('en-asv', 'genesis'), isEmpty);
    expect(reading.chaptersIn('de-tkw', 'ruth'), isEmpty);
  });

  test('marking and unmarking show at once and reach the server', () async {
    final reading = store();
    await reading.sync('en-asv');
    var changes = 0;
    reading.addListener(() => changes++);

    final marking = reading.setRead('en-asv', 'genesis', 1, read: true);
    expect(reading.isRead('en-asv', 'genesis', 1), isTrue, reason: 'shown before the server answers');
    expect(await marking, isTrue);
    expect(await reading.setRead('en-asv', 'jonah', 2, read: false), isTrue);

    expect(repo.sent, ['+en-asv/genesis/1', '-en-asv/jonah/2']);
    expect(reading.chaptersIn('en-asv', 'jonah'), {1});
    expect(changes, greaterThan(0));
    expect((await repo.fetchReadChapters('en-asv'))['genesis'], {1});
  });

  test('offline, a mark is kept on this device and sent on the next sync', () async {
    final reading = store();
    await reading.sync('en-asv');
    repo.offline = true;

    expect(await reading.setRead('en-asv', 'genesis', 1, read: true), isFalse, reason: 'not on the server yet');
    expect(await reading.setRead('en-asv', 'genesis', 2, read: true), isFalse);
    expect(await reading.setRead('en-asv', 'genesis', 2, read: false), isFalse, reason: 'replaces the earlier mark of chapter 2');
    expect(reading.chaptersIn('en-asv', 'genesis'), {1});
    expect(reading.hasPending, isTrue);
    expect(repo.sent, isEmpty);

    repo.offline = false;
    await reading.sync('en-asv');

    expect(repo.sent, ['+en-asv/genesis/1', '-en-asv/genesis/2']);
    expect(reading.hasPending, isFalse);
    expect(reading.chaptersIn('en-asv', 'genesis'), {1});
  });

  test('what you read survives a restart without a connection, pending marks included', () async {
    final first = store();
    await first.sync('en-asv');
    repo.offline = true;
    await first.setRead('en-asv', 'genesis', 3, read: true);

    final afterRestart = store();
    await afterRestart.sync('en-asv');

    expect(afterRestart.chaptersIn('en-asv', 'ruth'), {1, 2, 3, 4});
    expect(afterRestart.chaptersIn('en-asv', 'genesis'), {3});
    expect(afterRestart.hasPending, isTrue);

    repo.offline = false;
    await afterRestart.sync('en-asv');
    expect(repo.sent, ['+en-asv/genesis/3']);
  });

  test('a refused mark is undone and its reason passed on', () async {
    final reading = store();
    await reading.sync('en-asv');

    await expectLater(reading.setRead('en-asv', 'genesis', 51, read: true), throwsA(isA<NotFound>()));
    expect(reading.isRead('en-asv', 'genesis', 51), isFalse);
    expect(reading.hasPending, isFalse);

    repo.signedOut = true;
    await expectLater(reading.setRead('en-asv', 'genesis', 1, read: true), throwsA(isA<Unauthorized>()));
    expect(reading.isRead('en-asv', 'genesis', 1), isFalse);
    expect(reading.hasPending, isFalse);
  });

  test('signed out, sync leaves nothing read and does not throw', () async {
    repo.signedOut = true;
    final reading = store();

    await reading.sync('en-asv');

    expect(reading.chaptersIn('en-asv', 'ruth'), isEmpty);
  });

  test("each account has its own reading on this device", () async {
    final reading = store();
    await reading.sync('en-asv');
    repo.offline = true;
    await reading.setRead('en-asv', 'genesis', 1, read: true);

    account = 'naomi';
    await reading.sync('en-asv');
    expect(reading.chaptersIn('en-asv', 'genesis'), isEmpty);
    expect(reading.chaptersIn('en-asv', 'ruth'), isEmpty, reason: "naomi's reading is not known offline");
    expect(reading.hasPending, isFalse);

    account = 'ruth';
    await reading.sync('en-asv');
    expect(reading.chaptersIn('en-asv', 'genesis'), {1});
  });

  test('the journal round-trips through JSON', () {
    const snapshot = ReadChaptersSnapshot(
      server: {
        'en-asv': {
          'ruth': {1, 2},
        },
      },
      pending: [PendingMark(version: 'en-asv', bookId: 'genesis', chapter: 3, read: true)],
    );

    final copy = ReadChaptersSnapshot.fromJson(snapshot.toJson());

    expect(copy.server, snapshot.server);
    expect(copy.pending.single.key, 'en-asv/genesis/3');
    expect(copy.pending.single.read, isTrue);
  });
}
