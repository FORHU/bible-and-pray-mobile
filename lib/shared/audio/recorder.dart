import 'dart:math' as math;
import 'dart:typed_data';

/// A finished recording. [path] is where a real recorder saved the audio (a file, or a `blob:` URL
/// on the web) and [read] loads its bytes for upload; both are null when simulated.
class RecordedClip {
  const RecordedClip({required this.length, this.path, this.read, this.mimeType = 'audio/wav'});

  final Duration length;
  final String? path;
  final Future<Uint8List> Function()? read;
  final String mimeType;

  /// Real audio that can be played back and uploaded.
  bool get hasAudio => read != null;
}

/// The user (or the system) did not allow the microphone. [RecorderController] turns this into a
/// localized message; this class itself carries no English text to translate.
class MicrophoneDenied implements Exception {
  const MicrophoneDenied();

  @override
  String toString() => 'Microphone access denied';
}

/// Records from the microphone. Swap [SimulatedRecorder] for a real one (for example the
/// `record` package) when uploads exist; [RecorderController] does not change.
abstract interface class VoiceRecorder {
  bool get isSimulated;

  Future<void> start();

  /// The input level from 0 to 1, [elapsed] into the recording.
  double level(Duration elapsed);

  Future<RecordedClip> stop(Duration length);

  /// Throws the take away (record again).
  Future<void> cancel();

  /// Releases the microphone for good.
  Future<void> dispose();
}

/// Pretends to record: no microphone, no permission, a believable moving level.
class SimulatedRecorder implements VoiceRecorder {
  @override
  bool get isSimulated => true;

  @override
  Future<void> start() async {}

  @override
  double level(Duration elapsed) {
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    return .25 + .6 * (math.sin(t * 5.3) * math.sin(t * 1.7 + 1)).abs();
  }

  @override
  Future<RecordedClip> stop(Duration length) async => RecordedClip(length: length);

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}
}
