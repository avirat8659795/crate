import 'track.dart';

class Playlist {
  Playlist({
    required this.id,
    required this.title,
    required this.description,
    required List<Track> tracks,
    this.artworkUrl,
  }) : tracks = List<Track>.unmodifiable(tracks);

  final String id;
  final String title;
  final String description;
  final List<Track> tracks;
  final Uri? artworkUrl;

  Duration get totalDuration => tracks.fold(
        Duration.zero,
        (total, track) => total + track.duration,
      );

  String get durationLabel {
    final minutes = totalDuration.inMinutes;
    return '$minutes min';
  }
}
