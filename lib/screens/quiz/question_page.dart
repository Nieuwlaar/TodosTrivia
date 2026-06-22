import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/question.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/certainty_bar.dart';
import 'answer_option.dart';
import 'explanation_drawer.dart';

class QuestionPage extends StatefulWidget {
  final Question question;
  final int questionIndex;
  final int totalQuestions;

  const QuestionPage({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
  });

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  int? _selectedIndex;
  bool _answered = false;
  bool _wasCorrect = false;

  void _onAnswerTap(int index) {
    if (_answered) return;
    final quiz = context.read<QuizProvider>();
    final correct = quiz.submitAnswer(index);
    setState(() {
      _selectedIndex = index;
      _answered = true;
      _wasCorrect = correct;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final q = widget.question;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Q ${widget.questionIndex + 1}/${widget.totalQuestions}',
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                if (_answered)
                  AnimatedOpacity(
                    opacity: 1,
                    duration: const Duration(milliseconds: 200),
                    child: Row(
                      children: [
                        Icon(
                          _wasCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: _wasCorrect
                              ? AppColors.correct
                              : AppColors.incorrect,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _wasCorrect
                              ? '+${quiz.currentWager} coins'
                              : '-${quiz.currentWager} coins',
                          style: GoogleFonts.quicksand(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _wasCorrect
                                ? AppColors.correct
                                : AppColors.incorrect,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(),
              ],
            ),
            const SizedBox(height: 12),
            CertaintyBar(
              value: quiz.currentWager,
              onChanged: quiz.setWager,
              locked: _answered,
            ),
            const Spacer(flex: 1),
            Text(
              q.question,
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
            const Spacer(flex: 1),
            ...List.generate(q.options.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnswerOption(
                  text: q.options[index],
                  index: index,
                  isSelected: _selectedIndex == index,
                  isCorrect: index == q.correctIndex,
                  showResult: _answered,
                  onTap: () => _onAnswerTap(index),
                ).animate().fadeIn(
                      duration: 300.ms,
                      delay: (100 + index * 60).ms,
                    ),
              );
            }),
            if (_answered) ...[
              const SizedBox(height: 4),
              if (q.explanation != null)
                Text(
                  q.explanation!,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(duration: 200.ms),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => showExplanationDrawer(context, q),
                    icon:
                        const Icon(Icons.help_outline_rounded, size: 18),
                    label: Text(
                      'Deep dive',
                      style:
                          GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      quiz.pageController?.nextPage(
                        duration:
                            const Duration(milliseconds: 350),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_rounded,
                        size: 18),
                    label: Text(
                      widget.questionIndex + 1 ==
                              widget.totalQuestions
                          ? 'See results'
                          : 'Next',
                      style:
                          GoogleFonts.quicksand(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 300.ms),
            ],
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
