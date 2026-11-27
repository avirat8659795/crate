class SpotifyPlaylistUrl {
  static final _playlistId = RegExp(r'^[A-Za-z0-9]{22}$');
  static final _shortId = RegExp(r'^[A-Za-z0-9]{4,12}$');
  static final _locale = RegExp(r'^[a-z]{2,5}(?:[-_][A-Za-z]{2,4})?$');

  static String? parseId(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return null;
    }

    final host = uri.host.toLowerCase();
    final segments =
        uri.pathSegments.where((segment) => segment.isNotEmpty).toList();

    if (host == 'open.spotify.com') {
      final playlistIndex = segments.indexOf('playlist');
      if (playlistIndex < 0 ||
          playlistIndex > 1 ||
          playlistIndex + 1 >= segments.length) {
        return null;
      }
      if (playlistIndex == 1 && !_locale.hasMatch(segments.first)) {
        return null;
      }
      if (segments.length != playlistIndex + 2) {
        return null;
      }
      final id = segments[playlistIndex + 1];
      return _playlistId.hasMatch(id) ? id : null;
    }

    if (host == 'spotify.link') {
      if (segments.length != 1) {
        return null;
      }
      final id = segments.first;
      return _shortId.hasMatch(id) ? id : null;
    }

    return null;
  }

  static bool isValid(String input) => parseId(input) != null;
}
