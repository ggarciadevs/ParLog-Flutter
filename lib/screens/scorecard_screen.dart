import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/models/course.dart';
import 'package:flutter_parlog/models/hole_score.dart';
import 'package:flutter_parlog/providers/rounds_provider.dart';
import 'package:flutter_parlog/widgets/score_badge.dart';

class ScorecardScreen extends StatefulWidget {
  final String courseName;
  final String teeName;
  final double courseRating;
  final int slopeRating;
  final int parTotal;
  final List<TeeHole> holes;

  const ScorecardScreen({
    super.key,
    required this.courseName,
    required this.teeName,
    required this.courseRating,
    required this.slopeRating,
    required this.parTotal,
    required this.holes,
  });

  @override
  State<ScorecardScreen> createState() => _ScorecardScreenState();
}

class _ScorecardScreenState extends State<ScorecardScreen> {
  late List<int?> _scores;
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _scores = List.filled(18, null);
    _controllers = List.generate(18, (_) => TextEditingController());
    _focusNodes = List.generate(18, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  int _holePar(int index) {
    if (index < widget.holes.length) return widget.holes[index].par;
    return 4;
  }

  int _holeYards(int index) {
    if (index < widget.holes.length) return widget.holes[index].yardage;
    return 0;
  }

  int _holeHcp(int index) {
    if (index < widget.holes.length) return widget.holes[index].handicap;
    return 0;
  }

  int get _front9Yards => List.generate(9, (i) => _holeYards(i)).fold(0, (a, b) => a + b);
  int get _back9Yards => List.generate(9, (i) => _holeYards(i + 9)).fold(0, (a, b) => a + b);

  int? _nineScore(int start) {
    int sum = 0;
    bool any = false;
    for (int i = start; i < start + 9; i++) {
      if (_scores[i] != null) {
        sum += _scores[i]!;
        any = true;
      }
    }
    return any ? sum : null;
  }

  int? get _totalScore {
    final f = _nineScore(0);
    final b = _nineScore(9);
    if (f == null && b == null) return null;
    return (f ?? 0) + (b ?? 0);
  }

  int? get _totalToPar {
    final total = _totalScore;
    if (total == null) return null;
    int parSum = 0;
    for (int i = 0; i < 18; i++) {
      if (_scores[i] != null) parSum += _holePar(i);
    }
    return total - parSum;
  }

  void _onScoreChanged(int index, String val) {
    int? parsed = int.tryParse(val);
    if (parsed != null && (parsed < 1 || parsed > 15)) {
      parsed = null;
      _controllers[index].clear();
    }
    setState(() => _scores[index] = parsed);
  }

  Future<void> _saveRound() async {
    if (_scores.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter a score for every hole before saving.',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red[700],
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final roundsProvider = context.read<RoundsProvider>();

      final holeScores = List.generate(18, (i) {
        return HoleScore(
          holeNumber: i + 1,
          par: _holePar(i),
          yards: _holeYards(i),
          score: _scores[i]!,
        );
      });

      await roundsProvider.saveRound(
        courseName: widget.courseName,
        totalPar: widget.parTotal,
        totalScore: _scores.fold<int>(0, (sum, s) => sum + (s ?? 0)),
        courseRating: widget.courseRating,
        slopeRating: widget.slopeRating,
        playedAt: DateTime.now(),
        holeScores: holeScores,
      );

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving round: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalScore = _totalScore;
    final totalToPar = _totalToPar;

    return Scaffold(
      backgroundColor: AppColors.sand100,
      appBar: AppBar(
        backgroundColor: AppColors.course900,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.courseName,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${widget.teeName} Tees · Par ${widget.parTotal} · Rating ${widget.courseRating} / Slope ${widget.slopeRating}',
              style: GoogleFonts.inter(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Running total
            if (totalScore != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '$totalScore',
                          style: GoogleFonts.inter(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            color: AppColors.course700,
                            height: 1,
                          ),
                        ),
                        if (totalToPar != null)
                          Text(
                            totalToPar == 0
                                ? 'E'
                                : '${totalToPar > 0 ? '+' : ''}$totalToPar to par',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: totalToPar <= 0
                                  ? AppColors.course600
                                  : Colors.grey[500],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

            // Scorecard table
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 12, bottom: 24),
                child: Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: AppColors.sand300, width: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _buildRow(_RowType.hole),
                            _buildRow(_RowType.par),
                            _buildRow(_RowType.yards),
                            _buildRow(_RowType.handicap),
                            _buildRow(_RowType.score),
                            _buildRow(_RowType.badge),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Save button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveRound,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.course700,
                            foregroundColor: Colors.white,
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Save Round',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(_RowType type) {
    List<Widget> cells = [];
    const double cellW = 46;
    const double labelW = 52;
    const double sumW = 50;
    const double cellH = 40;

    // Label cell
    switch (type) {
      case _RowType.hole:
        cells.add(_c('Hole', labelW, cellH, AppColors.course900, Colors.white, true));
        break;
      case _RowType.par:
        cells.add(_c('Par', labelW, cellH, AppColors.course100, AppColors.course700, true));
        break;
      case _RowType.yards:
        cells.add(_c('Yds', labelW, cellH, Colors.white, Colors.grey[600]!, false));
        break;
      case _RowType.handicap:
        cells.add(_c('Hcp', labelW, cellH, Colors.white, Colors.grey[600]!, false));
        break;
      case _RowType.score:
        cells.add(_c('Score', labelW, cellH, Colors.white, AppColors.course950, true));
        break;
      case _RowType.badge:
        cells.add(_c('', labelW, cellH, AppColors.sand50, Colors.grey, false));
        break;
    }

    // Holes 1-9
    for (int i = 0; i < 9; i++) {
      cells.add(_buildCell(type, i, cellW, cellH));
    }

    // OUT
    cells.add(_buildSummaryCell(type, 0, sumW, cellH));

    // Holes 10-18
    for (int i = 9; i < 18; i++) {
      cells.add(_buildCell(type, i, cellW, cellH));
    }

    // IN
    cells.add(_buildSummaryCell(type, 9, sumW, cellH));

    // TOT
    cells.add(_buildTotalCell(type, sumW, cellH));

    return Row(children: cells);
  }

  Widget _buildCell(_RowType type, int index, double w, double h) {
    switch (type) {
      case _RowType.hole:
        return _c('${index + 1}', w, h, AppColors.course900, Colors.white, true);
      case _RowType.par:
        return _c('${_holePar(index)}', w, h, AppColors.course100, AppColors.course700, false);
      case _RowType.yards:
        return _c('${_holeYards(index)}', w, h, Colors.white, Colors.grey[700]!, false);
      case _RowType.handicap:
        return _c('${_holeHcp(index)}', w, h, Colors.white, Colors.grey[700]!, false);
      case _RowType.score:
        return _buildScoreInput(index, w, h);
      case _RowType.badge:
        return Container(
          width: w,
          height: h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.sand50,
            border: Border(
              right: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
              bottom: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
            ),
          ),
          child: ScoreBadge(score: _scores[index], par: _holePar(index)),
        );
    }
  }

  Widget _buildScoreInput(int index, double w, double h) {
    return Container(
      width: w,
      height: h,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
          bottom: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
        ),
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(2),
        ],
        decoration: InputDecoration(
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: AppColors.sand50,
          border: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.sand300),
            borderRadius: BorderRadius.circular(4),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.sand300),
            borderRadius: BorderRadius.circular(4),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.course500, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        onChanged: (val) => _onScoreChanged(index, val),
        onTap: () => _controllers[index].selection =
            TextSelection(baseOffset: 0, extentOffset: _controllers[index].text.length),
      ),
    );
  }

