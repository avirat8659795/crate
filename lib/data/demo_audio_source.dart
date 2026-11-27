import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';

class DemoAudioSource extends AudioSource {
  @override
  String get name => 'Demo stream';

  @override
  Future<TrackAudio> resolve(Track track) async {
    final audioUrl = track.audioUrl;
    if (audioUrl == null) {
      throw const SourceException(
        'Playable audio is not configured for Spotify tracks. Use the demo crate or add an audio adapter.',
      );
    }
    return TrackAudio(audioUrl);
  }
}
