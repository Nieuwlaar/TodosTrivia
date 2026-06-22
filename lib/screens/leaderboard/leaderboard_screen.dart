import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const _placeholderPlayers = <_LeaderEntry>[
    _LeaderEntry('Alex', 4820, 1),
    _LeaderEntry('Priya', 4560, 2),
    _LeaderEntry('You', 3980, 3, isMe: true),
    _LeaderEntry('Sam', 3210, 4),
    _LeaderEntry('Noor', 2880, 5),
    _LeaderEntry('Jordan', 2440, 6),
    _LeaderEntry('Chen', 1990, 7),
    _LeaderEntry('Maria', 1750, 8),
    _LeaderEntry('Kai', 1420, 9),
    _LeaderEntry('Rin', 980, 10),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Leaderboard',
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 1.62,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: AssetImage(
                          'assets/images/leaderboard/hero.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule_rounded,
                        size: 14, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(
                      'Preview — online ranking coming soon',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: _placeholderPlayers.length,
                  separatorBuilder: (_, i) =>
                      const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final p = _placeholderPlayers[index];
                    return _leaderRow(context, p)
                        .animate()
                        .fadeIn(delay: (index * 40).ms);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leaderRow(BuildContext context, _LeaderEntry p) {
    final medalColor = p.rank == 1
        ? AppColors.coin
        : p.rank == 2
            ? const Color(0xFFBFBFBF)
            : p.rank == 3
                ? const Color(0xFFCD7F32)
                : null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.isMe
            ? AppColors.accent.withValues(alpha: 0.18)
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: p.isMe
            ? Border.all(color: AppColors.accent, width: 2)
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: medalColor != null
                ? Icon(Icons.emoji_events_rounded,
                    color: medalColor, size: 22)
                : Text(
                    '#${p.rank}',
                    style: GoogleFonts.quicksand(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withValues(alpha: 0.2),
            child: Text(
              p.name[0],
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              p.name,
              style: GoogleFonts.quicksand(
                fontSize: 14,
                fontWeight: p.isMe ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Icon(Icons.star_rounded,
              color: AppColors.coin, size: 18),
          const SizedBox(width: 4),
          Text(
            '${p.xp}',
            style: GoogleFonts.quicksand(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderEntry {
  final String name;
  final int xp;
  final int rank;
  final bool isMe;
  const _LeaderEntry(this.name, this.xp, this.rank, {this.isMe = false});
}
