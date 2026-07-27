import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_parlog/theme/app_theme.dart';
import 'package:flutter_parlog/providers/rounds_provider.dart';
import 'package:flutter_parlog/services/analytics_service.dart';
import 'package:flutter_parlog/widgets/round_detail_modal.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onStartNewRound;

  const HomeScreen({super.key, this.onStartNewRound});

  @override
  Widget build(BuildContext context) {
    final roundsProvider = context.watch<RoundsProvider>();
    final rounds = roundsProvider.rounds;
    final handicap = AnalyticsService.calculateHandicap(rounds);
    final bestRound = AnalyticsService.getBestRound(rounds);
    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Dashboard',
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.course950,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            today,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),

          // Stats row
          Row(
            children: [
              _StatCard(
                label: 'HANDICAP INDEX',
                value: handicap != null ? handicap.toStringAsFixed(1) : '--',
                subtitle: 'Based on ${rounds.length} rounds',
              ),
              const SizedBox(width: 8),
              _StatCard(
                label: 'BEST ROUND',
                value: bestRound != null
                    ? bestRound.relativeToParString
                    : '--',
                subtitle: 'To par',
              ),
              const SizedBox(width: 8),
              _StatCard(
                label: 'ROUNDS PLAYED',
                value: '${rounds.length}',
                subtitle: 'All time',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // CTA button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onStartNewRound,
              child: Text(
                '+ Start New Round',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recent Rounds
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.sand300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    'Recent Rounds',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.course950,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.sand300),
                if (rounds.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.golf_course,
                              size: 40, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          Text(
                            'No rounds yet',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Start a new round to see your history here.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Table header
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 50,
                              child: Text('Date',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[500])),
                            ),
                            Expanded(
                              child: Text('Course',
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[500])),
                            ),
                            SizedBox(
                              width: 48,
                              child: Text('Score',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[500])),
                            ),
                            SizedBox(
                              width: 40,
                              child: Text('+/−',
                                  textAlign: TextAlign.right,
                                  style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[500])),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                          height: 1, color: AppColors.sand300),
                      ...rounds.take(10).map((round) {
                        final dateStr =
                            DateFormat('MMM d').format(round.playedAt);
                        final toPar = round.relativeToPar;
                        final toParStr = round.relativeToParString;
                        final isGood = toPar <= 0;

                        return InkWell(
                          onTap: () =>
                              showRoundDetailModal(context, round),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 50,
                                  child: Text(
                                    dateStr,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    round.courseName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: AppColors.course950,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    '${round.totalScore}',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.course950,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 40,
                                  child: Text(
                                    toParStr,
                                    textAlign: TextAlign.right,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight:
                                          isGood ? FontWeight.w700 : FontWeight.w500,
                                      color: isGood
                                          ? AppColors.course600
                                          : Colors.grey[500],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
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
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Colors.grey[500],
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.course700,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
