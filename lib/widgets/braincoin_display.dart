import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/player_provider.dart';
import 'brain_icon.dart';

class BraincoinDisplay extends StatelessWidget {
  final bool compact;

  const BraincoinDisplay({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final coins = context.watch<PlayerProvider>().braincoins;
    final size = compact ? 16.0 : 20.0;
    final fontSize = compact ? 13.0 : 15.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.coin.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrainIcon(size: size, color: AppColors.brainPink),
          const SizedBox(width: 4),
          Text(
            '$coins',
            style: GoogleFonts.quicksand(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }
}
