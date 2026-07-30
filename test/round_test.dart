import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_parlog/models/round.dart';
import 'package:flutter_parlog/models/course.dart';

void main() {
  group('Category 1: Formatting', () {
    test('relativeToParString computes even par (E)', () {
      final round = Round(
        courseName: 'Test',
        totalPar: 72,
        totalScore: 72,
        courseRating: 72.0,
        slopeRating: 113,
        playedAt: DateTime.now(),
      );
      expect(round.relativeToParString, 'E');
    });

    test('relativeToParString computes over par (+7)', () {
      final round = Round(
        courseName: 'Test',
        totalPar: 72,
        totalScore: 79,
        courseRating: 72.0,
        slopeRating: 113,
        playedAt: DateTime.now(),
      );
      expect(round.relativeToParString, '+7');
    });

    test('relativeToParString computes under par (-4)', () {
      final round = Round(
        courseName: 'Test',
        totalPar: 72,
        totalScore: 68,
        courseRating: 72.0,
        slopeRating: 113,
        playedAt: DateTime.now(),
      );
      expect(round.relativeToParString, '-4');
    });
  });

  group('Category 2: Serialization & Type Safety', () {
    test('Round.fromMap parses integers as doubles and doubles as integers (MM-01)', () {
      final map = {
        'id': '1',
        'course_name': 'Test Course',
        'total_par': 72.0, // double instead of int
        'total_score': 72.0, // double instead of int
        'course_rating': 72, // int instead of double
        'slope_rating': 113.0, // double instead of int
        'played_at': '2023-10-27T10:00:00Z',
        'hole_scores': [],
      };

      final round = Round.fromMap(map);
      expect(round.totalPar, 72);
      expect(round.totalScore, 72);
      expect(round.courseRating, 72.0);
      expect(round.slopeRating, 113);
    });

    test('Round.fromMap handles null hole_scores gracefully (MM-03)', () {
      final map = {
        'id': '1',
        'course_name': 'Test Course',
        'total_par': 72,
        'total_score': 72,
        'course_rating': 72.0,
        'slope_rating': 113,
        'played_at': '2023-10-27T10:00:00Z',
        'hole_scores': null, // null value in hole_scores key
      };

      final round = Round.fromMap(map);
      expect(round.holeScores, isEmpty);
    });
  });

  group('Category 3: Non-Obvious Invariant Failure', () {
    test('Round.fromMap allows total_score to disagree with hole_scores sum (MM-02)', () {
      final map = {
        'id': '1',
        'course_name': 'Test Course',
        'total_par': 72,
        'total_score': 85, // total_score is 85
        'course_rating': 72.0,
        'slope_rating': 113,
        'played_at': '2023-10-27T10:00:00Z',
        'hole_scores': [
          {
            'id': 'h1',
            'round_id': '1',
            'hole_number': 1,
            'par': 4,
            'yards': 400,
            'score': 5,
          },
          {
            'id': 'h2',
            'round_id': '1',
            'hole_number': 2,
            'par': 4,
            'yards': 400,
            'score': 6,
          } // Sum of scores will be 11
        ],
      };

      final round = Round.fromMap(map);
      expect(round.totalScore, 85);
      
      final holeScoresSum = round.holeScores?.fold<int>(0, (sum, hole) => sum + hole.score) ?? 0;
      expect(holeScoresSum, 11);
      
      // Documenting the invariant desynchronization
      expect(round.totalScore, isNot(equals(holeScoresSum)));
    });
  });

  group('Formatting Bug (MM-04)', () {
    test('CourseLocation.displayString filters missing city/state avoiding leading commas', () {
      final loc1 = CourseLocation.fromJson({'city': null, 'state': 'CA', 'country': 'USA'});
      expect(loc1.displayString, 'CA');

      final loc2 = CourseLocation.fromJson({'city': 'San Francisco', 'state': null, 'country': 'USA'});
      expect(loc2.displayString, 'San Francisco');

      final loc3 = CourseLocation.fromJson({'city': '', 'state': '', 'country': 'USA'});
      expect(loc3.displayString, '');

      final loc4 = CourseLocation.fromJson({'city': 'San Francisco', 'state': 'CA', 'country': 'USA'});
      expect(loc4.displayString, 'San Francisco, CA');
    });
  });
}
