class GolfCourse {
  final String id;
  final String clubName;
  final String courseName;
  final CourseLocation location;
  final CourseTees tees;

  GolfCourse({
    required this.id,
    required this.clubName,
    required this.courseName,
    required this.location,
    required this.tees,
  });

  factory GolfCourse.fromJson(Map<String, dynamic> json) {
    return GolfCourse(
      id: (json['id'] ?? '').toString(),
      clubName: json['club_name'] as String? ?? '',
      courseName: json['course_name'] as String? ?? '',
      location: CourseLocation.fromJson(json['location'] as Map<String, dynamic>? ?? {}),
      tees: CourseTees.fromJson(json['tees'] as Map<String, dynamic>? ?? {}),
    );
  }
}

class CourseLocation {
  final String? city;
  final String? state;
  final String? country;

  CourseLocation({this.city, this.state, this.country});

  factory CourseLocation.fromJson(Map<String, dynamic> json) {
    return CourseLocation(
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
    );
  }

  String get displayString {
    final parts = <String>[];
    if (city != null && city!.isNotEmpty) parts.add(city!);
    if (state != null && state!.isNotEmpty) parts.add(state!);
    return parts.join(', ');
  }
}

class CourseTees {
  final List<Tee> male;
  final List<Tee> female;

  CourseTees({required this.male, required this.female});

  factory CourseTees.fromJson(Map<String, dynamic> json) {
    return CourseTees(
      male: (json['male'] as List<dynamic>?)
              ?.map((t) => Tee.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      female: (json['female'] as List<dynamic>?)
              ?.map((t) => Tee.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Tee {
  final String teeName;
  final double courseRating;
  final int slopeRating;
  final int totalYards;
  final int parTotal;
  final List<TeeHole> holes;

  Tee({
    required this.teeName,
    required this.courseRating,
    required this.slopeRating,
    required this.totalYards,
    required this.parTotal,
    required this.holes,
  });

  factory Tee.fromJson(Map<String, dynamic> json) {
    return Tee(
      teeName: json['tee_name'] as String? ?? 'Unknown',
      courseRating: (json['course_rating'] as num?)?.toDouble() ?? 72.0,
      slopeRating: (json['slope_rating'] as num?)?.toInt() ?? 113,
      totalYards: (json['total_yards'] as num?)?.toInt() ?? 0,
      parTotal: (json['par_total'] as num?)?.toInt() ?? 72,
      holes: (json['holes'] as List<dynamic>?)
              ?.map((h) => TeeHole.fromJson(h as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TeeHole {
  final int par;
  final int yardage;
  final int handicap;

  TeeHole({
    required this.par,
    required this.yardage,
    required this.handicap,
  });

  factory TeeHole.fromJson(Map<String, dynamic> json) {
    return TeeHole(
      par: (json['par'] as num?)?.toInt() ?? 4,
      yardage: (json['yardage'] as num?)?.toInt() ?? 0,
      handicap: (json['handicap'] as num?)?.toInt() ?? 0,
    );
  }
}
