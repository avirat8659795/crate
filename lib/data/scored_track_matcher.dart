import 'package:crate/domain/matcher.dart';
import 'package:crate/domain/track.dart';

class ScoredTrackMatcher extends TrackMatcher {
  const ScoredTrackMatcher({this.threshold = 0.62});

  final double threshold;

  @override
  MatchResult? bestMatch(Track target, List<Track> candidates) {
    if (candidates.isEmpty) {
      return null;
    }

    MatchResult? best;
    for (final candidate in candidates) {
      final score = _score(target, candidate);
      if (best == null || score > best.score) {
        best = MatchResult(candidate: candidate, score: score);
      }
    }

    if (best == null || best.score < threshold) {
      return null;
    }
    return best;
  }

  double _score(Track target, Track candidate) {
    final titleScore =
        _similarity(_normalize(target.title), _normalize(candidate.title));
    final artistScore =
        _similarity(_normalize(target.artist), _normalize(candidate.artist));
    final difference = (target.duration - candidate.duration).inSeconds.abs();
    final durationScore = 1.0 - (difference / 30.0).clamp(0.0, 1.0);
    return (titleScore * 0.55) + (artistScore * 0.30) + (durationScore * 0.15);
  }

  double _similarity(String a, String b) {
    if (a.isEmpty && b.isEmpty) {
      return 1.0;
    }
    final aTokens = a.split(' ').where((token) => token.isNotEmpty).toSet();
    final bTokens = b.split(' ').where((token) => token.isNotEmpty).toSet();
    if (aTokens.isEmpty || bTokens.isEmpty) {
      return 0.0;
    }
    final intersection = aTokens.intersection(bTokens).length;
    final union = aTokens.union(bTokens).length;
    return intersection / union;
  }

  String _normalize(String value) {
    var normalized = value.toLowerCase();
    normalized = normalized.replaceAll(RegExp(r'\(.*?\)|\[.*?\]'), ' ');
    normalized =
        normalized.replaceAll(RegExp(r'\b(feat|ft|featuring)\b.*'), ' ');
    normalized = normalized.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    return normalized.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
