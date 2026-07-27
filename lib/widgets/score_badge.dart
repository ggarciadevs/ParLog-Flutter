import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScoreBadge extends StatelessWidget {
  final int? score;
  final int par;

  const ScoreBadge({super.key, required this.score, required this.par});

  @override
  Widget build(BuildContext context) {
    if (score == null) {
      return Text(
        '—',
        style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 12),
      );
    }

    final diff = score! - par;

    if (diff <= -2) {
      // Eagle or better
      return _circle(
        text: score.toString(),
        textColor: const Color(0xFFB45309),
        bgColor: const Color(0xFFFEFCE8),
        borderColor: const Color(0xFFFACC15),
        borderWidth: 2,
      );
    } else if (diff == -1) {
      // Birdie
      return _circle(
        text: score.toString(),
        textColor: const Color(0xFFB91C1C),
        bgColor: Colors.white,
        borderColor: const Color(0xFFEF4444),
        borderWidth: 2,
      );
    } else if (diff == 0) {
      // Par
      return Text(
        score.toString(),
        style: GoogleFonts.inter(
          color: Colors.grey[700],
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    } else if (diff == 1) {
      // Bogey
      return _circle(
        text: score.toString(),
        textColor: const Color(0xFF1F2937),
        bgColor: Colors.white,
        borderColor: const Color(0xFF9CA3AF),
        borderWidth: 1,
      );
    } else {
      // Double bogey+
      return _circle(
        text: score.toString(),
        textColor: const Color(0xFF111827),
        bgColor: const Color(0xFFF3F4F6),
        borderColor: const Color(0xFF4B5563),
        borderWidth: 2,
      );
    }
  }

  Widget _circle({
    required String text,
    required Color textColor,
    required Color bgColor,
    required Color borderColor,
    required double borderWidth,
  }) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bgColor,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
