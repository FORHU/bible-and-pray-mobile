import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'recorder.dart';

enum RecorderPhase { idle, recording, done }

/// Runs one recording: the clock, the scrolling waveform, the progress ring, and the automatic
/// stop at [maxSeconds]. Used by the verse, prayer and new-request sheets.
class RecorderController extends ChangeNotifier {
  RecorderController({required this.maxSeconds, required this._recorder, this.tick = const Duration(milliseconds: 50)});

  static const bars = 48;
  static const _quiet = .05;

  final int maxSeconds;
  final Duration tick;
  final VoiceRecorder _recorder;

  RecorderPhase _phase = RecorderPhase.idle;
  Duration _elapsed = Duration.zero;
  RecordedClip? _clip;
  List<double> _levels = List.filled(bars, _quiet);
  Timer? _timer;
  String? _error;

  RecorderPhase get phase => _phase;
  Duration get elapsed => _elapsed;
  RecordedClip? get clip => _clip;
  List<double> get levels => _levels;
  bool get isSimulated => _recorder.isSimulated;

  /// Why the last start failed (for example the microphone was refused), or null.
  String? get error => _error;
  Duration get maxLength => Duration(seconds: maxSeconds);
  double get progress => math.min(1, _elapsed.inMicroseconds / maxLength.inMicroseconds);

  Future<void> start() async {
    if (_phase == RecorderPhase.recording) return;
    _timer?.cancel();
    _phase = RecorderPhase.recording;
    _elapsed = Duration.zero;
    _clip = null;
    _error = null;
    _levels = List.filled(bars, _quiet);
    notifyListeners();
    _timer = Timer.periodic(tick, (_) => _onTick());
    try {
      await _recorder.start();
    } catch (e) {
      // No microphone (refused, missing, busy): back to the start, with the reason.
      _timer?.cancel();
      _timer = null;
      _phase = RecorderPhase.idle;
      _elapsed = Duration.zero;
      _levels = List.filled(bars, _quiet);
      _error = e is MicrophoneDenied ? e.message : 'The microphone could not start. Please try again.';
      notifyListeners();
    }
  }

  void _onTick() {
    _elapsed += tick;
    _levels = [..._levels.skip(1), math.max(_quiet, _recorder.level(_elapsed))];
    if (_elapsed >= maxLength) {
      stop();
    } else {
      notifyListeners();
    }
  }

  Future<void> stop() async {
    if (_phase != RecorderPhase.recording) return;
    _timer?.cancel();
    _timer = null;
    final length = _elapsed > maxLength ? maxLength : _elapsed;
    _phase = RecorderPhase.done;
    _clip = RecordedClip(length: length);
    notifyListeners();
    _clip = await _recorder.stop(length);
    notifyListeners();
  }

  /// "Record again": throw the take away and start over.
  void reset() {
    _timer?.cancel();
    _timer = null;
    _recorder.cancel();
    _phase = RecorderPhase.idle;
    _elapsed = Duration.zero;
    _clip = null;
    _levels = List.filled(bars, _quiet);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.cancel().whenComplete(_recorder.dispose);
    super.dispose();
  }
}
