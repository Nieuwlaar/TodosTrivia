import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/constants.dart';
import '../config/theme.dart';

/// Wager slider (10–50) used on the question screen (per PPT slides 4, 9).
/// The higher the wager, the more coins won on correct — and more lost on wrong.
class CertaintyBar extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final bool locked;

  const CertaintyBar({
    super.key,
    required this.value,
    required this.onChanged,
    this.locked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, size: 16, color: AppColors.coin),
              const SizedBox(width: 4),
              Text(
                'Certainty: $value',
                style: GoogleFonts.quicksand(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                locked ? 'locked' : 'drag to wager',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  color: AppColors.textSecondaryLight,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: AppColors.progressBg,
              thumbColor: AppColors.coin,
              overlayColor: AppColors.accent.withValues(alpha: 0.15),
              trackHeight: 6,
            ),
            child: Slider(
              value: value.toDouble(),
              min: AppConstants.wagerMin.toDouble(),
              max: AppConstants.wagerMax.toDouble(),
              divisions:
                  AppConstants.wagerMax - AppConstants.wagerMin,
              onChanged:
                  locked ? null : (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );
  }
}
