class HoleScore {
  final String? id;
  final String? roundId;
  final int holeNumber;
  final int par;
  final int yards;
  final int score;

  HoleScore({
    this.id,
    this.roundId,
    required this.holeNumber,
    required this.par,
    required this.yards,
    required this.score,
  });

  factory HoleScore.fromMap(Map<dynamic, dynamic> map) {
    return HoleScore(
      id: map['id']?.toString(),
      roundId: map['round_id']?.toString(),
      holeNumber: (map['hole_number'] as num).toInt(),
      par: (map['par'] as num).toInt(),
      yards: (map['yards'] as num).toInt(),
      score: (map['score'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (roundId != null) 'round_id': roundId,
      'hole_number': holeNumber,
      'par': par,
      'yards': yards,
      'score': score,
    };
  }
}
