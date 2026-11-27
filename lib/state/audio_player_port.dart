import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

abstract class AudioPlayerPort {
  Future<void> play(String url);
  Future<void> resume();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Stream<void> get onComplete;
  Stream<String> get onError;
  Stream<Duration> get onPositionChanged;
  Stream<Duration> get onDurationChanged;
  Future<void> dispose();
}

class AudioPlayersPort implements AudioPlayerPort {
  AudioPlayersPort() {
    _eventSubscription = _player.eventStream.listen(
      _handleEvent,
      onError: (Object error) => _errors.add('Playback error'),
    );
  }

  final AudioPlayer _player = AudioPlayer();
  final StreamController<String> _errors = StreamController<String>.broadcast();
  StreamSubscription<AudioEvent>? _eventSubscription;

  @override
  Future<void> play(String url) => _player.play(UrlSource(url));

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Stream<String> get onError => _errors.stream;

  @override
  Stream<Duration> get onPositionChanged => _player.onPositionChanged;

  @override
  Stream<Duration> get onDurationChanged => _player.onDurationChanged;

  @override
  Future<void> dispose() async {
    await _eventSubscription?.cancel();
    await _errors.close();
    await _player.dispose();
  }

  void _handleEvent(AudioEvent event) {
    if (event.eventType != AudioEventType.log) {
      return;
    }
    final message = event.logMessage?.toLowerCase() ?? '';
    if (message.contains('error') || message.contains('failed')) {
      _errors.add('Playback error');
    }
  }
}
