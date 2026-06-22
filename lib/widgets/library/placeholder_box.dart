import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colored square + small centered label used while real PNGs are still TBD.
/// When images land, swap this for Image.asset with this widget as fallback.
class PlaceholderBox extends StatelessWidget {
  final String hexColor;
  final String label;
  final bool recent;
  final double borderRadius;
  final bool showLabel;

  const PlaceholderBox({
    super.key,
    required this.hexColor,
    required this.label,
    this.recent = false,
    this.borderRadius = 4,
    this.showLabel = true,
  });

  static Color parseHex(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 6) h = 'FF$h';
    return Color(int.parse(h, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    Widget child = Container(
      decoration: BoxDecoration(
        color: parseHex(hexColor),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      alignment: Alignment.center,
      child: showLabel
          ? LayoutBuilder(
              builder: (context, c) {
                final fontSize = (c.maxHeight * 0.22).clamp(8.0, 12.0);
                if (c.maxWidth < 24 || c.maxHeight < 16) {
                  return const SizedBox.shrink();
                }
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    label,
                    style: GoogleFonts.nunito(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            )
          : null,
    );

    if (recent) {
      child = child
          .animate()
          .fadeIn(duration: 600.ms)
          .scale(
            begin: const Offset(0.7, 0.7),
            end: const Offset(1, 1),
            duration: 600.ms,
            curve: Curves.easeOutBack,
          );
    }
    return child;
  }
}
