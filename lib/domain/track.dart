class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    this.audioUrl,
    this.artworkUrl,
    this.explicit = false,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final Uri? audioUrl;
  final Uri? artworkUrl;
  final bool explicit;

  String get durationLabel {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
