import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';

class AnswerOption extends StatelessWidget {
  final String text;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const AnswerOption({
    super.key,
    required this.text,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bgColor;
    Color borderColor;
    IconData? trailingIcon;

    if (showResult) {
      if (isCorrect) {
        bgColor = AppColors.correct.withValues(alpha: 0.15);
        borderColor = AppColors.correct;
        trailingIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bgColor = AppColors.incorrect.withValues(alpha: 0.15);
        borderColor = AppColors.incorrect;
        trailingIcon = Icons.cancel_rounded;
      } else {
        bgColor = isDark
            ? AppColors.surfaceDark
            : Colors.white;
        borderColor = Colors.transparent;
      }
    } else {
      bgColor = isDark ? AppColors.surfaceDark : Colors.white;
      borderColor = Colors.transparent;
    }

    return GestureDetector(
      onTap: showResult ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            if (!showResult)
              BoxShadow(
                color: (isDark ? Colors.black : AppColors.primary)
                    .withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: showResult && isCorrect
                    ? AppColors.correct.withValues(alpha: 0.2)
                    : showResult && isSelected
                        ? AppColors.incorrect.withValues(alpha: 0.2)
                        : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: showResult && isCorrect
                        ? AppColors.correct
                        : showResult && isSelected
                            ? AppColors.incorrect
                            : AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailingIcon != null)
              Icon(
                trailingIcon,
                color: isCorrect ? AppColors.correct : AppColors.incorrect,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
