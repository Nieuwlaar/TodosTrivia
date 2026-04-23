import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/genre.dart';
import '../../providers/player_provider.dart';
import '../../widgets/cozy_card.dart';

class GenreCard extends StatelessWidget {
  final Genre genre;
  final VoidCallback onTap;

  const GenreCard({super.key, required this.genre, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final completion = player.genreCompletion(genre.id);
    final bestScore = player.genreBestScore(genre.id);

    return CozyCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  value: completion,
                  backgroundColor:
                      genre.color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation(genre.color),
                  strokeWidth: 3,
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: genre.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _genreIcon(genre.id),
                  size: 28,
                  color: genre.color,
                ),
              ),
              if (bestScore == 8)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.coin,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            genre.name,
            style: GoogleFonts.quicksand(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  IconData _genreIcon(String genreId) {
    switch (genreId) {
      case 'science':
        return Icons.science_rounded;
      case 'history':
        return Icons.account_balance_rounded;
      case 'geography':
        return Icons.public_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'nature':
        return Icons.eco_rounded;
      case 'technology':
        return Icons.computer_rounded;
      case 'art_and_literature':
        return Icons.palette_rounded;
      default:
        return Icons.quiz_rounded;
    }
  }
}
