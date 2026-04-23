import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/quiz_session.dart';
import '../../providers/player_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/brain_icon.dart';

class QuizCompleteScreen extends StatefulWidget {
  final QuizSession session;

  const QuizCompleteScreen({super.key, required this.session});

  @override
  State<QuizCompleteScreen> createState() => _QuizCompleteScreenState();
}

class _QuizCompleteScreenState extends State<QuizCompleteScreen> {
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    if (!_recorded) {
      _recorded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<PlayerProvider>().recordQuizResult(
              widget.session.genre.id,
              widget.session.correctCount,
            );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = widget.session.correctCount;
    final total = widget.session.questions.length;
    final perfect = score == total;

    String message;
    if (perfect) {
      message = 'Perfect Score!';
    } else if (score >= 6) {
      message = 'Great Job!';
    } else if (score >= 4) {
      message = 'Not Bad!';
    } else {
      message = 'Keep Trying!';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          (perfect
              ? Icon(Icons.emoji_events_rounded, size: 72, color: AppColors.coin)
              : BrainIcon(size: 72, color: AppColors.brainPink)
          ).animate().scale(
                begin: const Offset(0.5, 0.5),
                end: const Offset(1, 1),
                duration: 400.ms,
                curve: Curves.elasticOut,
              ),
          const SizedBox(height: 20),
          Text(
            message,
            style: GoogleFonts.quicksand(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 12),
          Text(
            'You got $score out of $total correct',
            style: GoogleFonts.nunito(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ).animate().fadeIn(delay: 350.ms),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.coin.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrainIcon(color: AppColors.brainPink, size: 22),
                const SizedBox(width: 6),
                Text(
                  '+$score braincoins',
                  style: GoogleFonts.quicksand(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.coin,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () {
                  final quiz = context.read<QuizProvider>();
                  quiz.endQuiz();
                },
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'Home',
                  style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  final quiz = context.read<QuizProvider>();
                  final genre = widget.session.genre;
                  quiz.endQuiz();
                  quiz.startQuiz(genre);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'Play Again',
                  style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 650.ms),
        ],
      ),
    );
  }
}
