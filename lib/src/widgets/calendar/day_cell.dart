import 'package:material_ui/material_ui.dart';

import '../../models/smart_calendar_event.dart';
import '../common/smart_scope.dart';

/// Everything known about a day when it is drawn.
@immutable
class SmartDayDetails {
  /// Creates day details.
  const SmartDayDetails({
    required this.date,
    this.isSelected = false,
    this.isInRange = false,
    this.isRangeStart = false,
    this.isRangeEnd = false,
    this.isToday = false,
    this.isEnabled = true,
    this.isOutside = false,
    this.isFocused = false,
    this.subtitle,
    this.events = const [],
  });

  /// The day.
  final DateTime date;

  /// Selected, or an end of the range.
  final bool isSelected;

  /// Inside the range, including its ends.
  final bool isInRange;

  /// First day of the range.
  final bool isRangeStart;

  /// Last day of the range.
  final bool isRangeEnd;

  /// The current day.
  final bool isToday;

  /// Can be selected.
  final bool isEnabled;

  /// Belongs to a neighbouring month.
  final bool isOutside;

  /// Has keyboard focus.
  final bool isFocused;

  /// Small text below the number, such as a price.
  final String? subtitle;

  /// Events on this day.
  final List<SmartCalendarEvent> events;
}

/// Replaces the content of a day cell. The indicator, gestures and semantics
/// are still handled by the calendar.
typedef SmartDayBuilder = Widget Function(
  BuildContext context,
  SmartDayDetails day,
);

/// One day in a month or week grid.
class SmartDayCell extends StatefulWidget {
  /// Creates a cell.
  const SmartDayCell({
    super.key,
    required this.day,
    required this.onTap,
    this.onHover,
    this.builder,
    this.weekdayLabel,
    this.isRowStart = false,
    this.isRowEnd = false,
  });

  /// What to draw.
  final SmartDayDetails day;

  /// Called on tap when enabled.
  final VoidCallback onTap;

  /// Called when a mouse enters.
  final VoidCallback? onHover;

  /// Custom content.
  final SmartDayBuilder? builder;

  /// Weekday name shown above the number in week strips.
  final String? weekdayLabel;

  /// First cell of a week row; the range band is rounded there.
  final bool isRowStart;

  /// Last cell of a week row; the range band is rounded there.
  final bool isRowEnd;

  @override
  State<SmartDayCell> createState() => _SmartDayCellState();
}

class _SmartDayCellState extends State<SmartDayCell> {
  bool _hovered = false;
  bool _pressed = false;

  void _tap() {
    SmartScopeData.of(context).selectionHaptic();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final l = scope.strings;
    final motion = scope.animation;
    final day = widget.day;
    final band = day.isInRange && !(day.isRangeStart && day.isRangeEnd);

    final color = day.isSelected
        ? s.onPrimary
        : day.isEnabled && !day.isOutside
        ? s.onSurface
        : s.muted.withValues(alpha: s.highContrast ? 1 : s.muted.a * 0.7);

    final content =
        widget.builder?.call(context, day) ??
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.weekdayLabel case final label?)
                Text(label, style: s.text(12, color: color)),
              Text(
                l.number(day.date.day),
                style: s
                    .text(
                      15,
                      color: color,
                      weight: day.isSelected || day.isToday
                          ? FontWeight.w700
                          : FontWeight.w500,
                    )
                    .copyWith(
                      height: 1.2,
                      // Disabled days are also struck through, so they do not
                      // depend on colour.
                      decoration: day.isEnabled
                          ? TextDecoration.none
                          : TextDecoration.lineThrough,
                      decorationColor: color,
                    ),
              ),
              if (day.subtitle case final text?)
                Text(text, style: s.text(10, color: color)),
              if (day.events.isNotEmpty)
                _EventDots(events: day.events, color: color, day: day),
            ],
          ),
        );

    return Semantics(
      container: true,
      button: true,
      enabled: day.isEnabled,
      selected: day.isSelected || day.isInRange,
      label: [
        l.formatFullDate(day.date),
        if (day.isToday) l.today,
        ?day.subtitle,
        if (day.events.isNotEmpty) l.events(day.events.length),
      ].join(', '),
      hint: day.isEnabled ? null : l.unavailable,
      excludeSemantics: true,
      onTap: day.isEnabled ? _tap : null,
      child: MouseRegion(
        cursor: day.isEnabled ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (_) {
          setState(() => _hovered = true);
          widget.onHover?.call();
        },
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: day.isEnabled ? _tap : null,
          onTapDown: day.isEnabled
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The band runs edge to edge between days and is inset at the
              // ends of the range.
              Positioned.fill(
                top: 4,
                bottom: 4,
                child: AnimatedOpacity(
                  opacity: band ? 1 : 0,
                  duration: motion.transition,
                  child: LayoutBuilder(
                    builder: (context, constraints) => Container(
                      margin: EdgeInsetsDirectional.only(
                        start: day.isRangeStart ? constraints.maxWidth / 2 : 0,
                        end: day.isRangeEnd ? constraints.maxWidth / 2 : 0,
                      ),
                      decoration: BoxDecoration(
                        color: s.primaryTint,
                        borderRadius: BorderRadiusDirectional.horizontal(
                          start: Radius.circular(
                            widget.isRowStart ? s.cellRadius : 0,
                          ),
                          end: Radius.circular(
                            widget.isRowEnd ? s.cellRadius : 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(3),
                child: AnimatedScale(
                  scale: day.isSelected
                      ? (_pressed && motion.enabled ? motion.pressScale : 1)
                      : 0,
                  duration: motion.selection,
                  curve: day.isSelected ? motion.springCurve : Curves.easeOut,
                  child: _indicator(
                    BoxDecoration(
                      gradient: s.selection().gradient,
                      color: s.selection().color,
                      boxShadow: s.selection().boxShadow,
                      border: s.selection().border,
                      borderRadius: BorderRadius.circular(s.cellRadius),
                    ),
                  ),
                ),
              ),
              if (!day.isSelected && day.isEnabled && (_hovered || day.isToday))
                Padding(
                  padding: const EdgeInsets.all(3),
                  child: _indicator(
                    BoxDecoration(
                      color: _hovered ? s.primaryTint : null,
                      border: day.isToday
                          ? Border.all(color: s.primary, width: 1.5)
                          : null,
                      borderRadius: BorderRadius.circular(s.cellRadius),
                    ),
                  ),
                ),
              if (day.isFocused)
                _indicator(
                  BoxDecoration(
                    border: Border.all(color: s.onSurface, width: 2),
                    borderRadius: BorderRadius.circular(s.cellRadius),
                  ),
                ),
              Padding(padding: const EdgeInsets.all(4), child: content),
            ],
          ),
        ),
      ),
    );
  }

  // Month cells get a square indicator; tall strip cells fill their height.
  Widget _indicator(BoxDecoration decoration) {
    final box = DecoratedBox(
      decoration: decoration,
      child: const SizedBox.expand(),
    );
    return widget.weekdayLabel == null && widget.day.subtitle == null
        ? AspectRatio(aspectRatio: 1, child: box)
        : box;
  }
}

class _EventDots extends StatelessWidget {
  const _EventDots({
    required this.events,
    required this.color,
    required this.day,
  });

  final List<SmartCalendarEvent> events;
  final Color color;
  final SmartDayDetails day;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final event in events.take(3))
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: day.isSelected ? color : event.color ?? s.primary,
            ),
          ),
      ],
    );
  }
}
