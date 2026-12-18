import 'dart:async';

import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/api/prayer_repository.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/features/prayers/stores/prayer_store.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('quiet Prayer Wall checks', () {
    test('a request posted by someone else appears without a loading bar', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository, refreshOnTabChange: true);
      await prayers.load();
      expect(prayers.requests.map((r) => r.id), ['older']);

      final loadingSeen = <bool>[];
      prayers.addListener(() => loadingSeen.add(prayers.wallLoading));
      repository.add('newer');
      await prayers.checkWallForUpdates();

      expect(prayers.requests.map((r) => r.id), ['newer', 'older']);
      expect(prayers.wallTotal, 2);
      expect(loadingSeen, isNot(contains(true)));
      expect(prayers.wallError, isNull);
    });

    test('nothing is asked for while For me or History is open', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository);
      await prayers.load();
      prayers.showTab(PrayerTab.mine);
      final before = repository.wallFetches;

      await prayers.checkWallForUpdates();

      expect(repository.wallFetches, before);
    });

    test('checks wait while a request is open to listen or pray', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository);
      await prayers.load();
      final before = repository.wallFetches;
      repository.add('newer');

      prayers.pauseWallChecks();
      await prayers.checkWallForUpdates();
      expect(repository.wallFetches, before);
      expect(prayers.requests.map((r) => r.id), ['older']);

      prayers.resumeWallChecks();
      await prayers.checkWallForUpdates();
      expect(prayers.requests.map((r) => r.id), ['newer', 'older']);
    });

    test('an older answer never hides a request you just posted', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository);
      await prayers.load();

      final gate = Completer<void>();
      repository.gate = gate;
      final check = prayers.checkWallForUpdates();
      repository.gate = null;
      await prayers.postRequest(
        title: 'Mine',
        kind: RequestKind.text,
        anonymous: false,
        authorName: 'Joel',
        place: 'Manila',
        text: 'Please pray.',
      );
      gate.complete();
      await check;

      expect(prayers.requests.map((r) => r.id), contains('posted'));
    });

    test('a failed check keeps the wall as it was and shows no error', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository);
      await prayers.load();
      repository.fail = true;

      await prayers.checkWallForUpdates();

      expect(prayers.requests.map((r) => r.id), ['older']);
      expect(prayers.wallError, isNull);
    });

    test('pulling down reloads whichever list is showing', () async {
      final repository = _LiveWallRepository(['older']);
      final prayers = PrayerStore(repository);
      await prayers.load();
      repository.add('newer');

      await prayers.refreshCurrentTab();

      expect(prayers.requests.map((r) => r.id), ['newer', 'older']);
    });

    test('pages loaded with Load more stay when a new request arrives', () async {
      final repository = _LiveWallRepository(['d', 'c', 'b', 'a'], pageSize: 2);
      final prayers = PrayerStore(repository);
      await prayers.load();
      await prayers.loadMore();
      expect(prayers.requests.map((r) => r.id), ['d', 'c', 'b', 'a']);

      repository.add('e');
      await prayers.checkWallForUpdates();

      expect(prayers.requests.map((r) => r.id), ['e', 'd', 'c', 'b', 'a']);
      expect(prayers.wallTotal, 5);
    });
  });
}

/// A wall on a pretend server: [add] posts a request as someone else would.
class _LiveWallRepository extends MockPrayerRepository {
  _LiveWallRepository(List<String> newestFirst, {this.pageSize = 50})
    : super(latency: Duration.zero) {
    for (final id in newestFirst.reversed) {
      add(id);
    }
  }

  final int pageSize;
  final _wall = <PrayerRequest>[];
  var _minutes = 0;
  int wallFetches = 0;
  bool fail = false;
  Completer<void>? gate;

  void add(String id) {
    _minutes++;
    _wall.insert(0, _request(id, DateTime.utc(2026, 12, 18).add(Duration(minutes: _minutes))));
  }

  static PrayerRequest _request(String id, DateTime createdAt) => PrayerRequest(
    id: id,
    title: id,
    author: 'Requester',
    place: 'Davao',
    hoursLeft: 18,
    prayedCount: 0,
    transcript: 'Please pray.',
    voices: const [],
    requestSeconds: 0,
    kind: RequestKind.text,
    createdAt: createdAt,
  );

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    wallFetches++;
    final snapshot = List<PrayerRequest>.of(_wall);
    final wait = gate;
    if (wait != null) await wait.future;
    if (fail) throw StateError('No connection');
    final start = (filters.page - 1) * pageSize;
    return PrayerWallPage(
      items: snapshot.skip(start).take(pageSize).toList(),
      categories: const [],
      total: snapshot.length,
      page: filters.page,
      pageSize: pageSize,
    );
  }

  @override
  Future<PrayerRequest> postRequest({
    required String title,
    required RequestKind kind,
    required bool anonymous,
    required String authorName,
    required String place,
    String? text,
    Duration? length,
    RecordedClip? clip,
    String? category,
  }) async => _request('posted', DateTime.utc(2026, 12, 19));
}
