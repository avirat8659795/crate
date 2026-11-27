import 'package:flutter_test/flutter_test.dart';

import 'package:crate/data/spotify_playlist_url.dart';

void main() {
  group('SpotifyPlaylistUrl.parseId', () {
    test('extracts id from a standard open.spotify.com playlist URL', () {
      const input = 'https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M';

      expect(SpotifyPlaylistUrl.parseId(input), '37i9dQZF1DXcBWIGoYBM5M');
    });

    test('extracts code from a spotify.link short URL with query params', () {
      const input = 'https://spotify.link/AbC123?si=xyz';

      expect(SpotifyPlaylistUrl.parseId(input), 'AbC123');
    });

    test('rejects track URLs', () {
      const input = 'https://open.spotify.com/track/4uLU6hMCjMI75M1A2tKUQC';

      expect(SpotifyPlaylistUrl.parseId(input), isNull);
    });

    test('rejects unrelated URLs and empty input', () {
      expect(SpotifyPlaylistUrl.parseId('https://example.com/playlist/123'),
          isNull);
      expect(SpotifyPlaylistUrl.parseId(''), isNull);
    });

    test('rejects insecure URLs and extra path segments', () {
      expect(
        SpotifyPlaylistUrl.parseId(
            'http://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M'),
        isNull,
      );
      expect(
        SpotifyPlaylistUrl.parseId(
            'https://open.spotify.com/playlist/37i9dQZF1DXcBWIGoYBM5M/extra'),
        isNull,
      );
    });

    test(
        'accepts locale paths, trailing slashes, uppercase hosts and fragments',
        () {
      const id = '37i9dQZF1DXcBWIGoYBM5M';

      expect(
          SpotifyPlaylistUrl.parseId(
              'https://open.spotify.com/intl-en/playlist/$id/'),
          id);
      expect(
          SpotifyPlaylistUrl.parseId(
              'https://OPEN.SPOTIFY.COM/playlist/$id#info'),
          id);
      expect(
          SpotifyPlaylistUrl.parseId('https://spotify.link/AbC123/'), 'AbC123');
    });
  });
}
