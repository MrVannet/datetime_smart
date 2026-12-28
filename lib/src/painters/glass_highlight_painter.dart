import 'package:flutter/widgets.dart';

/// Paints the bright rim of a glass surface.
class GlassHighlightPainter extends CustomPainter {
  /// Creates the painter.
  const GlassHighlightPainter({
    required this.radius,
    required this.color,
    this.width = 1,
  });

  /// Corner radius.
  final double radius;

  /// Brightest rim colour.
  final Color color;

  /// Rim width.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(width / 2),
        Radius.circular(radius - width / 2),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withValues(alpha: color.a * 0.25),
            color.withValues(alpha: color.a * 0.6),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GlassHighlightPainter old) =>
      old.radius != radius || old.color != color || old.width != width;
}
