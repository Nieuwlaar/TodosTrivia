import 'package:flutter/material.dart';

/// A custom brain-only icon (no head silhouette).
/// Draws a stylised brain with two hemispheres and folds.
class BrainIcon extends StatelessWidget {
  final double size;
  final Color color;

  const BrainIcon({
    super.key,
    this.size = 24,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _BrainPainter(color: color),
      ),
    );
  }
}

class _BrainPainter extends CustomPainter {
  final Color color;

  _BrainPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;

    // --- Left hemisphere ---
    final leftPath = Path();
    leftPath.moveTo(w * 0.48, h * 0.15);
    // Top curve of left hemisphere
    leftPath.cubicTo(
      w * 0.32, h * 0.04,
      w * 0.10, h * 0.08,
      w * 0.12, h * 0.30,
    );
    // Left bulge (frontal lobe area)
    leftPath.cubicTo(
      w * 0.06, h * 0.38,
      w * 0.08, h * 0.50,
      w * 0.14, h * 0.56,
    );
    // Lower left curve (temporal lobe)
    leftPath.cubicTo(
      w * 0.10, h * 0.66,
      w * 0.14, h * 0.80,
      w * 0.22, h * 0.86,
    );
    // Bottom curve to brain stem
    leftPath.cubicTo(
      w * 0.30, h * 0.92,
      w * 0.38, h * 0.94,
      w * 0.46, h * 0.92,
    );
    // Brain stem
    leftPath.cubicTo(
      w * 0.46, h * 0.96,
      w * 0.48, h * 0.98,
      w * 0.50, h * 0.96,
    );
    leftPath.lineTo(w * 0.50, h * 0.15);
    leftPath.close();

    // --- Right hemisphere ---
    final rightPath = Path();
    rightPath.moveTo(w * 0.52, h * 0.15);
    // Top curve of right hemisphere
    rightPath.cubicTo(
      w * 0.68, h * 0.04,
      w * 0.90, h * 0.08,
      w * 0.88, h * 0.30,
    );
    // Right bulge
    rightPath.cubicTo(
      w * 0.94, h * 0.38,
      w * 0.92, h * 0.50,
      w * 0.86, h * 0.56,
    );
    // Lower right curve
    rightPath.cubicTo(
      w * 0.90, h * 0.66,
      w * 0.86, h * 0.80,
      w * 0.78, h * 0.86,
    );
    // Bottom curve to brain stem
    rightPath.cubicTo(
      w * 0.70, h * 0.92,
      w * 0.62, h * 0.94,
      w * 0.54, h * 0.92,
    );
    // Brain stem
    rightPath.cubicTo(
      w * 0.54, h * 0.96,
      w * 0.52, h * 0.98,
      w * 0.50, h * 0.96,
    );
    rightPath.lineTo(w * 0.50, h * 0.15);
    rightPath.close();

    canvas.drawPath(leftPath, paint);
    canvas.drawPath(rightPath, paint);

    // --- Central fissure (gap between hemispheres) ---
    final fissurePaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.025;

    final fissurePath = Path();
    fissurePath.moveTo(w * 0.50, h * 0.10);
    fissurePath.lineTo(w * 0.50, h * 0.92);
    canvas.drawPath(fissurePath, fissurePaint);

    // --- Brain fold lines (sulci) on left hemisphere ---
    // Upper fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.20, h * 0.28),
      Offset(w * 0.28, h * 0.24),
      Offset(w * 0.38, h * 0.28),
      Offset(w * 0.46, h * 0.25),
    ]);

    // Middle fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.14, h * 0.46),
      Offset(w * 0.24, h * 0.42),
      Offset(w * 0.34, h * 0.46),
      Offset(w * 0.44, h * 0.42),
    ]);

    // Lower fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.22, h * 0.64),
      Offset(w * 0.30, h * 0.60),
      Offset(w * 0.40, h * 0.65),
      Offset(w * 0.46, h * 0.60),
    ]);

    // --- Brain fold lines on right hemisphere ---
    // Upper fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.54, h * 0.25),
      Offset(w * 0.62, h * 0.28),
      Offset(w * 0.72, h * 0.24),
      Offset(w * 0.80, h * 0.28),
    ]);

    // Middle fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.56, h * 0.42),
      Offset(w * 0.66, h * 0.46),
      Offset(w * 0.76, h * 0.42),
      Offset(w * 0.86, h * 0.46),
    ]);

    // Lower fold
    _drawFold(canvas, strokePaint, [
      Offset(w * 0.54, h * 0.60),
      Offset(w * 0.60, h * 0.65),
      Offset(w * 0.70, h * 0.60),
      Offset(w * 0.78, h * 0.64),
    ]);
  }

  void _drawFold(Canvas canvas, Paint paint, List<Offset> points) {
    if (points.length < 2) return;
    final foldPaint = Paint()
      ..color = paint.color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = paint.strokeWidth
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
    } else {
      for (int i = 1; i < points.length - 1; i++) {
        final mid = Offset(
          (points[i].dx + points[i + 1].dx) / 2,
          (points[i].dy + points[i + 1].dy) / 2,
        );
        path.quadraticBezierTo(points[i].dx, points[i].dy, mid.dx, mid.dy);
      }
      path.quadraticBezierTo(
        points[points.length - 1].dx,
        points[points.length - 1].dy,
        points[points.length - 1].dx,
        points[points.length - 1].dy,
      );
    }

    canvas.drawPath(path, foldPaint);
  }

  @override
  bool shouldRepaint(_BrainPainter oldDelegate) => oldDelegate.color != color;
}
