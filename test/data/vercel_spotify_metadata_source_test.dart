import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:crate/data/vercel_spotify_metadata_source.dart';
import 'package:crate/domain/source.dart';

void main() {
  const input = 'https://open.spotify.com/playlist/abc123';

  test('maps a Vercel Spotify response into a playlist', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'crate.example');
      expect(request.url.path, '/api/spotify-playlist');
      expect(request.url.queryParameters['url'], input);
      return http.Response(
        jsonEncode({
          'id': 'abc123',
          'title': 'Real Hits',
          'description': 'Fixture playlist',
          'artworkUrl': 'https://i.scdn.co/image/abc',
          'tracks': [
            {
              'id': 'track-1',
              'title': 'Sky',
              'artist': 'Artist',
              'album': 'Album',
              'durationMs': 200000,
              'explicit': true,
              'artworkUrl': 'https://i.scdn.co/image/track',
            },
          ],
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final source = VercelSpotifyMetadataSource(
      client: client,
      baseUrl: 'https://crate.example',
    );

    final playlist = await source.fetchPlaylist(input);

    expect(source.name, 'Spotify API');
    expect(playlist.id, 'abc123');
    expect(playlist.title, 'Real Hits');
    expect(playlist.description, 'Fixture playlist');
    expect(playlist.artworkUrl, Uri.parse('https://i.scdn.co/image/abc'));
    expect(playlist.tracks.single.id, 'track-1');
    expect(playlist.tracks.single.title, 'Sky');
    expect(playlist.tracks.single.artist, 'Artist');
    expect(playlist.tracks.single.album, 'Album');
    expect(
        playlist.tracks.single.duration, const Duration(milliseconds: 200000));
    expect(playlist.tracks.single.explicit, isTrue);
  });

  test('surfaces a clear error when Vercel credentials are missing', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'code': 'SPOTIFY_NOT_CONFIGURED',
          'message':
              'Add SPOTIFY_CLIENT_ID and SPOTIFY_CLIENT_SECRET to Vercel.',
        }),
        503,
        headers: {'content-type': 'application/json'},
      );
    });

    final source = VercelSpotifyMetadataSource(
      client: client,
      baseUrl: 'https://crate.example',
    );

    await expectLater(
      source.fetchPlaylist(input),
      throwsA(
        isA<SourceException>().having(
          (error) => error.message,
          'message',
          'Add SPOTIFY_CLIENT_ID and SPOTIFY_CLIENT_SECRET to Vercel.',
        ),
      ),
    );
  });

  test('rejects a non-http API base with a clear configuration error',
      () async {
    final source = VercelSpotifyMetadataSource(
      client: MockClient((_) async => http.Response('{}', 200)),
      baseUrl: 'file:///tmp',
    );

    await expectLater(
      source.fetchPlaylist(input),
      throwsA(
        isA<SourceException>().having(
          (error) => error.message,
          'message',
          'Set CRATE_API_BASE to your deployed Crate URL.',
        ),
      ),
    );
  });

  test('surfaces Spotify upstream errors without exposing internals', () async {
    final client = MockClient((_) async {
      return http.Response(
        jsonEncode({
          'code': 'SPOTIFY_TOKEN_FAILED',
          'message': 'Spotify token request failed.',
        }),
        401,
        headers: {'content-type': 'application/json'},
      );
    });

    final source = VercelSpotifyMetadataSource(
      client: client,
      baseUrl: 'https://crate.example',
    );

    await expectLater(
      source.fetchPlaylist(input),
      throwsA(
        isA<SourceException>().having(
          (error) => error.message,
          'message',
          'Spotify token request failed.',
        ),
      ),
    );
  });
}
