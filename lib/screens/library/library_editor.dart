import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/library_slot.dart';
import '../../providers/library_edit_provider.dart';
import '../../providers/library_provider.dart';
import '../../widgets/library/anchor_picker.dart';
import '../../widgets/library/slot_handles.dart';
import 'room_scene.dart';

/// Full-screen overlay for tuning slot positions. Stacks a preview of the
/// room (rendered from LibraryEditProvider.draft) with selection + drag
/// handles + a bottom toolbar.
class LibraryEditor extends StatelessWidget {
  const LibraryEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final edit = context.watch<LibraryEditProvider>();
    final selected = edit.selected;

    return Stack(
      children: [
        RoomScene(overrideSlots: edit.draft),
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final targets = edit.draft
                .map((s) => (id: s.id, rect: s.rectIn(w, h)))
                .toList();
            return Stack(
              children: [
                SlotHitTargets(
                  slots: targets,
                  selectedId: edit.selectedId,
                  onSelect: edit.select,
                ),
                if (selected != null)
                  SlotHandles(
                    rect: selected.rectIn(w, h),
                    anchorPoint: Offset(
                      (selected.anchorX + selected.offsetX) * w,
                      (selected.anchorY + selected.offsetY) * h,
                    ),
                    onTap: () => edit.select(null),
                    onMove: (delta) => edit.updateSelected(
                      offsetX: selected.offsetX + delta.dx / w,
                      offsetY: selected.offsetY + delta.dy / h,
                    ),
                    onResize: (delta) => _onResize(edit, selected, delta, w, h),
                  ),
              ],
            );
          },
        ),
        // Top info banner
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: _TopBanner(selected: selected),
          ),
        ),
        // Bottom toolbar
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            top: false,
            child: _EditToolbar(selected: selected),
          ),
        ),
      ],
    );
  }

  void _onResize(
    LibraryEditProvider edit,
    LibrarySlot s,
    Offset delta,
    double w,
    double h,
  ) {
    final dw = delta.dx / w;
    final dh = delta.dy / h;
    final newW = (s.width + dw).clamp(0.01, 2.0);
    final newH = (s.height + dh).clamp(0.01, 2.0);
    edit.updateSelected(
      width: newW,
      height: newH,
      // Preserve screen top-left when anchor != (0,0) so resize feels like
      // dragging the BR corner outward regardless of which corner anchors.
      offsetX: s.offsetX + s.anchorX * (s.width - newW),
      offsetY: s.offsetY + s.anchorY * (s.height - newH),
    );
  }
}

class _TopBanner extends StatelessWidget {
  final LibrarySlot? selected;
  const _TopBanner({required this.selected});

  @override
  Widget build(BuildContext context) {
    final s = selected;
    final text = s == null
        ? 'Tap any item to select it.'
        : '${s.id}   '
            'a=(${s.anchorX.toStringAsFixed(2)}, ${s.anchorY.toStringAsFixed(2)})   '
            'o=(${s.offsetX.toStringAsFixed(3)}, ${s.offsetY.toStringAsFixed(3)})   '
            'size=(${s.width.toStringAsFixed(3)}, ${s.height.toStringAsFixed(3)})   '
            'z=${s.zIndex}';
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        text,
        style: GoogleFonts.robotoMono(color: Colors.white, fontSize: 11),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _EditToolbar extends StatelessWidget {
  final LibrarySlot? selected;
  const _EditToolbar({required this.selected});

  @override
  Widget build(BuildContext context) {
    final edit = context.read<LibraryEditProvider>();
    final s = selected;
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _iconButton(
                      Icons.close_rounded,
                      'Exit edit',
                      () {
                        edit.endEditing();
                      },
                    ),
                    const SizedBox(width: 8),
                    _iconButton(
                      Icons.refresh_rounded,
                      'Reset draft',
                      () {
                        final library = context.read<LibraryProvider>();
                        edit.beginEditing(library.slotsSortedByZ);
                      },
                    ),
                  ],
                ),
              ),
              _iconButton(
                Icons.file_download_rounded,
                'Export JSON',
                () => _showExport(context, edit.exportJson()),
              ),
            ],
          ),
          if (s != null) const SizedBox(height: 8),
          if (s != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnchorPicker(
                  selectedX: s.anchorX,
                  selectedY: s.anchorY,
                  onChanged: edit.setAnchor,
                ),
                const SizedBox(width: 12),
                _zButtons(s.zIndex, edit),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'anchor · z-index',
                    style: GoogleFonts.robotoMono(
                      color: Colors.white54,
                      fontSize: 10,
                    ),
                  ),
                ),
                _iconButton(
                  Icons.deselect_rounded,
                  'Deselect',
                  () => edit.select(null),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white10,
        shape: const CircleBorder(),
        child: IconButton(
          icon: Icon(icon, color: Colors.white, size: 18),
          padding: const EdgeInsets.all(6),
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: onTap,
        ),
      ),
    );
  }

  Widget _zButtons(int z, LibraryEditProvider edit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _iconButton(
            Icons.keyboard_arrow_down_rounded,
            'Send backward',
            () => edit.updateSelected(zIndex: z - 1),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'z=$z',
              style: GoogleFonts.robotoMono(
                color: Colors.white,
                fontSize: 11,
              ),
            ),
          ),
          _iconButton(
            Icons.keyboard_arrow_up_rounded,
            'Bring forward',
            () => edit.updateSelected(zIndex: z + 1),
          ),
        ],
      ),
    );
  }

  void _showExport(BuildContext context, String jsonText) {
    debugPrint('=== library_slots.json (exported) ===\n$jsonText');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => Container(
          color: Colors.grey.shade900,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'library_slots.json',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.copy_rounded,
                        color: Colors.white, size: 16),
                    label: Text(
                      'Copy',
                      style: GoogleFonts.quicksand(color: Colors.white),
                    ),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: jsonText));
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: SelectableText(
                    jsonText,
                    style: GoogleFonts.robotoMono(
                      color: Colors.greenAccent,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
