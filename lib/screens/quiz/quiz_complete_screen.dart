import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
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
  bool _unlockedNextLevel = false;

  @override
  void initState() {
    super.initState();
    if (!_recorded) {
      _recorded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final player = context.read<PlayerProvider>();
        final prevUnlocked = player.unlockedLevel(widget.session.subcategory.id);
        player.recordQuizResult(
          subcategoryId: widget.session.subcategory.id,
          level: widget.session.level,
          correctCount: widget.session.correctCount,
          coinsDelta: widget.session.coinsEarned,
          xpDelta: widget.session.xpEarned,
        );
        final newUnlocked = player.unlockedLevel(widget.session.subcategory.id);
        if (newUnlocked > prevUnlocked) {
          setState(() => _unlockedNextLevel = true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final score = s.correctCount;
    final total = s.questions.length;
    final perfect = score == total;
    final passedThreshold = score >= AppConstants.levelUnlockThreshold;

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
                  ? Icon(Icons.emoji_events_rounded,
                      size: 72, color: AppColors.coin)
                  : const BrainIcon(size: 72, color: AppColors.brainPink))
              .animate()
              .scale(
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
          const SizedBox(height: 4),
          Text(
            '${s.subcategory.name} · Level ${s.level}',
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: AppColors.textSecondaryLight,
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 12),
          Text(
            '$score out of $total correct',
            style: GoogleFonts.nunito(
              fontSize: 16,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ).animate().fadeIn(delay: 350.ms),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _rewardChip(
                icon: Icons.star_rounded,
                color: AppColors.coin,
                label:
                    '${s.coinsEarned >= 0 ? '+' : ''}${s.coinsEarned} coins',
              ),
              const SizedBox(width: 10),
              _rewardChip(
                icon: Icons.auto_graph_rounded,
                color: AppColors.xpFill,
                label: '+${s.xpEarned} XP',
              ),
            ],
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.3, end: 0),
          if (_unlockedNextLevel) ...[
            const SizedBox(height: 16),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accent),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_open_rounded,
                      color: AppColors.accent, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Level ${s.level + 1} unlocked!',
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 700.ms).scale(
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1, 1),
                ),
          ] else if (!passedThreshold) ...[
            const SizedBox(height: 12),
            Text(
              'Score ${AppConstants.levelUnlockThreshold}/10 to unlock '
              'the next level.',
              style: GoogleFonts.nunito(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 700.ms),
          ],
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
                  style:
                      GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  final quiz = context.read<QuizProvider>();
                  final sub = s.subcategory;
                  final lvl = s.level;
                  quiz.endQuiz();
                  quiz.startQuiz(sub, lvl);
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
                  style:
                      GoogleFonts.quicksand(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 650.ms),
        ],
      ),
    );
  }

  Widget _rewardChip({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
