import 'package:material_ui/material_ui.dart';

import '../core/calendar_math.dart';

/// Paints a small, non-interactive month.
///
/// A year needs twelve of these; one painter per month is far cheaper than
/// hundreds of text widgets.
class MiniMonthPainter extends CustomPainter {
  /// Creates the painter.
  MiniMonthPainter({
    required this.year,
    required this.month,
    required this.firstDayOfWeek,
    required this.isHighlighted,
    required this.highlightVersion,
    required this.today,
    required this.textStyle,
    required this.accent,
    required this.onAccent,
    required this.numberOf,
    required this.textDirection,
  });

  /// Year shown.
  final int year;

  /// Month shown, 1 to 12.
  final int month;

  /// First column, 1 (Monday) to 7 (Sunday).
  final int firstDayOfWeek;

  /// Whether a day gets a filled marker.
  final bool Function(DateTime day) isHighlighted;

  /// Changes whenever [isHighlighted] would return different results.
  final Object highlightVersion;

  /// Current day, drawn with an outline.
  final DateTime today;

  /// Day number style.
  final TextStyle textStyle;

  /// Marker colour.
  final Color accent;

  /// Number colour on a marker.
  final Color onAccent;

  /// Formats a day number.
  final String Function(int day) numberOf;

  /// Column order.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = Size(size.width / 7, size.height / 6);
    final fontSize = (cell.shortestSide * 0.62).clamp(6.0, 13.0);
    final lead = (DateTime(year, month).weekday - firstDayOfWeek + 7) % 7;
    final count = SmartCalendarMath.daysInMonth(year, month);
    final marker = Paint()..color = accent;
    final outline = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var day = 1; day <= count; day++) {
      final index = lead + day - 1;
      final column = textDirection == TextDirection.ltr
          ? index % 7
          : 6 - index % 7;
      final center = Offset(
        (column + 0.5) * cell.width,
        (index ~/ 7 + 0.5) * cell.height,
      );
      final date = DateTime(year, month, day);
      final highlighted = isHighlighted(date);
      final radius = cell.shortestSide * 0.48;
      if (highlighted) canvas.drawCircle(center, radius, marker);
      if (SmartCalendarMath.isSameDay(date, today)) {
        canvas.drawCircle(center, radius, outline);
      }
      final text = TextPainter(
        text: TextSpan(
          text: numberOf(day),
          style: textStyle.copyWith(
            fontSize: fontSize,
            color: highlighted ? onAccent : null,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, center - text.size.center(Offset.zero))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(MiniMonthPainter old) =>
      old.year != year ||
      old.month != month ||
      old.firstDayOfWeek != firstDayOfWeek ||
      old.highlightVersion != highlightVersion ||
      !SmartCalendarMath.isSameDay(old.today, today) ||
      old.textStyle != textStyle ||
      old.accent != accent ||
      old.onAccent != onAccent ||
      old.textDirection != textDirection;
}

/// Paints the squares of a heatmap, one column per week.
class HeatmapPainter extends CustomPainter {
  /// Creates the painter.
  HeatmapPainter({
    required this.levels,
    required this.colors,
    required this.cell,
    required this.gap,
    required this.selected,
    required this.outline,
    required this.textDirection,
  });

  /// Level of each day from the top-left, down each column; null leaves a gap.
  final List<int?> levels;

  /// Colour per level.
  final List<Color> colors;

  /// Square size.
  final double cell;

  /// Space between squares.
  final double gap;

  /// Index of the outlined day.
  final int? selected;

  /// Outline colour.
  final Color outline;

  /// Column order.
  final TextDirection textDirection;

  /// Position of the day at [index] in a heatmap of [size].
  static Rect rectOf(
    int index,
    Size size,
    double cell,
    double gap,
    TextDirection direction,
  ) {
    final left = index ~/ 7 * (cell + gap);
    return Rect.fromLTWH(
      direction == TextDirection.ltr ? left : size.width - left - cell,
      index % 7 * (cell + gap),
      cell,
      cell,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final radius = Radius.circular(cell * 0.24);
    for (final (index, level) in levels.indexed) {
      if (level == null) continue;
      final shape = RRect.fromRectAndRadius(
        rectOf(index, size, cell, gap, textDirection),
        radius,
      );
      canvas.drawRRect(shape, paint..color = colors[level]);
      if (index == selected) {
        canvas.drawRRect(
          shape.inflate(1),
          Paint()
            ..color = outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(HeatmapPainter old) =>
      !identical(old.levels, levels) ||
      !identical(old.colors, colors) ||
      old.cell != cell ||
      old.gap != gap ||
      old.selected != selected ||
      old.outline != outline ||
      old.textDirection != textDirection;
}
