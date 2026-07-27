import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/models/round.dart';

class TrendChart extends StatelessWidget {
  final List<Round> rounds;

  const TrendChart({super.key, required this.rounds});

  @override
  Widget build(BuildContext context) {
    if (rounds.length < 2) {
      return Container(
        padding: const EdgeInsets.all(32),
        alignment: Alignment.center,
        child: Text(
          'Play at least 2 rounds to see your trend.',
          style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }

    final recent = rounds.length > 10 ? rounds.sublist(0, 10) : rounds.toList();
    final chronological = recent.reversed.toList();

    final spots = chronological.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.relativeToPar.toDouble());
    }).toList();

    final allValues = spots.map((s) => s.y).toList();
    final minY = allValues.reduce((a, b) => a < b ? a : b);
    final maxY = allValues.reduce((a, b) => a > b ? a : b);
    final yMin = (minY - 3).floorToDouble();
    final yMax = (maxY + 3).ceilToDouble();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: yMin,
          maxY: yMax,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 5,
            getDrawingHorizontalLine: (value) {
              if (value == 0) {
                return FlLine(
                  color: Colors.grey[500]!,
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                );
              }
              return FlLine(
                color: Colors.grey[200]!,
                strokeWidth: 0.5,
              );
            },
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= chronological.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat('M/d').format(chronological[i].playedAt),
                      style: GoogleFonts.inter(
                          color: Colors.grey[500], fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: 5,
                getTitlesWidget: (value, meta) {
                  final v = value.toInt();
                  final text =
                      v == 0 ? 'E' : (v > 0 ? '+$v' : '$v');
                  return Text(
                    text,
                    style: GoogleFonts.inter(
                        color: Colors.grey[500], fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (spot) => AppColors.course900,
              getTooltipItems: (spots) {
                return spots.map((spot) {
                  final v = spot.y.toInt();
                  final text =
                      v == 0 ? 'E' : (v > 0 ? '+$v' : '$v');
                  return LineTooltipItem(
                    text,
                    GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.w700),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: false,
              color: AppColors.course700,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, pct, bar, index) {
                  final color =
                      spot.y <= 0 ? AppColors.course600 : Colors.grey[400]!;
                  return FlDotCirclePainter(
                    radius: 5,
                    color: color,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
