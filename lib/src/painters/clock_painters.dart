import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paints an analog clock face with hands.
class AnalogClockPainter extends CustomPainter {
  /// Creates the painter for [time].
  AnalogClockPainter({
    required this.time,
    required this.face,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.numerals,
    required this.numeralStyle,
    this.showSeconds = true,
    this.smoothSeconds = false,
  });

  /// Time shown.
  final DateTime time;

  /// Face fill.
  final Color face;

  /// Hour and minute hand colour.
  final Color ink;

  /// Minor tick colour.
  final Color muted;

  /// Second hand colour.
  final Color accent;

  /// Labels for 1 to 12, or empty for ticks only.
  final List<String> numerals;

  /// Style of [numerals]; the size is derived from the clock.
  final TextStyle numeralStyle;

  /// Whether to draw the second hand.
  final bool showSeconds;

  /// Whether the second hand sweeps instead of ticking.
  final bool smoothSeconds;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = face);

    final tick = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      tick
        ..color = major ? ink : muted
        ..strokeWidth = radius * (major ? 0.022 : 0.010);
      final direction = Offset.fromDirection(i * math.pi / 30 - math.pi / 2);
      canvas.drawLine(
        center + direction * radius * (major ? 0.86 : 0.90),
        center + direction * radius * 0.94,
        tick,
      );
    }
    for (final (i, label) in numerals.indexed) {
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: numeralStyle.copyWith(fontSize: radius * 0.16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final at =
          center +
          Offset.fromDirection((i + 1) * math.pi / 6 - math.pi / 2) *
              radius *
              0.71;
      text
        ..paint(canvas, at - text.size.center(Offset.zero))
        ..dispose();
    }

    final seconds =
        time.second + (smoothSeconds ? time.millisecond / 1000 : 0.0);
    final minutes = time.minute + seconds / 60;
    final hours = time.hour % 12 + minutes / 60;
    void hand(double turns, double length, double width, Color color) {
      final direction = Offset.fromDirection(turns * 2 * math.pi - math.pi / 2);
      canvas.drawLine(
        center - direction * radius * 0.08,
        center + direction * radius * length,
        Paint()
          ..color = color
          ..strokeWidth = radius * width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand(hours / 12, 0.46, 0.055, ink);
    hand(minutes / 60, 0.68, 0.036, ink);
    if (showSeconds) hand(seconds / 60, 0.78, 0.014, accent);
    canvas
      ..drawCircle(center, radius * 0.055, Paint()..color = accent)
      ..drawCircle(center, radius * 0.022, Paint()..color = face);
  }

  @override
  bool shouldRepaint(AnalogClockPainter old) =>
      old.time != time ||
      old.face != face ||
      old.ink != ink ||
      old.muted != muted ||
      old.accent != accent ||
      old.numerals != numerals ||
      old.showSeconds != showSeconds;
}

/// One number on a [ClockDialPainter].
typedef DialLabel = ({String text, double turns, double radius});

/// Paints the dial of the analog time picker.
class ClockDialPainter extends CustomPainter {
  /// Creates the painter.
  ClockDialPainter({
    required this.labels,
    required this.turns,
    required this.handRadius,
    required this.background,
    required this.accent,
    required this.onAccent,
    required this.textStyle,
  });

  /// Numbers on the dial.
  final List<DialLabel> labels;

  /// Hand position; 0 is twelve o'clock.
  final double turns;

  /// Hand length relative to the dial radius.
  final double handRadius;

  /// Dial fill.
  final Color background;

  /// Hand colour.
  final Color accent;

  /// Text under the hand's knob.
  final Color onAccent;

  /// Number style.
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final paint = Paint()..color = background;
    canvas.drawCircle(center, radius, paint);

    final knob =
        center +
        Offset.fromDirection(turns * 2 * math.pi - math.pi / 2) *
            radius *
            handRadius;
    final knobRadius = radius * 0.155;
    paint
      ..color = accent
      ..strokeWidth = 2;
    canvas
      ..drawLine(center, knob, paint)
      ..drawCircle(center, 4, paint)
      ..drawCircle(knob, knobRadius, paint);

    void drawLabels(Color color) {
      for (final label in labels) {
        final text = TextPainter(
          text: TextSpan(
            text: label.text,
            style: textStyle.copyWith(
              color: color,
              fontSize: radius * (label.radius < 0.7 ? 0.105 : 0.125),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final at =
            center +
            Offset.fromDirection(label.turns * 2 * math.pi - math.pi / 2) *
                radius *
                label.radius;
        text
          ..paint(canvas, at - text.size.center(Offset.zero))
          ..dispose();
      }
    }

    drawLabels(textStyle.color!);
    // Redraw inside the knob so the covered number changes colour with it.
    canvas
      ..save()
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: knob, radius: knobRadius)),
      );
    drawLabels(onAccent);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ClockDialPainter old) =>
      old.turns != turns ||
      old.handRadius != handRadius ||
      old.labels != labels ||
      old.background != background ||
      old.accent != accent ||
      old.onAccent != onAccent ||
      old.textStyle != textStyle;
}

/// Paints a circular progress ring.
class ProgressRingPainter extends CustomPainter {
  /// Creates the painter; [progress] is read on every repaint.
  ProgressRingPainter({
    required this.progress,
    required this.track,
    required this.color,
    required this.strokeWidth,
    this.endColor,
    super.repaint,
  });

  /// Returns the filled fraction, from 0 to 1.
  final double Function() progress;

  /// Unfilled colour.
  final Color track;

  /// Filled colour.
  final Color color;

  /// Second colour of a gradient ring.
  final Color? endColor;

  /// Ring width.
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    canvas.drawOval(rect, paint);
    final value = progress().clamp(0.0, 1.0);
    if (value <= 0) return;
    paint
      ..strokeCap = StrokeCap.round
      ..color = color;
    if (endColor != null) {
      paint.shader = LinearGradient(colors: [color, endColor!])
          .createShader(rect);
    }
    canvas.drawArc(rect, -math.pi / 2, value * 2 * math.pi, false, paint);
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) =>
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth ||
      old.endColor != endColor ||
      old.progress != progress;
}
