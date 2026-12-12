import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../app/services.dart';
import 'recorder.dart';

enum RecorderPhase { idle, recording, done }

/// "Allow the microphone to record. You can change it in your device settings.", read from
/// outside any widget (a [RecorderController] is plain Dart, not a widget), kept in step with the
/// ARB catalogs by hand instead.
String _microphoneDeniedMessage(String localeCode) => switch (localeCode) {
  'ko' => '녹음하려면 마이크를 허용하세요. 기기 설정에서 변경할 수 있습니다.',
  'es' => 'Permite el micrófono para grabar. Puedes cambiarlo en la configuración de tu dispositivo.',
  'tl' => 'Payagan ang mikropono para makarekord. Maaari mo itong baguhin sa mga setting ng iyong device.',
  'ja' => '録音するにはマイクを許可してください。デバイスの設定で変更できます。',
  _ => 'Allow the microphone to record. You can change it in your device settings.',
};

/// "The microphone could not start. Please try again.", for the same reason as
/// [_microphoneDeniedMessage].
String _microphoneStartFailedMessage(String localeCode) => switch (localeCode) {
  'ko' => '마이크를 시작할 수 없습니다. 다시 시도해 주세요.',
  'es' => 'No se pudo iniciar el micrófono. Inténtalo de nuevo.',
  'tl' => 'Hindi nagsimula ang mikropono. Subukan ulit.',
  'ja' => 'マイクを起動できませんでした。もう一度お試しください。',
  _ => 'The microphone could not start. Please try again.',
};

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
      final localeCode = services.locale.language.code;
      _error = e is MicrophoneDenied ? _microphoneDeniedMessage(localeCode) : _microphoneStartFailedMessage(localeCode);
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
