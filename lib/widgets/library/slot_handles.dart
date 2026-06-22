import 'package:flutter/material.dart';

/// Selection outline + drag handle overlaid on a selected slot. Handles the
/// raw pan gestures for move (body) and resize (bottom-right handle) and
/// forwards deltas in pixels to the parent.
class SlotHandles extends StatelessWidget {
  final Rect rect;
  final Offset anchorPoint; // anchor point on screen, in pixels
  final VoidCallback? onTap;
  final void Function(Offset delta) onMove;
  final void Function(Offset delta) onResize;

  const SlotHandles({
    super.key,
    required this.rect,
    required this.anchorPoint,
    required this.onMove,
    required this.onResize,
    this.onTap,
  });

  static const double _handleSize = 28;
  static const double _anchorDotSize = 14;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Selection outline + move handle (dragging the body moves the slot)
        Positioned(
          left: rect.left,
          top: rect.top,
          width: rect.width,
          height: rect.height,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onTap,
            onPanUpdate: (d) => onMove(d.delta),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.cyanAccent,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
        // Bottom-right resize handle
        Positioned(
          left: rect.right - _handleSize / 2,
          top: rect.bottom - _handleSize / 2,
          width: _handleSize,
          height: _handleSize,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (d) => onResize(d.delta),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.cyanAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black87, width: 1),
              ),
              child: const Icon(
                Icons.open_in_full_rounded,
                size: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ),
        // Anchor point indicator
        Positioned(
          left: anchorPoint.dx - _anchorDotSize / 2,
          top: anchorPoint.dy - _anchorDotSize / 2,
          width: _anchorDotSize,
          height: _anchorDotSize,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.pinkAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Transparent hit surfaces placed over every non-selected slot so tapping one
/// selects it.
class SlotHitTargets extends StatelessWidget {
  final List<({String id, Rect rect})> slots;
  final String? selectedId;
  final void Function(String id) onSelect;

  const SlotHitTargets({
    super.key,
    required this.slots,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final s in slots)
          if (s.id != selectedId)
            Positioned(
              left: s.rect.left,
              top: s.rect.top,
              width: s.rect.width,
              height: s.rect.height,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => onSelect(s.id),
              ),
            ),
      ],
    );
  }
}
