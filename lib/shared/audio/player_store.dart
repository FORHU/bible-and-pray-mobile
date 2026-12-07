import 'package:flutter/foundation.dart';

import 'playback.dart';

class NowPlaying {
  const NowPlaying({
    required this.item,
    required this.index,
    required this.count,
  });

  final PlaybackItem item;
  final int index;
  final int count;
}

/// What is playing right now, for the now-playing bar and the highlighted row.
class PlayerStore extends ChangeNotifier {
  PlayerStore(this._engine);

  final PlaybackEngine _engine;
  NowPlaying? _current;
  String? _loadingKey;
  String? _errorKey;
  bool _paused = false;

  /// Bumped on every new queue or stop, so a replaced queue stops advancing.
  int _token = 0;

  NowPlaying? get current => _current;

  bool isPlaying(String key) =>
      _current?.item.key == key &&
      _loadingKey != key &&
      _errorKey != key &&
      !_paused;
  bool isPaused(String key) => _current?.item.key == key && _paused;
  bool isLoading(String key) => _loadingKey == key;
  bool hasError(String key) => _errorKey == key;

  Future<void> play(PlaybackItem item) => playQueue([item]);

  /// Suspends the current item where it is. A no-op when nothing is playing or already paused.
  void pause() {
    if (_current == null ||
        _loadingKey != null ||
        _errorKey != null ||
        _paused) {
      return;
    }
    _paused = true;
    _engine.pause();
    notifyListeners();
  }

  /// Continues a paused item from where [pause] left it. A no-op when nothing is paused.
  void resume() {
    if (!_paused) return;
    _paused = false;
    _engine.resume();
    notifyListeners();
  }

  /// Plays [items] in order, replacing anything already playing.
  Future<void> playQueue(List<PlaybackItem> items) async {
    final token = ++_token;
    _engine.stop();
    _errorKey = null;
    _paused = false;
    for (var i = 0; i < items.length; i++) {
      if (token != _token) return;
      final item = items[i];
      _current = NowPlaying(item: item, index: i, count: items.length);
      _loadingKey = item.key;
      notifyListeners();
      try {
        await _engine.play(
          item,
          onStarted: () {
            if (token != _token || _loadingKey != item.key) return;
            _loadingKey = null;
            item.onStarted?.call();
            notifyListeners();
          },
        );
      } catch (_) {
        if (token == _token) {
          _loadingKey = null;
          _errorKey = item.key;
          notifyListeners();
        }
        return;
      }
    }
    if (token == _token) {
      _current = null;
      _loadingKey = null;
      _errorKey = null;
      notifyListeners();
    }
  }

  void stop() {
    _token++;
    _engine.stop();
    if (_current != null ||
        _loadingKey != null ||
        _errorKey != null ||
        _paused) {
      _current = null;
      _loadingKey = null;
      _errorKey = null;
      _paused = false;
      notifyListeners();
    }
  }
}
