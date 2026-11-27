import 'package:flutter_test/flutter_test.dart';

import 'package:crate/data/scored_track_matcher.dart';
import 'package:crate/domain/matcher.dart';
import 'package:crate/domain/track.dart';

Track _track({
  required String id,
  required String title,
  required String artist,
  required int seconds,
}) {
  return Track(
    id: id,
    title: title,
    artist: artist,
    album: 'Album',
    duration: Duration(seconds: seconds),
  );
}

void main() {
  late TrackMatcher matcher;

  setUp(() {
    matcher = const ScoredTrackMatcher();
  });

  group('ScoredTrackMatcher.bestMatch', () {
    test('selects the candidate with matching title, artist, and duration', () {
      final target = _track(
        id: 'spotify-1',
        title: 'Blinding Lights',
        artist: 'The Weeknd',
        seconds: 200,
      );
      final candidates = [
        _track(
            id: 'a',
            title: 'Blinding Lights (Official Video)',
            artist: 'Weeknd, The',
            seconds: 201),
        _track(id: 'b', title: 'Starboy', artist: 'The Weeknd', seconds: 230),
        _track(
            id: 'c',
            title: 'Blinding Lights',
            artist: 'Some Other Artist',
            seconds: 200),
      ];

      final result = matcher.bestMatch(target, candidates);

      expect(result?.candidate.id, 'a');
      expect(result?.score, greaterThan(0.7));
    });

    test('normalizes case, punctuation, and featured artists', () {
      final target = _track(
          id: 't', title: 'Instant Crush', artist: 'Daft Punk', seconds: 337);
      final candidates = [
        _track(
            id: 'x',
            title: 'instant crush!',
            artist: 'Daft Punk feat. Julian Casablancas',
            seconds: 340),
      ];

      final result = matcher.bestMatch(target, candidates);

      expect(result?.candidate.id, 'x');
    });

    test('returns null when no candidate clears the confidence threshold', () {
      final target = _track(
          id: 't', title: 'Unknown Song', artist: 'Nobody', seconds: 180);
      final candidates = [
        _track(
            id: 'x',
            title: 'Completely Different',
            artist: 'Someone Else',
            seconds: 420),
      ];

      expect(matcher.bestMatch(target, candidates), isNull);
    });
  });
}
