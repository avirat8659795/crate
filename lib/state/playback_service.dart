import 'dart:async';

import 'package:crate/domain/source.dart';
import 'package:crate/state/audio_player_port.dart';
import 'package:crate/state/crate_controller.dart';

class PlaybackService {
  PlaybackService(
    this._controller, {
    AudioPlayerPort? player,
  })  : _player = player ?? AudioPlayersPort(),
        _ownsPlayer = player == null {
    _controller.addListener(_onControllerChanged);
    _completionSubscription = _player.onComplete.listen(_onComplete);
    _errorSubscription = _player.onError.listen(
      (_) => _reportError('Unable to play this track.'),
    );
    _positionSubscription = _player.onPositionChanged.listen(_onPosition);
    _durationSubscription = _player.onDurationChanged.listen(_onDuration);
  }

  final CrateController _controller;
  final AudioPlayerPort _player;
  final bool _ownsPlayer;
  String? _loadedTrackId;
  int _loadGeneration = 0;
  StreamSubscription<void>? _completionSubscription;
  StreamSubscription<String>? _errorSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _disposed = false;
  bool _suppressControllerEvent = false;

  void _onControllerChanged() {
    if (_disposed || _suppressControllerEvent) {
      return;
    }

    final track = _controller.currentTrack;
    if (track == null) {
      _loadGeneration++;
      _loadedTrackId = null;
      _resetPlaybackState();
      unawaited(_player.stop());
      return;
    }

    if (_loadedTrackId != track.id) {
      unawaited(_loadTrack(track.id));
      return;
    }

    if (_controller.isPlaying) {
      unawaited(_player.resume());
    } else {
      unawaited(_player.pause());
    }
  }

  Future<void> _loadTrack(String trackId) async {
    final generation = ++_loadGeneration;
    _loadedTrackId = null;
    _resetPlaybackState();

    await _player.stop();
    if (_isStale(generation, trackId)) {
      return;
    }

    try {
      final audio = await _controller.resolveCurrentAudio();
      if (_isStale(generation, trackId) || audio == null) {
        return;
      }

      final scheme = audio.url.scheme.toLowerCase();
      if (scheme != 'https' && scheme != 'http') {
        _reportError('Unable to play this track.');
        return;
      }

      if (!_controller.isPlaying) {
        return;
      }

      await _player.play(audio.url.toString());
      if (!_isStale(generation, trackId)) {
        _loadedTrackId = trackId;
      }
    } on SourceException catch (error) {
      if (!_isStale(generation, trackId)) {
        _reportError(error.message);
      }
    } catch (_) {
      if (!_isStale(generation, trackId)) {
        _reportError('Unable to play this track.');
      }
    }
  }

  bool _isStale(int generation, String trackId) {
    return _disposed ||
        generation != _loadGeneration ||
        _controller.currentTrack?.id != trackId;
  }

  void _resetPlaybackState() {
    _position = Duration.zero;
    _duration = Duration.zero;
    _controller.resetProgress();
  }

  void _onComplete(void _) {
    if (_disposed || !_controller.isPlaying || _loadedTrackId == null) {
      return;
    }
    _loadGeneration++;
    _loadedTrackId = null;
    _controller.next();
  }

  void _onPosition(Duration position) {
    if (_loadedTrackId == null) {
      return;
    }
    _position = position;
    _publishProgress();
  }

  void _onDuration(Duration duration) {
    if (_loadedTrackId == null) {
      return;
    }
    _duration = duration;
    _publishProgress();
  }

  void _publishProgress() {
    if (!_disposed) {
      _controller.updateProgress(_position, _duration);
    }
  }

  void _reportError(String message) {
    if (_disposed) {
      return;
    }
    _loadGeneration++;
    _loadedTrackId = null;
    unawaited(_player.stop());
    _suppressControllerEvent = true;
    _controller.reportPlaybackError(message);
    _suppressControllerEvent = false;
  }

  Future<void> dispose() async {
    _disposed = true;
    _controller.removeListener(_onControllerChanged);
    await _completionSubscription?.cancel();
    await _errorSubscription?.cancel();
    await _positionSubscription?.cancel();
    await _durationSubscription?.cancel();
    await _player.stop();
    if (_ownsPlayer) {
      await _player.dispose();
    }
  }
}
