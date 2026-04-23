import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../models/question.dart';
import '../../providers/player_provider.dart';
import '../../providers/quiz_provider.dart';
import 'answer_option.dart';

class QuestionPage extends StatefulWidget {
  final Question question;
  final int questionIndex;

  const QuestionPage({
    super.key,
    required this.question,
    required this.questionIndex,
  });

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  int? _selectedIndex;
  bool _answered = false;

  void _onAnswerTap(int index) {
    if (_answered) return;

    final quiz = context.read<QuizProvider>();
    final correct = quiz.submitAnswer(index);

    setState(() {
      _selectedIndex = index;
      _answered = true;
    });

    if (correct) {
      context.read<PlayerProvider>().addBraincoins(
        AppConstants.coinsPerCorrectAnswer,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const Spacer(flex: 2),
          Text(
            widget.question.question,
            style: GoogleFonts.quicksand(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
          const Spacer(flex: 2),
          ...List.generate(widget.question.options.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnswerOption(
                text: widget.question.options[index],
                index: index,
                isSelected: _selectedIndex == index,
                isCorrect: index == widget.question.correctIndex,
                showResult: _answered,
                onTap: () => _onAnswerTap(index),
              ).animate().fadeIn(
                    duration: 300.ms,
                    delay: (100 + index * 60).ms,
                  ),
            );
          }),
          if (_answered && widget.question.explanation != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                widget.question.explanation!,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(duration: 200.ms),
            ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}
