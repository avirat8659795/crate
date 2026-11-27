import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:crate/domain/playlist.dart';
import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';

class VercelSpotifyMetadataSource implements MetadataSource {
  VercelSpotifyMetadataSource({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? const String.fromEnvironment('CRATE_API_BASE');

  static const _timeout = Duration(seconds: 15);
  static const _errorMessages = <String, String>{
    'SPOTIFY_NOT_CONFIGURED':
        'Add SPOTIFY_CLIENT_ID and SPOTIFY_CLIENT_SECRET to Vercel.',
    'SPOTIFY_TOKEN_FAILED': 'Spotify token request failed.',
    'INVALID_PLAYLIST_LINK': 'Paste a valid public Spotify playlist link.',
  };

  final http.Client _client;
  final String _baseUrl;

  @override
  String get name => 'Spotify API';

  @override
  Future<Playlist> fetchPlaylist(String input) async {
    final response = await _get(_endpoint(input));

    Map<String, dynamic> payload;
    try {
      payload = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const SourceException('Spotify returned an unexpected response.');
    }

    if (response.statusCode != 200) {
      final code = payload['code'] as String?;
      throw SourceException(
        code == null
            ? 'Unable to load this playlist. Try again.'
            : _errorMessages[code] ??
                'Unable to load this playlist. Try again.',
      );
    }

    try {
      return _parsePlaylist(payload);
    } catch (_) {
      throw const SourceException('Spotify returned an unexpected response.');
    }
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri).timeout(_timeout);
    } catch (_) {
      throw const SourceException('Unable to reach Spotify. Try again.');
    }
  }

  Uri _endpoint(String input) {
    final base = _baseUrl.trim().isEmpty ? Uri.base : Uri.parse(_baseUrl);
    if (base.scheme != 'https' && base.scheme != 'http') {
      throw const SourceException(
          'Set CRATE_API_BASE to your deployed Crate URL.');
    }
    return base.resolve(
      'api/spotify-playlist?url=${Uri.encodeQueryComponent(input)}',
    );
  }

  Playlist _parsePlaylist(Map<String, dynamic> payload) {
    final rawTracks = payload['tracks'] as List<dynamic>? ?? <dynamic>[];
    final tracks = rawTracks.map<Track>((value) {
      final item = value as Map<String, dynamic>;
      final durationMs = item['durationMs'];
      return Track(
        id: item['id'] as String? ?? '',
        title: item['title'] as String? ?? 'Untitled track',
        artist: item['artist'] as String? ?? 'Unknown artist',
        album: item['album'] as String? ?? 'Unknown album',
        duration:
            Duration(milliseconds: durationMs is num ? durationMs.toInt() : 0),
        explicit: item['explicit'] == true,
        artworkUrl: Uri.tryParse(item['artworkUrl'] as String? ?? ''),
      );
    }).toList();

    return Playlist(
      id: payload['id'] as String? ?? '',
      title: payload['title'] as String? ?? 'Playlist',
      description: payload['description'] as String? ?? '',
      artworkUrl: Uri.tryParse(payload['artworkUrl'] as String? ?? ''),
      tracks: tracks,
    );
  }
}
