import 'playlist.dart';
import 'track.dart';

abstract class MetadataSource {
  String get name;

  Future<Playlist> fetchPlaylist(String input);
}

class TrackAudio {
  const TrackAudio(this.url, {this.headers = const <String, String>{}});

  final Uri url;
  final Map<String, String> headers;
}

abstract class AudioSource {
  String get name;

  Future<TrackAudio> resolve(Track track);
}

class SourceException implements Exception {
  const SourceException(this.message);

  final String message;

  @override
  String toString() => message;
}
