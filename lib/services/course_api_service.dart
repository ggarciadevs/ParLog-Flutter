import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_parlog/models/course.dart';

class CourseApiService {
  static const String _baseUrl = 'https://api.golfcourseapi.com/v1';
  static const String _apiKey = 'C5QHQAYX3RIHHSRW54UJGJWIZU';

  static Future<List<GolfCourse>> searchCourses(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {'search_query': query},
      );

      final response = await http.get(
        uri,
        headers: {'Authorization': 'Key $_apiKey'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final coursesJson = data['courses'] as List<dynamic>? ?? [];
        return coursesJson
            .map((c) => GolfCourse.fromJson(c as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
