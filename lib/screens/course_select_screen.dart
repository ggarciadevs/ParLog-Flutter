import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/services/course_api_service.dart';
import 'package:flutter_parlog/models/course.dart';
import 'package:flutter_parlog/screens/scorecard_screen.dart';

class CourseSelectScreen extends StatefulWidget {
  const CourseSelectScreen({super.key});

  @override
  State<CourseSelectScreen> createState() => _CourseSelectScreenState();
}

class _CourseSelectScreenState extends State<CourseSelectScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  bool _isLoading = false;
  List<GolfCourse> _results = [];
  GolfCourse? _selectedCourse;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    final results = await CourseApiService.searchCourses(query);

    if (mounted) {
      setState(() {
        _results = results;
        _isLoading = false;
      });
    }
  }

  Color _getTeeColor(String teeName) {
    final lower = teeName.toLowerCase();
    if (lower.contains('blue')) return Colors.blue;
    if (lower.contains('gold') || lower.contains('yellow')) return Colors.amber;
    if (lower.contains('white')) return Colors.white;
    if (lower.contains('green')) return Colors.green;
    if (lower.contains('red')) return Colors.red;
    if (lower.contains('black')) return Colors.black;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return _selectedCourse == null ? _buildSearchView() : _buildTeeView();
  }

  Widget _buildSearchView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Round',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.course950,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Search for a course to get started',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onSearchChanged,
                style: GoogleFonts.inter(),
                decoration: InputDecoration(
                  hintText: 'Search course name...',
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                ),
              ),
            ],
          ),
        ),
        if (_isLoading)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(color: AppColors.course700),
            ),
          )
        else if (_results.isNotEmpty)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.sand300),
              ),
              child: ListView.separated(
                itemCount: _results.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.sand300),
                itemBuilder: (context, index) {
                  final course = _results[index];
                  return ListTile(
                    title: Text(
                      course.courseName.isNotEmpty
                          ? course.courseName
                          : course.clubName,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      course.location.displayString,
                      style:
                          GoogleFonts.inter(color: Colors.grey[500], fontSize: 13),
                    ),
                    trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
                    onTap: () {
                      setState(() => _selectedCourse = course);
                    },
                  );
                },
              ),
            ),
          )
        else if (_searchController.text.isNotEmpty && !_isLoading)
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off, size: 40, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Text(
                    'No courses found',
                    style: GoogleFonts.inter(color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTeeView() {
    final course = _selectedCourse!;
    final numberFormat = NumberFormat('#,###');

    Widget buildTeeSection(String title, List<Tee> tees) {
      if (tees.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey[500],
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...tees.map((tee) {
            final color = _getTeeColor(tee.teeName);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.sand300),
              ),
              child: ListTile(
                leading: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: color == Colors.white
                        ? Border.all(color: Colors.grey[400]!, width: 1.5)
                        : null,
                  ),
                ),
                title: Text(
                  tee.teeName,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${numberFormat.format(tee.totalYards)} yds · Par ${tee.parTotal}',
                      style: GoogleFonts.inter(
                          color: Colors.grey[600], fontSize: 13),
                    ),
                    Text(
                      'Rating ${tee.courseRating} / Slope ${tee.slopeRating}',
                      style: GoogleFonts.inter(
                          color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
                trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
                onTap: () {
                  final displayName = course.courseName.isNotEmpty
                      ? course.courseName
                      : course.clubName;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ScorecardScreen(
                        courseName: displayName,
                        teeName: tee.teeName,
                        courseRating: tee.courseRating,
                        slopeRating: tee.slopeRating,
                        parTotal: tee.parTotal,
                        holes: tee.holes,
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course.courseName.isNotEmpty
                    ? course.courseName
                    : course.clubName,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.course950,
                ),
              ),
              if (course.location.displayString.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  course.location.displayString,
                  style: GoogleFonts.inter(
                      fontSize: 13, color: Colors.grey[500]),
                ),
              ],
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  setState(() => _selectedCourse = null);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back,
                        size: 14, color: AppColors.course600),
                    const SizedBox(width: 4),
                    Text(
                      'Change course',
                      style: GoogleFonts.inter(
                        color: AppColors.course600,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.sand300),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                if (course.tees.male.isNotEmpty)
                  buildTeeSection("MEN'S TEES", course.tees.male),
                if (course.tees.female.isNotEmpty)
                  buildTeeSection("WOMEN'S TEES", course.tees.female),
                if (course.tees.male.isEmpty && course.tees.female.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No tee data available for this course.',
                        style: GoogleFonts.inter(color: Colors.grey[500]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
