import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class XpBar extends StatelessWidget {
  final int level;
  final int xpInLevel;
  final int xpForNextLevel;

  const XpBar({
    super.key,
    required this.level,
    required this.xpInLevel,
    required this.xpForNextLevel,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (xpInLevel / xpForNextLevel).clamp(0.0, 1.0);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary,
            child: Text(
              'Lv$level',
              style: GoogleFonts.quicksand(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.progressBg,
                valueColor: const AlwaysStoppedAnimation(AppColors.xpFill),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$xpInLevel / $xpForNextLevel',
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
