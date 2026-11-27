import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:crate/domain/matcher.dart';
import 'package:crate/domain/playlist.dart';
import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';
import 'package:crate/state/audio_player_port.dart';
import 'package:crate/state/crate_controller.dart';
import 'package:crate/state/playback_service.dart';

Future<void> _flush() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

Track _track(String id) => Track(
      id: id,
      title: 'Track $id',
      artist: 'Artist',
      album: 'Album',
      duration: const Duration(seconds: 100),
    );

class _FakeMetadataSource implements MetadataSource {
  @override
  String get name => 'Fake Metadata';

  @override
  Future<Playlist> fetchPlaylist(String input) async {
    return Playlist(
      id: 'p1',
      title: 'Fake Playlist',
      description: 'Fixture',
      tracks: [_track('1'), _track('2')],
    );
  }
}

class _FakeAudioSource implements AudioSource {
  Completer<void>? gate;
  String scheme = 'https';

  @override
  String get name => 'Fake Audio';

  @override
  Future<TrackAudio> resolve(Track track) async {
    await gate?.future;
    return TrackAudio(Uri.parse('$scheme://example.com/${track.id}.mp3'));
  }
}

class _ThrowingAudioSource implements AudioSource {
  static const message = 'Playable audio is not configured for this track.';

  @override
  String get name => 'Unavailable Audio';

  @override
  Future<TrackAudio> resolve(Track track) async {
    throw const SourceException(message);
  }
}

class _FakeMatcher implements TrackMatcher {
  @override
  MatchResult? bestMatch(Track target, List<Track> candidates) => null;
}

class _FakePlayer implements AudioPlayerPort {
  final played = <String>[];
  final completes = StreamController<void>.broadcast();
  final errors = StreamController<String>.broadcast();
  final positions = StreamController<Duration>.broadcast();
  final durations = StreamController<Duration>.broadcast();
  int resumes = 0;
  int pauses = 0;
  int stops = 0;
  int seeks = 0;
  bool disposed = false;

  @override
  Future<void> play(String url) async => played.add(url);

  @override
  Future<void> resume() async => resumes++;

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> seek(Duration position) async => seeks++;

  @override
  Stream<void> get onComplete => completes.stream;

  @override
  Stream<String> get onError => errors.stream;

  @override
  Stream<Duration> get onPositionChanged => positions.stream;

  @override
  Stream<Duration> get onDurationChanged => durations.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    await completes.close();
    await errors.close();
    await positions.close();
    await durations.close();
  }

  void emitComplete() => completes.add(null);
  void emitError(String message) => errors.add(message);
  void emitPosition(Duration value) => positions.add(value);
  void emitDuration(Duration value) => durations.add(value);
}

void main() {
  late CrateController controller;
  late _FakePlayer player;
  late PlaybackService service;

  setUp(() {
    controller = CrateController(
      metadataSource: _FakeMetadataSource(),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
    player = _FakePlayer();
    service = PlaybackService(controller, player: player);
  });

  tearDown(() async {
    await service.dispose();
    controller.dispose();
  });

  Future<void> startPlayback() async {
    await controller.browse('https://open.spotify.com/playlist/abc');
    await _flush();
    controller.playTrack(0);
    await _flush();
  }

  test('plays the first track only after playback is requested', () async {
    await startPlayback();

    expect(player.played, ['https://example.com/1.mp3']);
  });

  test('retries loading from source after a playback error', () async {
    await startPlayback();
    expect(player.played, hasLength(1));

    final stopsBeforeError = player.stops;
    player.emitError('decode failed');
    await _flush();
    expect(controller.errorMessage, 'Unable to play this track.');
    expect(player.stops, greaterThan(stopsBeforeError));

    controller.togglePlay();
    await _flush();

    expect(player.played, hasLength(2));
    expect(player.resumes, 0);
  });

  test('advances to the next track on completion', () async {
    await startPlayback();

    player.emitComplete();
    await _flush();

    expect(controller.currentTrack?.id, '2');
    expect(player.played.last, 'https://example.com/2.mp3');
    expect(player.seeks, 0);
  });

  test('pauses and resumes without reloading the same track', () async {
    await startPlayback();

    controller.togglePlay();
    await _flush();
    expect(player.pauses, greaterThan(0));

    controller.togglePlay();
    await _flush();
    expect(player.resumes, greaterThan(0));
    expect(player.played, hasLength(1));
  });

  test('publishes real playback progress into the controller', () async {
    await startPlayback();

    player.emitDuration(const Duration(seconds: 100));
    player.emitPosition(const Duration(seconds: 25));
    await _flush();

    expect(controller.progress.value, closeTo(0.25, 0.01));
  });

  test('does not start playback if paused while the source is loading',
      () async {
    final gate = Completer<void>();
    (controller.audioSource as _FakeAudioSource).gate = gate;

    final browseFuture =
        controller.browse('https://open.spotify.com/playlist/abc');
    await _flush();
    controller.playTrack(0);
    await _flush();
    controller.togglePlay();
    gate.complete();
    await browseFuture;
    await _flush();

    expect(player.played, isEmpty);

    controller.togglePlay();
    await _flush();

    expect(player.played, ['https://example.com/1.mp3']);
  });

  test('rapid track changes do not play a stale resolved source', () async {
    final gate = Completer<void>();
    (controller.audioSource as _FakeAudioSource).gate = gate;

    final browseFuture =
        controller.browse('https://open.spotify.com/playlist/abc');
    await _flush();
    controller.playTrack(1);
    gate.complete();
    await browseFuture;
    await _flush();

    expect(player.played, ['https://example.com/2.mp3']);
  });

  test('rejects unsupported audio URL schemes', () async {
    (controller.audioSource as _FakeAudioSource).scheme = 'file';

    await startPlayback();

    expect(player.played, isEmpty);
    expect(controller.errorMessage, 'Unable to play this track.');
  });

  test('surfaces audio source errors without rewriting them', () async {
    final localController = CrateController(
      metadataSource: _FakeMetadataSource(),
      audioSource: _ThrowingAudioSource(),
      matcher: _FakeMatcher(),
    );
    final localPlayer = _FakePlayer();
    final localService = PlaybackService(localController, player: localPlayer);

    await localController.browse('https://open.spotify.com/playlist/abc');
    await _flush();
    localController.playTrack(0);
    await _flush();

    expect(localPlayer.played, isEmpty);
    expect(localController.errorMessage, _ThrowingAudioSource.message);

    await localService.dispose();
    localController.dispose();
  });

  test('does not dispose an injected player', () async {
    final localController = CrateController(
      metadataSource: _FakeMetadataSource(),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
    final localPlayer = _FakePlayer();
    final localService = PlaybackService(localController, player: localPlayer);

    await localService.dispose();

    expect(localPlayer.disposed, isFalse);
    localController.dispose();
  });

  test('ignores completion events while paused', () async {
    await startPlayback();
    controller.togglePlay();
    await _flush();

    player.emitComplete();
    await _flush();

    expect(controller.currentTrack?.id, '1');
    expect(player.played, hasLength(1));
  });

  test('ignores completion events after dispose', () async {
    await startPlayback();
    await service.dispose();

    player.emitComplete();
    await _flush();

    expect(controller.currentTrack?.id, '1');
  });
}
