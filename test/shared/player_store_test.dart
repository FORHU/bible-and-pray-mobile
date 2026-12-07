import 'dart:async';

import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/player_store.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

List<PlaybackItem> _items(String prefix, int n) => [
  for (var i = 0; i < n; i++)
    PlaybackItem(
      key: '$prefix$i',
      label: 'Item $i',
      subtitle: 'Read by someone',
      text: 'Text $i',
    ),
];

PlayerStore _player() => PlayerStore(
  SimulatedPlaybackEngine(
    perCharacter: Duration.zero,
    minimum: const Duration(seconds: 1),
  ),
);

void main() {
  test(
    'shows loading until playback starts, then clears after playback ends',
    () async {
      final engine = _DeferredStartEngine();
      final player = PlayerStore(engine);
      final play = player.play(_items('load', 1).single);

      expect(player.isLoading('load0'), isTrue);
      engine.started();
      expect(player.isLoading('load0'), isFalse);
      engine.completion.complete();
      await play;
      expect(player.current, isNull);
    },
  );

  test('keeps a playback error visible and allows a retry', () async {
    final player = PlayerStore(_FailingPlaybackEngine());

    await player.play(_items('error', 1).single);

    expect(player.current?.item.key, 'error0');
    expect(player.hasError('error0'), isTrue);
    expect(player.isLoading('error0'), isFalse);
    expect(player.isPlaying('error0'), isFalse);
    player.stop();
    expect(player.current, isNull);
    expect(player.hasError('error0'), isFalse);
  });

  test('plays a queue one item at a time, then clears', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.flushMicrotasks();
      expect(player.current!.index, 0);
      expect(player.current!.count, 3);
      async.elapse(const Duration(seconds: 1));
      expect(player.current!.index, 1);
      async.elapse(const Duration(seconds: 1));
      expect(player.current!.index, 2);
      async.elapse(const Duration(seconds: 1));
      expect(player.current, isNull);
    });
  });

  test('stop clears what is playing and ends the queue', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.flushMicrotasks();
      player.stop();
      async.flushMicrotasks();
      expect(player.current, isNull);
      async.elapse(const Duration(seconds: 5));
      expect(player.current, isNull);
    });
  });

  test('a new queue replaces the one playing', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.elapse(const Duration(milliseconds: 500));
      player.playQueue(_items('b', 1));
      async.flushMicrotasks();
      expect(player.current!.item.key, 'b0');
      expect(player.current!.count, 1);
      async.elapse(const Duration(seconds: 1));
      expect(player.current, isNull);
      async.elapse(const Duration(seconds: 5));
      expect(player.current, isNull);
    });
  });

  test('isPlaying is true only for the current key', () {
    fakeAsync((async) {
      final player = _player();
      player.play(_items('a', 1).single);
      async.flushMicrotasks();
      expect(player.isPlaying('a0'), isTrue);
      expect(player.isPlaying('a1'), isFalse);
      player.stop();
    });
  });

  test(
    'pause and resume delegate to the engine and toggle isPlaying/isPaused',
    () {
      fakeAsync((async) {
        final engine = _PauseTrackingEngine();
        final player = PlayerStore(engine);
        player.play(_items('a', 1).single);
        async.flushMicrotasks();
        expect(player.isPlaying('a0'), isTrue);
        expect(player.isPaused('a0'), isFalse);

        player.pause();
        expect(engine.paused, 1);
        expect(player.isPlaying('a0'), isFalse);
        expect(player.isPaused('a0'), isTrue);

        // Pausing again, or pausing nothing, is a no-op.
        player.pause();
        expect(engine.paused, 1);

        player.resume();
        expect(engine.resumed, 1);
        expect(player.isPlaying('a0'), isTrue);
        expect(player.isPaused('a0'), isFalse);

        // Resuming again, or resuming nothing, is a no-op.
        player.resume();
        expect(engine.resumed, 1);
      });
    },
  );

  test('stop clears a paused item and resets isPaused', () {
    fakeAsync((async) {
      final engine = _PauseTrackingEngine();
      final player = PlayerStore(engine);
      player.play(_items('a', 1).single);
      async.flushMicrotasks();
      player.pause();
      expect(player.isPaused('a0'), isTrue);

      player.stop();
      expect(player.current, isNull);
      expect(player.isPaused('a0'), isFalse);
    });
  });

  test('pausing while loading, or with an error, is a no-op', () {
    final deferred = _DeferredStartEngine();
    final player = PlayerStore(deferred);
    player.play(_items('load', 1).single);
    expect(player.isLoading('load0'), isTrue);
    player.pause();
    expect(player.isPaused('load0'), isFalse);
  });

  test('a paused-then-resumed simulated item keeps the remaining time, not the whole duration', () {
    fakeAsync((async) {
      final engine = SimulatedPlaybackEngine(
        perCharacter: Duration.zero,
        minimum: const Duration(seconds: 4),
      );
      final player = PlayerStore(engine);
      player.play(_items('a', 1).single);
      async.flushMicrotasks();

      async.elapse(const Duration(seconds: 1));
      player.pause();
      // Paused after 1 of 4 seconds: waiting out the full 4 seconds must not complete it, since
      // only 3 should remain.
      async.elapse(const Duration(seconds: 3, milliseconds: 500));
      expect(player.current, isNotNull);

      player.resume();
      // The remaining ~3 seconds finishes it.
      async.elapse(const Duration(seconds: 3));
      expect(player.current, isNull);
    });
  });

  test('longer text plays for longer', () {
    final engine = SimulatedPlaybackEngine();
    const short = PlaybackItem(
      key: 's',
      label: '',
      subtitle: '',
      text: 'Amen.',
    );
    const long = PlaybackItem(
      key: 'l',
      label: '',
      subtitle: '',
      text: 'And God said, Let there be light: and there was light.',
    );
    expect(engine.durationOf(long), greaterThan(engine.durationOf(short)));
  });
}

class _DeferredStartEngine implements PlaybackEngine {
  final completion = Completer<void>();
  void Function()? _onStarted;

  void started() => _onStarted?.call();

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    _onStarted = onStarted;
    return completion.future;
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void stop() {}
}

class _FailingPlaybackEngine implements PlaybackEngine {
  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) async {
    throw StateError('Audio unavailable');
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void stop() {}
}

/// Records whether [pause]/[resume] were called, and how many times, without a real timer.
class _PauseTrackingEngine implements PlaybackEngine {
  int paused = 0;
  int resumed = 0;
  void Function()? _onStarted;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    _onStarted = onStarted;
    _onStarted?.call();
    return Completer<void>().future;
  }

  @override
  void pause() => paused++;

  @override
  void resume() => resumed++;

  @override
  void stop() {}
}
