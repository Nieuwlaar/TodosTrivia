import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/library_slot.dart';

/// Holds an editable draft copy of the library slots. Starts as a clone of
/// whatever LibraryProvider loaded from disk. All slot edits go through this
/// provider so RoomScene's live state stays untouched while the user tweaks
/// positions.
class LibraryEditProvider extends ChangeNotifier {
  bool _editing = false;
  List<LibrarySlot> _draft = const [];
  String? _selectedId;

  bool get editing => _editing;
  List<LibrarySlot> get draft => _draft;
  String? get selectedId => _selectedId;

  LibrarySlot? get selected {
    if (_selectedId == null) return null;
    for (final s in _draft) {
      if (s.id == _selectedId) return s;
    }
    return null;
  }

  void beginEditing(List<LibrarySlot> source) {
    _draft = source.map((s) => s.copyWith()).toList();
    _editing = true;
    _selectedId = null;
    notifyListeners();
  }

  void endEditing() {
    _editing = false;
    _selectedId = null;
    notifyListeners();
  }

  void select(String? id) {
    _selectedId = id;
    notifyListeners();
  }

  void updateSelected({
    double? anchorX,
    double? anchorY,
    double? offsetX,
    double? offsetY,
    double? width,
    double? height,
    int? zIndex,
  }) {
    if (_selectedId == null) return;
    _draft = _draft
        .map((s) => s.id == _selectedId
            ? s.copyWith(
                anchorX: anchorX,
                anchorY: anchorY,
                offsetX: offsetX,
                offsetY: offsetY,
                width: width,
                height: height,
                zIndex: zIndex,
              )
            : s)
        .toList();
    notifyListeners();
  }

  /// Switch the selected slot's anchor without moving it on screen.
  /// The offset is recomputed so the slot's rect stays in the same place.
  void setAnchor(double newAnchorX, double newAnchorY) {
    final s = selected;
    if (s == null) return;
    // Current anchor point on a unit screen:
    final curAnchorScreenX = s.anchorX + s.offsetX;
    final curAnchorScreenY = s.anchorY + s.offsetY;
    // We want the slot's top-left to remain at the same screen position.
    // oldTopLeftX = curAnchorScreenX - s.anchorX * s.width
    // Preserve: newTopLeftX = oldTopLeftX
    //           newTopLeftX = newAnchorScreenX - newAnchorX * s.width
    // Solve newAnchorScreenX = oldTopLeftX + newAnchorX * s.width
    //       newOffsetX = newAnchorScreenX - newAnchorX
    final oldTopLeftX = curAnchorScreenX - s.anchorX * s.width;
    final oldTopLeftY = curAnchorScreenY - s.anchorY * s.height;
    final newOffsetX = oldTopLeftX + newAnchorX * s.width - newAnchorX;
    final newOffsetY = oldTopLeftY + newAnchorY * s.height - newAnchorY;
    updateSelected(
      anchorX: newAnchorX,
      anchorY: newAnchorY,
      offsetX: newOffsetX,
      offsetY: newOffsetY,
    );
  }

  /// Encode the full draft list back to the JSON shape of
  /// assets/data/library_slots.json.
  String exportJson() {
    final list = _draft.map((s) => s.toJson()).toList();
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(list);
  }
}
