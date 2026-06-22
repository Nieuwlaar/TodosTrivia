import 'package:flutter/material.dart';

/// Compact 3×3 grid of anchor positions. Tapping a cell reports the
/// (anchorX, anchorY) pair (0, 0.5, or 1 in each axis).
class AnchorPicker extends StatelessWidget {
  final double selectedX;
  final double selectedY;
  final void Function(double anchorX, double anchorY) onChanged;

  const AnchorPicker({
    super.key,
    required this.selectedX,
    required this.selectedY,
    required this.onChanged,
  });

  static const _values = [0.0, 0.5, 1.0];

  @override
  Widget build(BuildContext context) {
    const double cellSize = 20;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final ay in _values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final ax in _values)
                  GestureDetector(
                    onTap: () => onChanged(ax, ay),
                    child: Container(
                      width: cellSize,
                      height: cellSize,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: (ax == selectedX && ay == selectedY)
                            ? Colors.pinkAccent
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
