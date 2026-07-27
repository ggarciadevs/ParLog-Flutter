import 'dart:math';
import 'package:flutter_parlog/models/round.dart';
import 'package:flutter_parlog/models/hole_score.dart';

class AnalyticsService {
  AnalyticsService._();

  static double? calculateHandicap(List<Round> rounds) {
    if (rounds.isEmpty) return null;

    final recent = rounds.length > 20 ? rounds.sublist(0, 20) : rounds;

    final differentials = recent.map((r) {
      return ((r.totalScore - r.courseRating) * 113) / r.slopeRating;
    }).toList();

    differentials.sort();

    final take = min(8, max(1, differentials.length ~/ 2));
    final best = differentials.take(take);
    final avg = best.reduce((a, b) => a + b) / take;
    final handicap = avg * 0.96;

    return (handicap * 10).round() / 10.0;
  }

  static Round? getBestRound(List<Round> rounds) {
    if (rounds.isEmpty) return null;
    return rounds.reduce((a, b) =>
        a.relativeToPar <= b.relativeToPar ? a : b);
  }

  static ({double avg, int count})? getAverageByPar(
      List<HoleScore> scores, int par) {
    final matching = scores.where((s) => s.par == par).toList();
    if (matching.isEmpty) return null;

    final total = matching.fold<int>(0, (sum, s) => sum + s.score);
    return (avg: total / matching.length, count: matching.length);
  }
}
