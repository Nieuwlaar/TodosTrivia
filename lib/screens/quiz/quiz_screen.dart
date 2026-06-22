import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/braincoin_display.dart';
import 'question_page.dart';
import 'quiz_progress_bar.dart';
import 'quiz_complete_screen.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final session = quiz.session;

    if (session == null) return const SizedBox.shrink();

    final totalPages = session.questions.length + 1; // +1 for results

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.close_rounded,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
          onPressed: () => _showAbandonDialog(context, quiz),
        ),
        title: QuizProgressBar(
          current: session.currentIndex,
          total: session.questions.length,
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: BraincoinDisplay(compact: true),
          ),
        ],
      ),
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: quiz.pageController,
        physics: quiz.hasAnswered
            ? const PageScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          quiz.onPageChanged(index);
        },
        itemCount: totalPages,
        itemBuilder: (context, index) {
          if (index >= session.questions.length) {
            return QuizCompleteScreen(session: session);
          }
          return QuestionPage(
            question: session.questions[index],
            questionIndex: index,
            totalQuestions: session.totalQuestions,
          );
        },
      ),
    );
  }

  void _showAbandonDialog(BuildContext context, QuizProvider quiz) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Leave Quiz?'),
        content: const Text('Your progress in this quiz will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              quiz.abandonQuiz();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.incorrect,
            ),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}