  Widget _buildSummaryCell(_RowType type, int start, double w, double h) {
    switch (type) {
      case _RowType.hole:
        return _c(start == 0 ? 'OUT' : 'IN', w, h, AppColors.course800, Colors.white, true);
      case _RowType.par:
        final sum = List.generate(9, (i) => _holePar(start + i)).fold(0, (a, b) => a + b);
        return _c('$sum', w, h, AppColors.course100, AppColors.course700, true);
      case _RowType.yards:
        final sum = List.generate(9, (i) => _holeYards(start + i)).fold(0, (a, b) => a + b);
        return _c('$sum', w, h, Colors.white, Colors.grey[700]!, true);
      case _RowType.handicap:
        return _c('—', w, h, Colors.white, Colors.grey[400]!, false);
      case _RowType.score:
        final s = _nineScore(start);
        return _c(s != null ? '$s' : '', w, h, AppColors.course800, Colors.white, true);
      case _RowType.badge:
        return _c('', w, h, AppColors.sand50, Colors.transparent, false);
    }
  }

  Widget _buildTotalCell(_RowType type, double w, double h) {
    switch (type) {
      case _RowType.hole:
        return _c('TOT', w, h, AppColors.course800, Colors.white, true);
      case _RowType.par:
        return _c('${widget.parTotal}', w, h, AppColors.course100, AppColors.course700, true);
      case _RowType.yards:
        return _c('${_front9Yards + _back9Yards}', w, h, Colors.white, Colors.grey[700]!, true);
      case _RowType.handicap:
        return _c('—', w, h, Colors.white, Colors.grey[400]!, false);
      case _RowType.score:
        final t = _totalScore;
        return _c(t != null ? '$t' : '', w, h, AppColors.course800, Colors.white, true);
      case _RowType.badge:
        return _c('', w, h, AppColors.sand50, Colors.transparent, false);
    }
  }

  Widget _c(String text, double w, double h, Color bg, Color fg, bool bold) {
    return Container(
      width: w,
      height: h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
          bottom: BorderSide(color: AppColors.sand300.withValues(alpha: 0.5), width: 0.5),
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: fg,
          fontSize: 12,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

enum _RowType { hole, par, yards, handicap, score, badge }
