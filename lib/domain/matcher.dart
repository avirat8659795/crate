import 'track.dart';

abstract class TrackMatcher {
  const TrackMatcher();

  MatchResult? bestMatch(Track target, List<Track> candidates);
}

class MatchResult {
  const MatchResult({required this.candidate, required this.score});

  final Track candidate;
  final double score;
}
