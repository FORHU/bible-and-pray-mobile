import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/circles/stores/circle_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what [CircleStore] actually passed down to the repository, so the store cannot quietly
/// rewrite or drop a page argument on its way to `GET /v1/circles/:id/prayers`.
class _RecordingCircleRepository extends MockCircleRepository {
  _RecordingCircleRepository() : super(latency: Duration.zero);

  final List<({int page, int pageSize})> prayerReads = [];
  final List<({String circleId, String title})> posts = [];

  @override
  Future<CirclePrayerPage> fetchPrayerRequests(
    String circleId, {
    int page = 1,
    int pageSize = 20,
  }) {
    prayerReads.add((page: page, pageSize: pageSize));
    return super.fetchPrayerRequests(circleId, page: page, pageSize: pageSize);
  }

  @override
  Future<CirclePrayerRequest> postPrayerRequest({
    required String circleId,
    required String title,
  }) {
    posts.add((circleId: circleId, title: title));
    return super.postPrayerRequest(circleId: circleId, title: title);
  }
}

void main() {
  test('reading selections round-trip through the store and are scoped to the Circle', () async {
    final store = CircleStore(_RecordingCircleRepository());
    const ref = (version: 'en-asv', bookId: 'john', chapter: 2);
    expect(await store.fetchReadingSelection('c2'), isNull);
    final saved = await store.setReadingSelection('c2', ref);
    expect((await store.fetchReadingSelection('c2'))!.reference, saved.reference);
    expect(await store.fetchReadingSelection('c1'), isNull);
    await expectLater(store.fetchReadingSelection('missing'), throwsA(isA<NotFound>()));
  });

  group('CircleStore and the prayer board', () {
    test('mock store returns persisted Pray, Save and Unsave results', () async {
      final store = CircleStore(_RecordingCircleRepository());
      final row = (await store.fetchPrayerRequests('c1')).items.first;
      expect(store.supportsPrayerActions, isTrue);
      for (var i = 0; i < 2; i++) {
        expect(await store.prayFor(circleId: 'c1', requestId: row.id),
            (prayedByMe: true, prayedCount: row.prayedCount + 1));
      }
      for (final saved in [true, false]) {
        expect(await store.toggleSaved(circleId: 'c1', requestId: row.id), saved);
        final current = (await store.fetchPrayerRequests('c1')).items.first;
        expect(current.savedByMe, saved);
        expect(current.prayedCount, row.prayedCount + 1);
        expect(current.prayedByMe, isTrue);
      }
    });

    test('the mock store answers an own request once and keeps its first timestamp', () async {
      final store = CircleStore(_RecordingCircleRepository());
      final mine = await store.postPrayerRequest(circleId: 'c1', title: 'An exam');
      await store.toggleSaved(circleId: 'c1', requestId: mine.id);
      final first = await store.markAnswered(circleId: 'c1', requestId: mine.id);
      final repeated = await store.markAnswered(circleId: 'c1', requestId: mine.id);
      final stored = (await store.fetchPrayerRequests('c1')).items.singleWhere((r) => r.id == mine.id);
      expect(first.answeredAt, isNotNull);
      expect(repeated.answeredAt, first.answeredAt);
      expect(stored.answeredAt, first.answeredAt);
      expect(stored.status, CirclePrayerStatus.answered);
      expect(stored.savedByMe, isTrue);
    });

    test('the mock store refuses non-authors and unknown requests', () async {
      final store = CircleStore(_RecordingCircleRepository());
      final other = (await store.fetchPrayerRequests('c1')).items.first;
      await expectLater(store.markAnswered(circleId: 'c1', requestId: other.id),
          throwsA(isA<Forbidden>().having((e) => e.code, 'code', 'circle_prayer_not_author')));
      await expectLater(store.markAnswered(circleId: 'c1', requestId: 'missing'), throwsA(isA<NotFound>()));
      expect((await store.fetchPrayerRequests('c1')).items.first.status, CirclePrayerStatus.open);
    });

    test('a refresh reads page one and returns the whole page', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);

      final page = await store.fetchPrayerRequests('c1');

      expect(repo.prayerReads, [(page: 1, pageSize: 20)]);
      expect(page.items, isNotEmpty);
      expect(page.page, 1);
      expect(page.total, page.items.length);
    });

    test('page and pageSize are passed down exactly as given', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);

      await store.fetchPrayerRequests('c1', page: 3, pageSize: 5);

      expect(repo.prayerReads, [(page: 3, pageSize: 5)]);
    });

    test('paging through the board yields each request once', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);
      final whole = await store.fetchPrayerRequests('c1');

      final gathered = <String>[];
      for (var page = 1; gathered.length < whole.total; page++) {
        final slice = await store.fetchPrayerRequests('c1', page: page, pageSize: 1);
        expect(slice.items, isNotEmpty, reason: 'page $page should still have a row');
        gathered.addAll(slice.items.map((r) => r.id));
      }

      expect(gathered.toSet().length, gathered.length, reason: 'no request appears twice');
      expect(gathered, whole.items.map((r) => r.id).toList());
    });

    test('a page past the end is empty, and still reports the total', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);

      final page = await store.fetchPrayerRequests('c1', page: 9);

      expect(page.items, isEmpty);
      expect(page.total, greaterThan(0));
    });

    test('creating a request forwards the circle and title untouched', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);

      final created = await store.postPrayerRequest(circleId: 'c1', title: 'My exam');

      expect(repo.posts, [(circleId: 'c1', title: 'My exam')]);
      expect(created.title, 'My exam');
      expect(created.status, CirclePrayerStatus.open);
    });

    test('a created request is on the next page the store reads', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);
      final before = await store.fetchPrayerRequests('c1');

      await store.postPrayerRequest(circleId: 'c1', title: 'My exam');
      final after = await store.fetchPrayerRequests('c1');

      expect(after.total, before.total + 1);
      expect(after.items.map((r) => r.title), contains('My exam'));
    });

    test('the activity feed is paged through the store too', () async {
      final repo = _RecordingCircleRepository();
      final store = CircleStore(repo);

      final page = await store.fetchPrayerUpdates('c1', page: 1, pageSize: 1);

      expect(page.items.length, 1);
      expect(page.pageSize, 1);
      expect(page.total, greaterThanOrEqualTo(1));
    });
  });
}
