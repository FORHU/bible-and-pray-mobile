import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import '../../app/api/api_client.dart';
import 'playback.dart';
import 'recorder.dart';
import 'recording_file.dart';

/// Microphone loudness (dBFS, 0 is the loudest) as a waveform bar from 0 to 1. Quieter than
/// -50 dBFS is silence.
double levelFromDbfs(double dbfs) => ((dbfs + 50) / 50).clamp(0.0, 1.0);

enum AudioSourceKind { url, file, asset }

/// How to play [item]: from a URL (a voice-over, or a take on the web), a file (a take on a phone)
/// or a bundled asset (an audible example). Null when it has no audio at all and is simulated.
///
/// The order matters. A real recording wins, so adding an asset to example data cannot change what
/// already plays; the asset is a last resort, reached only by items that would otherwise be silent.
(AudioSourceKind, String)? audioSourceOf(
  PlaybackItem item, {
  required bool web,
}) {
  final url = item.url;
  if (url != null) return (AudioSourceKind.url, url);
  final path = item.localPath;
  if (path != null && path.isNotEmpty) {
    if (web || path.startsWith('blob:')) return (AudioSourceKind.url, path);
    return (AudioSourceKind.file, path);
  }
  final asset = item.assetPath;
  if (asset != null && asset.isNotEmpty) return (AudioSourceKind.asset, asset);
  return null;
}

/// Authenticated audio is fetched through [ApiClient] because audioplayers' [UrlSource] does not
/// accept request headers. Public URLs remain streamed directly by the player.
Future<Source> audioSourceForUrl(
  String url, {
  bool requiresAuthentication = false,
  ApiClient? apiClient,
  Duration timeout = const Duration(seconds: 60),
}) async {
  if (!requiresAuthentication) return UrlSource(url);
  final client = apiClient;
  if (client == null) {
    throw StateError('An ApiClient is required for authenticated audio.');
  }
  final response = await client.getBytesFromUrl(
    url,
    auth: true,
    limit: timeout,
  );
  return BytesSource(response.bytes, mimeType: response.contentType);
}

/// Plays real recordings through the device. Items without audio (example data) play on
/// [fallback], the simulated engine, so mock features keep working.
class DevicePlaybackEngine implements PlaybackEngine {
  DevicePlaybackEngine({PlaybackEngine? fallback, this.apiClient})
    : _fallback = fallback ?? SimulatedPlaybackEngine();

  final PlaybackEngine _fallback;
  final ApiClient? apiClient;
  final _player = AudioPlayer();
  StreamSubscription<void>? _completion;
  Completer<void>? _done;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) async {
    stop();
    final source = audioSourceOf(item, web: kIsWeb);
    if (source == null) return _fallback.play(item, onStarted: onStarted);
    final done = _done = Completer<void>();
    _completion = _player.onPlayerComplete.listen((_) => _finish(done));
    try {
      final playerSource = switch (source) {
        (AudioSourceKind.url, final url) => await audioSourceForUrl(
          url,
          requiresAuthentication: item.requiresAuthentication,
          apiClient: apiClient,
        ),
        (AudioSourceKind.file, final path) => DeviceFileSource(path),
        // audioplayers resolves this against its own 'assets/' prefix, so the stored path leaves
        // that folder out: 'audio/sample-prayer.wav' is the asset 'assets/audio/sample-prayer.wav'.
        (AudioSourceKind.asset, final path) => AssetSource(path),
      };
      await _player.play(playerSource);
      onStarted?.call();
    } catch (e) {
      // Not playable (gone, offline, unsupported): end it rather than hang the queue.
      debugPrint('Playback failed: $e');
      _finish(done);
      rethrow;
    }
    return done.future;
  }

  void _finish(Completer<void> done) {
    if (!done.isCompleted) done.complete();
  }

  @override
  void stop() {
    _fallback.stop();
    _completion?.cancel();
    _completion = null;
    final done = _done;
    _done = null;
    if (done != null) {
      unawaited(_player.stop());
      _finish(done);
    }
  }
}

/// Records from the microphone as 16 kHz mono WAV (what the API accepts; about 1 MB for 30 s).
/// Asks for the microphone the first time it starts.
class MicRecorder implements VoiceRecorder {
  MicRecorder({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  StreamSubscription<Amplitude>? _amplitude;
  double _level = 0;

  static const config = RecordConfig(
    encoder: AudioEncoder.wav,
    sampleRate: 16000,
    numChannels: 1,
  );

  @override
  bool get isSimulated => false;

  @override
  Future<void> start() async {
    if (!await _recorder.hasPermission()) throw const MicrophoneDenied();
    _level = 0;
    await _recorder.start(config, path: await newRecordingPath());
    _amplitude = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen((a) => _level = levelFromDbfs(a.current));
  }

  @override
  double level(Duration elapsed) => _level;

  @override
  Future<RecordedClip> stop(Duration length) async {
    await _amplitude?.cancel();
    _amplitude = null;
    final path = await _recorder.stop();
    if (path == null || path.isEmpty) return RecordedClip(length: length);
    return RecordedClip(
      length: length,
      path: path,
      read: () => readRecording(path),
    );
  }

  @override
  Future<void> cancel() async {
    await _amplitude?.cancel();
    _amplitude = null;
    if (await _recorder.isRecording()) await _recorder.cancel();
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
