import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/library_slot.dart';
import '../../providers/library_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/library/placeholder_box.dart';

/// Fills the library screen. Every visible element is an item equipped in a
/// slot; slot geometry is anchor-based so items stay glued to their logical
/// anchor point across phone aspect ratios.
class RoomScene extends StatelessWidget {
  /// If non-null, render these slots instead of the provider's live slots.
  /// Used by the editor to preview draft positions without mutating the
  /// source JSON.
  final List<LibrarySlot>? overrideSlots;

  const RoomScene({super.key, this.overrideSlots});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final recentId = library.recentlyPurchasedId;

    final slots = overrideSlots ?? library.slotsSortedByZ;
    final sortedSlots = [...slots]
      ..sort((a, b) {
        final byZ = a.zIndex.compareTo(b.zIndex);
        return byZ != 0 ? byZ : a.id.compareTo(b.id);
      });

    return SizedBox.expand(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          final layers = <_LayerSpec>[];

          for (final slot in sortedSlots) {
            final item = library.equippedItem(slot.id, player.equippedItems);
            final rect = slot.rectIn(w, h);
            layers.add(
              _LayerSpec(
                zIndex: slot.zIndex,
                rect: rect,
                color: item?.placeholderColor ?? slot.placeholderColor,
                label: item?.name ?? slot.label,
                recent: item != null && item.id == recentId,
              ),
            );

            if (slot.isBookshelf) {
              final bookIds = player.booksIn(slot.id);
              final books = library.booksInShelf(slot.id, bookIds);
              for (var i = 0; i < books.length; i++) {
                final cell = slot.bookCellRectIn(w, h, i);
                if (cell == null) break;
                final book = books[i];
                layers.add(
                  _LayerSpec(
                    zIndex: slot.zIndex + 1,
                    rect: cell,
                    color: book.placeholderColor ?? '#8B4513',
                    label: '',
                    recent: book.id == recentId,
                    showLabel: false,
                  ),
                );
              }
            }
          }

          layers.sort((a, b) => a.zIndex.compareTo(b.zIndex));

          return Stack(
            children: [
              for (final l in layers)
                Positioned(
                  left: l.rect.left,
                  top: l.rect.top,
                  width: l.rect.width,
                  height: l.rect.height,
                  child: PlaceholderBox(
                    hexColor: l.color,
                    label: l.label,
                    recent: l.recent,
                    showLabel: l.showLabel,
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.center,
                        radius: 0.95,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.12),
                        ],
                        stops: const [0.6, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LayerSpec {
  final int zIndex;
  final Rect rect;
  final String color;
  final String label;
  final bool recent;
  final bool showLabel;

  const _LayerSpec({
    required this.zIndex,
    required this.rect,
    required this.color,
    required this.label,
    required this.recent,
    this.showLabel = true,
  });
}
