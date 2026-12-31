import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../painters/clock_painters.dart';
import '../../utilities/smart_time_math.dart';
import '../common/smart_scope.dart';

/// The draggable dial of the analog time picker.
class SmartClockDial extends StatefulWidget {
  /// Creates a dial that edits the hour or the minute of [time].
  const SmartClockDial({
    super.key,
    required this.time,
    required this.editMinutes,
    required this.use24Hour,
    required this.minuteInterval,
    required this.onChanged,
    required this.onReleased,
  });

  /// Current time.
  final TimeOfDay time;

  /// Whether minutes are edited rather than hours.
  final bool editMinutes;

  /// Whether to show 0–23 on two rings.
  final bool use24Hour;

  /// Minute step.
  final int minuteInterval;

  /// Called while dragging.
  final ValueChanged<TimeOfDay> onChanged;

  /// Called when the finger lifts.
  final VoidCallback onReleased;

  @override
  State<SmartClockDial> createState() => _SmartClockDialState();
}

class _SmartClockDialState extends State<SmartClockDial> {
  static const double _outer = 0.82;
  static const double _inner = 0.54;
  // Unwrapped, so that the hand takes the short way round.
  late double _turns = _targetTurns;
  bool _focused = false;

  double get _targetTurns => widget.editMinutes
      ? widget.time.minute / 60
      : (widget.time.hour % 12) / 12;

  // On a 24-hour dial, 13–23 and 0 sit on the inner ring.
  bool get _onInnerRing =>
      !widget.editMinutes &&
      widget.use24Hour &&
      (widget.time.hour == 0 || widget.time.hour > 12);

  @override
  void didUpdateWidget(SmartClockDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    var delta = (_targetTurns - _turns) % 1;
    if (delta > 0.5) delta -= 1;
    _turns += delta;
  }

  void _handle(Offset position, Size size) {
    final offset = position - size.center(Offset.zero);
    if (offset.distance < 8) return;
    final turns = (offset.direction / (2 * math.pi) + 0.25) % 1;
    final TimeOfDay next;
    if (widget.editMinutes) {
      final step = widget.minuteInterval;
      final count = (60 / step).ceil();
      final minute = ((turns * 60 / step).round() % count) * step;
      next = widget.time.replacing(minute: minute);
    } else {
      final position = (turns * 12).round() % 12;
      final int hour;
      if (widget.use24Hour) {
        final inner =
            offset.distance < size.shortestSide / 2 * (_outer + _inner) / 2;
        hour = inner
            ? (position == 0 ? 0 : position + 12)
            : (position == 0 ? 12 : position);
      } else {
        hour = position + (widget.time.hour >= 12 ? 12 : 0);
      }
      next = widget.time.replacing(hour: hour);
    }
    if (next != widget.time) {
      SmartScopeData.of(context).selectionHaptic();
      widget.onChanged(next);
    }
  }

  TimeOfDay _stepped(int delta) {
    if (!widget.editMinutes) {
      return widget.time.replacing(hour: (widget.time.hour + delta) % 24);
    }
    final step = widget.minuteInterval;
    final last = (59 ~/ step) * step;
    var minute = widget.time.minute + delta * step;
    if (minute > last) minute = 0;
    if (minute < 0) minute = last;
    return widget.time.replacing(minute: minute);
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final l = scope.strings;
    final labels = <DialLabel>[
      if (widget.editMinutes)
        for (var i = 0; i < 12; i++)
          (text: l.number(i * 5, width: 2), turns: i / 12, radius: _outer)
      else ...[
        for (var i = 1; i <= 12; i++)
          (text: l.number(i), turns: i / 12, radius: _outer),
        if (widget.use24Hour)
          for (var i = 1; i <= 12; i++)
            (
              text: l.number((i + 12) % 24, width: 2),
              turns: i / 12,
              radius: _inner,
            ),
      ],
    ];
    String describe(TimeOfDay time) => l.formatTime(
      SmartTimeMath.toDateTime(time),
      use24Hour: widget.use24Hour,
    );

    return Semantics(
      container: true,
      label: widget.editMinutes ? l.minute : l.hour,
      value: describe(widget.time),
      increasedValue: describe(_stepped(1)),
      decreasedValue: describe(_stepped(-1)),
      onIncrease: () => widget.onChanged(_stepped(1)),
      onDecrease: () => widget.onChanged(_stepped(-1)),
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          switch (event.logicalKey) {
            case LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowRight:
              widget.onChanged(_stepped(1));
            case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowLeft:
              widget.onChanged(_stepped(-1));
            case LogicalKeyboardKey.enter || LogicalKeyboardKey.space:
              widget.onReleased();
            default:
              return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = constraints.biggest;
                  // Claims the gesture at once: the dial usually sits inside a
                  // scroll view or a draggable sheet.
                  return RawGestureDetector(
                    excludeFromSemantics: true,
                    gestures: {
                      _EagerPan:
                          GestureRecognizerFactoryWithHandlers<_EagerPan>(
                            _EagerPan.new,
                            (pan) => pan
                              ..onDown = ((d) => _handle(d.localPosition, size))
                              ..onUpdate = ((d) =>
                                  _handle(d.localPosition, size))
                              ..onEnd = ((_) => widget.onReleased()),
                          ),
                    },
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: _focused
                            ? Border.all(color: s.onSurface, width: 2)
                            : null,
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _turns),
                        duration: scope.animation.transition,
                        curve: scope.animation.transitionCurve,
                        builder: (context, turns, _) =>
                            TweenAnimationBuilder<double>(
                              tween: Tween(end: _onInnerRing ? _inner : _outer),
                              duration: scope.animation.transition,
                              builder: (context, radius, _) => CustomPaint(
                                painter: ClockDialPainter(
                                  labels: labels,
                                  turns: turns,
                                  handRadius: radius,
                                  background: s.fill,
                                  accent: s.primary,
                                  onAccent: s.onPrimary,
                                  textStyle: s.text(
                                    15,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                size: Size.infinite,
                              ),
                            ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
