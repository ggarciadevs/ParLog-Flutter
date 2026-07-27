import 'package:flutter/material.dart';
import 'package:flutter_parlog/models/round.dart';
import 'package:flutter_parlog/models/hole_score.dart';
import 'package:flutter_parlog/services/database_service.dart';

class RoundsProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<Round> rounds = [];
  List<HoleScore> allHoleScores = [];
  bool isLoading = false;

  Future<void> loadRounds([dynamic userId]) async {
    isLoading = true;
    notifyListeners();
    try {
      rounds = await _db.getRounds();
      allHoleScores = [];
      for (final r in rounds) {
        if (r.holeScores != null) {
          allHoleScores.addAll(r.holeScores!);
        }
      }
    } catch (e) {
      debugPrint('Error loading rounds from Hive: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveRound({
    required String courseName,
    required int totalPar,
    required int totalScore,
    required double courseRating,
    required int slopeRating,
    required DateTime playedAt,
    required List<HoleScore> holeScores,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      // Create the round object (without id — the DB will assign a string key)
      final round = Round(
        courseName: courseName,
        totalPar: totalPar,
        totalScore: totalScore,
        courseRating: courseRating,
        slopeRating: slopeRating,
        playedAt: playedAt,
        createdAt: DateTime.now(),
        holeScores: holeScores,
      );

      final savedId = await _db.insertRound(round);

      // Re-read from Hive to get the assigned id embedded
      final savedRound = Round(
        id: savedId,
        courseName: courseName,
        totalPar: totalPar,
        totalScore: totalScore,
        courseRating: courseRating,
        slopeRating: slopeRating,
        playedAt: playedAt,
        createdAt: DateTime.now(),
        holeScores: holeScores,
      );

      rounds.insert(0, savedRound);
      allHoleScores.addAll(holeScores);
    } catch (e) {
      debugPrint('Error saving round to Hive: $e');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<List<HoleScore>> getHoleScoresForRound(String roundId) async {
    try {
      // First check in-memory
      final round = rounds.where((r) => r.id == roundId).firstOrNull;
      if (round?.holeScores != null && round!.holeScores!.isNotEmpty) {
        return round.holeScores!;
      }
      // Fallback to Hive
      return await _db.getHoleScoresForRound(roundId);
    } catch (e) {
      debugPrint('Error fetching hole scores: $e');
      return [];
    }
  }

  Future<void> deleteRound(String roundId) async {
    isLoading = true;
    notifyListeners();
    try {
      await _db.deleteRound(roundId);
      rounds.removeWhere((r) => r.id == roundId);
      allHoleScores.removeWhere((hs) => hs.roundId == roundId);
    } catch (e) {
      debugPrint('Error deleting round: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
