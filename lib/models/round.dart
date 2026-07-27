import 'package:flutter_parlog/models/hole_score.dart';

class Round {
  final String? id;
  final String courseName;
  final int totalPar;
  final int totalScore;
  final double courseRating;
  final int slopeRating;
  final DateTime playedAt;
  final DateTime? createdAt;
  final List<HoleScore>? holeScores;

  Round({
    this.id,
    required this.courseName,
    required this.totalPar,
    required this.totalScore,
    required this.courseRating,
    required this.slopeRating,
    required this.playedAt,
    this.createdAt,
    this.holeScores,
  });

  int get relativeToPar => totalScore - totalPar;

  String get relativeToParString {
    final diff = relativeToPar;
    if (diff == 0) return 'E';
    if (diff > 0) return '+$diff';
    return '$diff';
  }

  factory Round.fromMap(Map<dynamic, dynamic> map) {
    List<HoleScore> parsedScores = [];
    final rawScores = map['hole_scores'];
    if (rawScores is List) {
      for (final s in rawScores) {
        if (s is Map) {
          parsedScores.add(HoleScore.fromMap(Map<dynamic, dynamic>.from(s)));
        }
      }
    }

    return Round(
      id: map['id']?.toString(),
      courseName: map['course_name'] as String,
      totalPar: (map['total_par'] as num).toInt(),
      totalScore: (map['total_score'] as num).toInt(),
      courseRating: (map['course_rating'] as num).toDouble(),
      slopeRating: (map['slope_rating'] as num).toInt(),
      playedAt: DateTime.parse(map['played_at'] as String),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      holeScores: parsedScores,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_name': courseName,
      'total_par': totalPar,
      'total_score': totalScore,
      'course_rating': courseRating,
      'slope_rating': slopeRating,
      'played_at': playedAt.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (holeScores != null)
        'hole_scores': holeScores!.map((s) => s.toMap()).toList(),
    };
  }
}
