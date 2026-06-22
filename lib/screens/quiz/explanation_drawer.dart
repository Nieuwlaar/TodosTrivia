import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/question.dart';

/// Bottom-sheet modal that surfaces the long-form deep-dive content for a
/// question, per PPT slide 5 ("Pressing Question mark → Ernest Hemingway
/// was a major 20th-century writer…").
void showExplanationDrawer(BuildContext context, Question q) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ExplanationSheet(question: q),
  );
}

class _ExplanationSheet extends StatelessWidget {
  final Question question;
  const _ExplanationSheet({required this.question});

  @override
  Widget build(BuildContext context) {
    final deep = question.deepDive;
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.textSecondaryLight
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Icon(Icons.help_outline_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Deep dive',
                    style: GoogleFonts.quicksand(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                question.question,
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Correct answer: ${question.options[question.correctIndex]}',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.correct,
                ),
              ),
              const Divider(height: 32),
              if (question.explanation != null) ...[
                Text(
                  question.explanation!,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (deep != null && deep.isNotEmpty)
                Text(
                  deep,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    height: 1.55,
                    color: AppColors.textPrimaryLight,
                  ),
                )
              else
                Text(
                  'No extended explanation yet for this question — check '
                  'back in a later update.',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
