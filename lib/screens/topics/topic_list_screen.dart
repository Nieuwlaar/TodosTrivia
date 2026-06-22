import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/domain.dart';
import '../../models/subcategory.dart';
import '../../providers/player_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../services/quiz_loader_service.dart';

class TopicListScreen extends StatefulWidget {
  final Domain domain;
  const TopicListScreen({super.key, required this.domain});

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final _loader = QuizLoaderService();
  List<Subcategory> _subs = [];
  final Set<String> _authoredLevels = {}; // "subId_lN"
  bool _loading = true;
  Subcategory? _expanded;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final subs = await _loader.subcategoriesForDomain(widget.domain.id);
    // Pre-check which levels have authored content.
    for (final sub in subs) {
      for (int lvl = 1; lvl <= AppConstants.maxLevel; lvl++) {
        final has = await _loader.hasContent(sub, lvl);
        if (has) _authoredLevels.add('${sub.id}_l$lvl');
      }
    }
    if (!mounted) return;
    setState(() {
      _subs = subs;
      _expanded = subs.isNotEmpty ? subs.first : null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.domain.name,
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: widget.domain.color),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: widget.domain.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 56,
                        height: 56,
                        child: Image.asset(
                          widget.domain.iconAsset,
                          fit: BoxFit.contain,
                          errorBuilder: (_, e, s) => Icon(
                            Icons.category_rounded,
                            color: widget.domain.color,
                            size: 40,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          widget.domain.description,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ..._subs.asMap().entries.map((entry) {
                  final sub = entry.value;
                  return _subcategoryTile(context, sub, player)
                      .animate()
                      .fadeIn(
                        duration: 250.ms,
                        delay: (entry.key * 60).ms,
                      );
                }),
              ],
            ),
    );
  }

  Widget _subcategoryTile(
      BuildContext context, Subcategory sub, PlayerProvider player) {
    final unlocked = player.unlockedLevel(sub.id);
    final expanded = _expanded?.id == sub.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.domain.color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () =>
                setState(() => _expanded = expanded ? null : sub),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sub.name,
                          style: GoogleFonts.quicksand(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub.description,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: widget.domain.color,
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding:
                  const EdgeInsets.only(left: 14, right: 14, bottom: 14),
              child: Column(
                children: List.generate(AppConstants.maxLevel, (i) {
                  final level = i + 1;
                  return _levelRow(context, sub, level, unlocked, player);
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _levelRow(BuildContext context, Subcategory sub, int level,
      int unlocked, PlayerProvider player) {
    final isUnlocked = level <= unlocked;
    final hasContent = _authoredLevels.contains('${sub.id}_l$level');
    final bestScore = player.bestScore(sub.id, level);
    final playable = isUnlocked && hasContent;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: playable
            ? widget.domain.color.withValues(alpha: 0.08)
            : AppColors.progressBg.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: playable
                ? widget.domain.color
                : AppColors.textSecondaryLight.withValues(alpha: 0.4),
            child: playable
                ? Text(
                    '$level',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : const Icon(Icons.lock_rounded,
                    color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level $level',
                  style: GoogleFonts.quicksand(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  !hasContent
                      ? 'Content coming soon'
                      : !isUnlocked
                          ? 'Score ${AppConstants.levelUnlockThreshold}/10 on level ${level - 1} to unlock'
                          : bestScore > 0
                              ? 'Best: $bestScore / 10'
                              : '10 questions',
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: playable
                ? () async {
                    final quiz = context.read<QuizProvider>();
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    await quiz.startQuiz(sub, level);
                    if (!context.mounted) return;
                    if (quiz.isQuizActive) {
                      navigator.popUntil((r) => r.isFirst);
                    } else {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No questions available yet for this level.',
                          ),
                        ),
                      );
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.domain.color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              disabledBackgroundColor:
                  AppColors.textSecondaryLight.withValues(alpha: 0.3),
            ),
            child: Text(
              'Play',
              style:
                  GoogleFonts.quicksand(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
