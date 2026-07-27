import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/models/round.dart';
import 'package:flutter_parlog/models/hole_score.dart';
import 'package:flutter_parlog/providers/rounds_provider.dart';
import 'package:flutter_parlog/widgets/score_badge.dart';

Future<void> showRoundDetailModal(BuildContext context, Round round) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 1.0,
      minChildSize: 0.5,
      maxChildSize: 1.0,
      expand: false,
      builder: (_, __) => _RoundDetailContent(round: round),
    ),
  );
}

class _RoundDetailContent extends StatefulWidget {
  final Round round;
  const _RoundDetailContent({required this.round});

  @override
  State<_RoundDetailContent> createState() => _RoundDetailContentState();
}

class _RoundDetailContentState extends State<_RoundDetailContent> {
  List<HoleScore> _holeScores = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    if (widget.round.id != null) {
      final provider = context.read<RoundsProvider>();
      final scores = await provider.getHoleScoresForRound(widget.round.id!);
      if (mounted) {
        setState(() {
          _holeScores = scores;
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, MMMM d, yyyy').format(widget.round.playedAt);
    final toPar = widget.round.relativeToPar;
    final toParStr = widget.round.relativeToParString;

    return Column(
      children: [
        // Handle bar
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.round.courseName,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.course950,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '${widget.round.totalScore}',
                          style: GoogleFonts.inter(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: AppColors.course700,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          toParStr,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: toPar <= 0
                                ? AppColors.course600
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.grey),
              ),
            ],
          ),
        ),
        const Divider(height: 24),
        // Scorecard
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.course700))
              : _holeScores.isEmpty
                  ? Center(
                      child: Text(
                        'No hole details available',
                        style: GoogleFonts.inter(color: Colors.grey),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        child: _buildScorecardTables(),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildScorecardTables() {
    final holes = _holeScores;
    if (holes.isEmpty) return const SizedBox.shrink();

    final front9 = holes.where((h) => h.holeNumber <= 9).toList()
      ..sort((a, b) => a.holeNumber.compareTo(b.holeNumber));
    final back9 = holes.where((h) => h.holeNumber > 9).toList()
      ..sort((a, b) => a.holeNumber.compareTo(b.holeNumber));

    int front9Par = front9.fold(0, (s, h) => s + h.par);
    int front9Yds = front9.fold(0, (s, h) => s + h.yards);
    int front9Score = front9.fold(0, (s, h) => s + h.score);
    int back9Par = back9.fold(0, (s, h) => s + h.par);
    int back9Yds = back9.fold(0, (s, h) => s + h.yards);
    int back9Score = back9.fold(0, (s, h) => s + h.score);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── FRONT 9 ──
        _sectionLabel('Front 9'),
        const SizedBox(height: 6),
        _buildNineTable(front9, 'OUT', front9Par, front9Yds, front9Score),
        const SizedBox(height: 16),
        // ── BACK 9 ──
        _sectionLabel('Back 9'),
        const SizedBox(height: 6),
        _buildNineTable(back9, 'IN', back9Par, back9Yds, back9Score),
        const SizedBox(height: 16),
        // ── TOTALS ──
        _buildTotalsRow(
          front9Par + back9Par,
          front9Yds + back9Yds,
          front9Score + back9Score,
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.course700,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildNineTable(
      List<HoleScore> nineHoles, String label, int totalPar, int totalYds, int totalScore) {
    return LayoutBuilder(builder: (context, constraints) {
      final availableWidth = constraints.maxWidth;
      final labelW = 48.0;
      final summaryW = 46.0;
      final cellW = ((availableWidth - labelW - summaryW) / 9).clamp(28.0, 48.0);

      List<Widget> holeRow = [_fixedCell(label, w: labelW, bg: AppColors.course900, fg: Colors.white, bold: true)];
      List<Widget> parRow = [_fixedCell('Par', w: labelW, bg: AppColors.course100, fg: AppColors.course700, bold: true)];
      List<Widget> ydsRow = [_fixedCell('Yds', w: labelW, bg: Colors.white, fg: Colors.grey[600]!, bold: false)];
      List<Widget> scoreRow = [_fixedCell('Score', w: labelW, bg: AppColors.course900, fg: Colors.white, bold: true)];
      List<Widget> badgeRow = [_fixedCell('', w: labelW, bg: AppColors.sand50, fg: Colors.transparent)];

      for (final h in nineHoles) {
        holeRow.add(_fixedCell('${h.holeNumber}', w: cellW, bg: AppColors.course800, fg: Colors.white, bold: true));
        parRow.add(_fixedCell('${h.par}', w: cellW, bg: AppColors.course100, fg: AppColors.course700));
        ydsRow.add(_fixedCell('${h.yards}', w: cellW, bg: Colors.white, fg: Colors.grey[700]!));
        scoreRow.add(_fixedCell('${h.score}', w: cellW, bg: Colors.white, fg: Colors.black87, bold: true));
        badgeRow.add(SizedBox(
          width: cellW,
          height: 34,
          child: Container(
            color: AppColors.sand50,
            alignment: Alignment.center,
            child: ScoreBadge(score: h.score, par: h.par),
          ),
        ));
      }

      holeRow.add(_fixedCell('TOT', w: summaryW, bg: AppColors.course700, fg: Colors.white, bold: true));
      parRow.add(_fixedCell('$totalPar', w: summaryW, bg: AppColors.course100, fg: AppColors.course700, bold: true));
      ydsRow.add(_fixedCell('$totalYds', w: summaryW, bg: AppColors.sand100, fg: Colors.grey[700]!, bold: true));
      scoreRow.add(_fixedCell('$totalScore', w: summaryW, bg: AppColors.course700, fg: Colors.white, bold: true));
      badgeRow.add(_fixedCell('', w: summaryW, bg: AppColors.sand50, fg: Colors.transparent));

      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.sand300, width: 0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: holeRow)),
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: parRow)),
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: ydsRow)),
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: scoreRow)),
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: badgeRow)),
        ]),
      );
    });
  }

  Widget _buildTotalsRow(int totalPar, int totalYds, int totalScore) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.course900,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _totalStat('Total Par', '$totalPar'),
          _divider(),
          _totalStat('Total Yds', '$totalYds'),
          _divider(),
          _totalStat('Total Score', '$totalScore'),
        ],
      ),
    );
  }

  Widget _totalStat(String label, String value) {
    return Column(children: [
      Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white60, fontWeight: FontWeight.w500)),
      const SizedBox(height: 4),
      Text(value, style: GoogleFonts.inter(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w800)),
    ]);
  }

  Widget _divider() => Container(width: 1, height: 36, color: Colors.white24);

  Widget _fixedCell(String text,
      {required double w,
      Color bg = Colors.white,
      Color fg = Colors.black87,
      bool bold = false}) {
    return Container(
      width: w,
      height: 34,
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
          fontSize: 11,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }

}
