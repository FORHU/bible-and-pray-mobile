import 'dart:async';

/// Something to play: a verse take, a request or a prayer.
class PlaybackItem {
  const PlaybackItem({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.text,
    this.voice = 0,
    this.url,
    this.localPath,
    this.assetPath,
    this.requiresAuthentication = false,
    this.onStarted,
  });

  /// Identifies the row on screen that should light up while this plays.
  final String key;
  final String label;
  final String subtitle;

  /// What the recording says. The simulated engine uses it to decide how long to "play".
  final String text;

  /// Which reader's voice (index into the example people).
  final int voice;

  /// A recording to stream (a voice-over). Null for example recordings, which are simulated.
  final String? url;

  /// A recording on this device (your take before upload): a file path, or a `blob:` URL on the web.
  final String? localPath;

  /// A clip bundled with the app, relative to the `assets/` folder, e.g. `audio/sample-prayer.wav`.
  /// Lets example data be genuinely audible without pretending to have come from the API. Plays the
  /// same way on the web and on a phone, which an asset path passed off as a URL would not.
  final String? assetPath;

  /// Whether URL audio must be fetched with the signed-in API session.
  final bool requiresAuthentication;
  final void Function()? onStarted;
}

/// Plays audio. Swap [SimulatedPlaybackEngine] for a real player once recordings are streamed.
abstract interface class PlaybackEngine {
  /// Plays [item]; completes when it ends or when [stop] is called.
  Future<void> play(PlaybackItem item, {void Function()? onStarted});

  void stop();
}

/// Stands in for real audio: each item "plays" for a time based on how long its text is.
class SimulatedPlaybackEngine implements PlaybackEngine {
  SimulatedPlaybackEngine({
    this.perCharacter = const Duration(milliseconds: 55),
    this.minimum = const Duration(milliseconds: 1500),
  });

  final Duration perCharacter;
  final Duration minimum;

  Timer? _timer;
  Completer<void>? _done;

  Duration durationOf(PlaybackItem item) => minimum + perCharacter * item.text.length;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    stop();
    onStarted?.call();
    final done = _done = Completer<void>();
    _timer = Timer(durationOf(item), () {
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
  }
}
