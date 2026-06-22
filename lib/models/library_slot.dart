import 'package:flutter/material.dart';

class BookGrid {
  final int cols;
  final int rows;
  final double paddingX;
  final double paddingY;

  const BookGrid({
    required this.cols,
    required this.rows,
    required this.paddingX,
    required this.paddingY,
  });

  int get capacity => cols * rows;

  factory BookGrid.fromJson(Map<String, dynamic> json) => BookGrid(
        cols: json['cols'] as int,
        rows: json['rows'] as int,
        paddingX: (json['paddingX'] as num).toDouble(),
        paddingY: (json['paddingY'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'cols': cols,
        'rows': rows,
        'paddingX': paddingX,
        'paddingY': paddingY,
      };
}

/// A slot with anchor-based positioning. The slot's own anchor point
/// (anchorX, anchorY) — where anchor (0,0) is the top-left of the slot and
/// (1,1) is the bottom-right — aligns with the screen point
/// ((anchorX + offsetX) * screenW, (anchorY + offsetY) * screenH).
///
/// Anchors: 0 = left/top, 0.5 = center, 1 = right/bottom.
/// Offsets: signed fractions of screen dimensions (positive = right/down).
/// Width/height: fractions of screen dimensions.
class LibrarySlot {
  final String id;
  final double anchorX;
  final double anchorY;
  final double offsetX;
  final double offsetY;
  final double width;
  final double height;
  final int zIndex;
  final String placeholderColor;
  final String label;
  final BookGrid? bookGrid;

  const LibrarySlot({
    required this.id,
    required this.anchorX,
    required this.anchorY,
    required this.offsetX,
    required this.offsetY,
    required this.width,
    required this.height,
    required this.zIndex,
    required this.placeholderColor,
    required this.label,
    this.bookGrid,
  });

  bool get isBookshelf => bookGrid != null;

  LibrarySlot copyWith({
    double? anchorX,
    double? anchorY,
    double? offsetX,
    double? offsetY,
    double? width,
    double? height,
    int? zIndex,
  }) =>
      LibrarySlot(
        id: id,
        anchorX: anchorX ?? this.anchorX,
        anchorY: anchorY ?? this.anchorY,
        offsetX: offsetX ?? this.offsetX,
        offsetY: offsetY ?? this.offsetY,
        width: width ?? this.width,
        height: height ?? this.height,
        zIndex: zIndex ?? this.zIndex,
        placeholderColor: placeholderColor,
        label: label,
        bookGrid: bookGrid,
      );

  factory LibrarySlot.fromJson(Map<String, dynamic> json) => LibrarySlot(
        id: json['id'] as String,
        anchorX: (json['anchorX'] as num).toDouble(),
        anchorY: (json['anchorY'] as num).toDouble(),
        offsetX: (json['offsetX'] as num).toDouble(),
        offsetY: (json['offsetY'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        zIndex: json['zIndex'] as int,
        placeholderColor: json['placeholderColor'] as String,
        label: json['label'] as String,
        bookGrid: json['bookGrid'] == null
            ? null
            : BookGrid.fromJson(json['bookGrid'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'anchorX': anchorX,
        'anchorY': anchorY,
        'offsetX': offsetX,
        'offsetY': offsetY,
        'width': width,
        'height': height,
        'zIndex': zIndex,
        'placeholderColor': placeholderColor,
        'label': label,
        if (bookGrid != null) 'bookGrid': bookGrid!.toJson(),
      };

  /// Rect occupied by this slot on a screen of size (w, h).
  Rect rectIn(double w, double h) {
    final left = w * (anchorX * (1 - width) + offsetX);
    final top = h * (anchorY * (1 - height) + offsetY);
    return Rect.fromLTWH(left, top, width * w, height * h);
  }

  /// Rect of a book cell at [index] inside this bookshelf slot. Returns null
  /// if index is out of range or this slot is not a bookshelf.
  Rect? bookCellRectIn(double w, double h, int index) {
    final g = bookGrid;
    if (g == null || index < 0 || index >= g.capacity) return null;
    final parent = rectIn(w, h);
    final col = index % g.cols;
    final row = index ~/ g.cols;
    final innerW = parent.width * (1 - 2 * g.paddingX);
    final innerH = parent.height * (1 - 2 * g.paddingY);
    final cellW = innerW / g.cols;
    final cellH = innerH / g.rows;
    final left = parent.left + parent.width * g.paddingX + col * cellW;
    final top = parent.top + parent.height * g.paddingY + row * cellH;
    return Rect.fromLTWH(left, top, cellW, cellH);
  }
}
