import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/shared/audio/recorder_controller.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('records, counts up, and keeps the length when you stop', () {
    fakeAsync((async) {
      final c = RecorderController(maxSeconds: 20, recorder: SimulatedRecorder());
      c.start();
      async.flushMicrotasks();
      expect(c.phase, RecorderPhase.recording);
      async.elapse(const Duration(seconds: 3));
      expect(c.elapsed, const Duration(seconds: 3));
      c.stop();
      async.flushMicrotasks();
      expect(c.phase, RecorderPhase.done);
      expect(c.clip!.length, const Duration(seconds: 3));
      c.dispose();
    });
  });

  test('stops by itself at the limit', () {
    fakeAsync((async) {
      final c = RecorderController(maxSeconds: 20, recorder: SimulatedRecorder());
      c.start();
      async.elapse(const Duration(seconds: 25));
      expect(c.phase, RecorderPhase.done);
      expect(c.clip!.length, const Duration(seconds: 20));
      c.dispose();
    });
  });

  test('progress goes from 0 to 1 over the limit', () {
    fakeAsync((async) {
      final c = RecorderController(maxSeconds: 20, recorder: SimulatedRecorder());
      expect(c.progress, 0);
      c.start();
      async.elapse(const Duration(seconds: 10));
      expect(c.progress, closeTo(.5, .001));
      c.dispose();
    });
  });

  test('record again goes back to the start', () {
    fakeAsync((async) {
      final c = RecorderController(maxSeconds: 30, recorder: SimulatedRecorder());
      c.start();
      async.elapse(const Duration(seconds: 2));
      c.stop();
      async.flushMicrotasks();
      c.reset();
      expect(c.phase, RecorderPhase.idle);
      expect(c.elapsed, Duration.zero);
      expect(c.clip, isNull);
      c.dispose();
    });
  });

  test('the waveform keeps 48 bars that follow the input level', () {
    fakeAsync((async) {
      final c = RecorderController(maxSeconds: 30, recorder: SimulatedRecorder());
      c.start();
      async.elapse(const Duration(seconds: 2));
      expect(c.levels, hasLength(48));
      expect(c.levels.last, greaterThan(.05));
      c.dispose();
    });
  });

  test('a refused microphone leaves the recorder idle and says why', () {
    fakeAsync((async) {
      final recorder = _DeniedRecorder();
      final c = RecorderController(maxSeconds: 30, recorder: recorder);

      c.start();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 2));

      expect(c.phase, RecorderPhase.idle);
      expect(c.elapsed, Duration.zero);
      expect(c.error, contains('microphone'));

      recorder.allowed = true;
      c.start();
      async.flushMicrotasks();
      expect(c.phase, RecorderPhase.recording);
      expect(c.error, isNull);
      c.dispose();
    });
  });
}

class _DeniedRecorder extends SimulatedRecorder {
  bool allowed = false;

  @override
  Future<void> start() async {
    if (!allowed) throw const MicrophoneDenied();
  }
}
