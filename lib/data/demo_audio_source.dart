import 'package:crate/domain/source.dart';
import 'package:crate/domain/track.dart';

class DemoAudioSource extends AudioSource {
  @override
  String get name => 'Demo stream';

  @override
  Future<TrackAudio> resolve(Track track) async {
    final audioUrl = track.audioUrl;
    if (audioUrl == null) {
      throw const SourceException('This track has no playable audio URL.');
    }
    return TrackAudio(audioUrl);
  }
}
