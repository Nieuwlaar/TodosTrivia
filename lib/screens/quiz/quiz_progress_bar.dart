import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../widgets/brain_icon.dart';

class QuizProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const QuizProgressBar({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final displayCurrent = (current + 1).clamp(1, total);

    return Row(
      children: [
        BrainIcon(size: 20, color: AppColors.brainPink),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: displayCurrent / total),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: AppColors.progressBg,
                  valueColor: const AlwaysStoppedAnimation(
                    AppColors.progressFill,
                  ),
                  minHeight: 10,
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$displayCurrent/$total',
          style: GoogleFonts.quicksand(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }
}
