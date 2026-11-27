import 'package:flutter_test/flutter_test.dart';

import 'package:crate/data/demo_metadata_source.dart';
import 'package:crate/domain/matcher.dart';
import 'package:crate/domain/playlist.dart';
import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';
import 'package:crate/state/crate_controller.dart';

Track _track(String id, String title, String artist) {
  return Track(
    id: id,
    title: title,
    artist: artist,
    album: 'Album',
    duration: const Duration(seconds: 200),
  );
}

class _FakeMetadataSource implements MetadataSource {
  @override
  String get name => 'Fake Metadata';

  @override
  Future<Playlist> fetchPlaylist(String input) async {
    return Playlist(
      id: 'p1',
      title: 'Fake Playlist',
      description: 'Test fixture',
      tracks: [
        _track('1', 'Blinding Lights', 'The Weeknd'),
        _track('2', 'Starboy', 'The Weeknd'),
        _track('3', 'Midnight City', 'M83'),
      ],
    );
  }
}

class _DelayedMetadataSource implements MetadataSource {
  _DelayedMetadataSource({required this.delay});

  final Duration delay;

  @override
  String get name => 'Delayed Metadata';

  @override
  Future<Playlist> fetchPlaylist(String input) async {
    await Future<void>.delayed(delay);
    return Playlist(
      id: input,
      title: 'Playlist $input',
      description: 'Fixture',
      tracks: [_track('1', 'Blinding Lights', 'The Weeknd')],
    );
  }
}

class _FakeAudioSource implements AudioSource {
  @override
  String get name => 'Fake Audio';

  @override
  Future<TrackAudio> resolve(Track track) async {
    return TrackAudio(Uri.parse('https://example.com/${track.id}.mp3'));
  }
}

class _FakeMatcher implements TrackMatcher {
  @override
  MatchResult? bestMatch(Track target, List<Track> candidates) => null;
}

void main() {
  late CrateController controller;

  setUp(() {
    controller = CrateController(
      metadataSource: _FakeMetadataSource(),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
  });

  test('browse loads a playlist without auto-playing', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    expect(controller.activePlaylist?.id, 'p1');
    expect(controller.queue.length, 3);
    expect(controller.currentTrack?.id, '1');
    expect(controller.isPlaying, isFalse);
  });

  test('next advances and wraps around the queue', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    controller.next();
    expect(controller.currentTrack?.id, '2');

    controller.next();
    controller.next();
    expect(controller.currentTrack?.id, '1');
  });

  test('previous wraps from the first track to the last', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    controller.previous();

    expect(controller.currentTrack?.id, '3');
  });

  test('togglePlay flips the playing state', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    expect(controller.isPlaying, isFalse);

    controller.togglePlay();
    expect(controller.isPlaying, isTrue);
  });

  test('searchTracks filters by title or artist case-insensitively', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    final results = controller.searchTracks('weeknd');

    expect(results.map((t) => t.id), ['1', '2']);
  });

  test('saveActivePlaylist adds the active playlist only once', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');

    expect(controller.saveActivePlaylist(), isTrue);
    expect(controller.saveActivePlaylist(), isFalse);

    expect(controller.savedPlaylists.length, 1);
  });

  test('starting a track clears a previous playback error', () async {
    await controller.browse('https://open.spotify.com/playlist/abc');
    controller.reportPlaybackError('bad track');

    controller.playTrack(1);

    expect(controller.errorMessage, isNull);
  });

  test('togglePlay is a no-op with an empty queue', () {
    controller.togglePlay();

    expect(controller.isPlaying, isFalse);
    expect(controller.currentTrack, isNull);
  });

  test('a stale browse result cannot overwrite the newest playlist', () async {
    final slow = CrateController(
      metadataSource: _DelayedMetadataSource(
        delay: const Duration(milliseconds: 40),
      ),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
    addTearDown(slow.dispose);

    final first = slow.browse('first');
    final second = slow.browse('second');
    await Future.wait([first, second]);

    expect(slow.activePlaylist?.id, 'second');
  });

  test('opening a saved playlist invalidates a pending browse', () async {
    final slow = CrateController(
      metadataSource: _DelayedMetadataSource(
        delay: const Duration(milliseconds: 40),
      ),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
    addTearDown(slow.dispose);

    final pending = slow.browse('stale');
    final saved = Playlist(
      id: 'saved',
      title: 'Saved Crate',
      description: 'Fixture',
      tracks: [_track('1', 'Blinding Lights', 'The Weeknd')],
    );
    slow.openPlaylist(saved);
    await pending;

    expect(slow.activePlaylist?.id, 'saved');
    expect(slow.isLoading, isFalse);
  });

  test('shows actionable validation errors for invalid playlist links',
      () async {
    final validating = CrateController(
      metadataSource: DemoMetadataSource(),
      audioSource: _FakeAudioSource(),
      matcher: _FakeMatcher(),
    );
    addTearDown(validating.dispose);

    await validating.browse('not-a-url');

    expect(
        validating.errorMessage, 'Paste a valid public Spotify playlist link.');
  });
}
