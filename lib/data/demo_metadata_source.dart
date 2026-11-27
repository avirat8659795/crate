import 'package:crate/domain/playlist.dart';
import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';

import 'spotify_playlist_url.dart';

class DemoMetadataSource extends MetadataSource {
  @override
  String get name => 'Demo library';

  Playlist demoPlaylist([String id = 'demo']) {
    return Playlist(
      id: id,
      title: 'Today’s Top Hits',
      description: 'Demo playlist loaded for Spotify ID $id',
      artworkUrl:
          Uri.parse('https://picsum.photos/seed/crate-playlist/600/600'),
      tracks: [
        Track(
          id: 'demo-1',
          title: 'Blinding Lights',
          artist: 'The Weeknd',
          album: 'After Hours',
          duration: const Duration(seconds: 200),
          audioUrl: Uri.parse(
              'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3'),
          artworkUrl: Uri.parse('https://picsum.photos/seed/blinding/300/300'),
        ),
        Track(
          id: 'demo-2',
          title: 'Instant Crush',
          artist: 'Daft Punk, Julian Casablancas',
          album: 'Random Access Memories',
          duration: const Duration(seconds: 337),
          audioUrl: Uri.parse(
              'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3'),
          artworkUrl: Uri.parse('https://picsum.photos/seed/instant/300/300'),
          explicit: true,
        ),
        Track(
          id: 'demo-3',
          title: 'Starboy',
          artist: 'The Weeknd, Daft Punk',
          album: 'Starboy',
          duration: const Duration(seconds: 230),
          audioUrl: Uri.parse(
              'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3'),
          artworkUrl: Uri.parse('https://picsum.photos/seed/starboy/300/300'),
        ),
        Track(
          id: 'demo-4',
          title: 'Midnight City',
          artist: 'M83',
          album: 'Hurry Up, We’re Dreaming',
          duration: const Duration(seconds: 243),
          audioUrl: Uri.parse(
              'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3'),
          artworkUrl: Uri.parse('https://picsum.photos/seed/midnight/300/300'),
        ),
      ],
    );
  }

  @override
  Future<Playlist> fetchPlaylist(String input) async {
    final id = SpotifyPlaylistUrl.parseId(input);
    if (id == null) {
      throw const SourceException(
          'Paste a valid public Spotify playlist link.');
    }
    return demoPlaylist(id);
  }
}
