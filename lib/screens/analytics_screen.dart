import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/providers/rounds_provider.dart';
import 'package:flutter_parlog/services/analytics_service.dart';
import 'package:flutter_parlog/widgets/trend_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roundsProvider = context.watch<RoundsProvider>();
    final rounds = roundsProvider.rounds;
    final allScores = roundsProvider.allHoleScores;

    if (rounds.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bar_chart_rounded, size: 48, color: Colors.grey[300]),
              const SizedBox(height: 16),
              Text(
                'No rounds yet',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Save a round to start seeing your analytics.',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[400]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final avgPar3 = AnalyticsService.getAverageByPar(allScores, 3);
    final avgPar4 = AnalyticsService.getAverageByPar(allScores, 4);
    final avgPar5 = AnalyticsService.getAverageByPar(allScores, 5);

    final sortedByBest = List.of(rounds)
      ..sort((a, b) => a.relativeToPar.compareTo(b.relativeToPar));
    final bestRounds = sortedByBest.take(3).toList();
    final worstRounds = sortedByBest.reversed.take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Analytics',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.course950,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Based on ${rounds.length} round${rounds.length == 1 ? '' : 's'}',
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),

          // Score Trend Chart
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.sand300),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Score vs Par — Recent Rounds',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.course950,
                  ),
                ),
                const SizedBox(height: 16),
                TrendChart(rounds: rounds),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Average Score by Par
          Row(
            children: [
              _ParAvgCard(label: 'PAR 3', par: 3, data: avgPar3),
              const SizedBox(width: 8),
              _ParAvgCard(label: 'PAR 4', par: 4, data: avgPar4),
              const SizedBox(width: 8),
              _ParAvgCard(label: 'PAR 5', par: 5, data: avgPar5),
            ],
          ),
          const SizedBox(height: 20),

          // Best & Worst
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _RoundsList(
                  title: 'Best Rounds',
                  rounds: bestRounds,
                  isBest: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RoundsList(
                  title: 'Worst Rounds',
                  rounds: worstRounds,
                  isBest: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ParAvgCard extends StatelessWidget {
  final String label;
  final int par;
  final ({double avg, int count})? data;

  const _ParAvgCard({
    required this.label,
    required this.par,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    String valueText = '--';
    String subText = '-- holes';

    if (data != null) {
      valueText = data!.avg.toStringAsFixed(1);
      final diff = data!.avg - par;
      final diffStr = diff >= 0
          ? '+${diff.toStringAsFixed(1)}'
          : diff.toStringAsFixed(1);
      subText = '$diffStr avg · ${data!.count} holes';
    }

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.sand300),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.grey[500],
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              valueText,
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.course700,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subText,
              style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundsList extends StatelessWidget {
  final String title;
  final List rounds;
  final bool isBest;

  const _RoundsList({
    required this.title,
    required this.rounds,
    required this.isBest,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.sand300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.course950,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.sand300),
          if (rounds.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No rounds yet',
                style: GoogleFonts.inter(
                  color: Colors.grey[400],
                  fontSize: 12,
                ),
              ),
            )
          else
            ...rounds.map((r) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.courseName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              color: AppColors.course950,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dateFormat.format(r.playedAt),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${r.totalScore}',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isBest
                                ? AppColors.course700
                                : Colors.grey[700],
                          ),
                        ),
                        Text(
                          r.relativeToParString,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isBest
                                ? AppColors.course600
                                : Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
