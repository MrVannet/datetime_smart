import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../painters/calendar_painters.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_scope.dart';
import '../common/smart_scroll_behavior.dart';
import '../common/smart_surface.dart';

/// Activity per day as a grid of tinted squares, one column per week.
///
/// The selected day's value is written below the grid, so reading it does not
/// depend on colour. Arrow keys move the selection.
class SmartHeatmapCalendar extends StatefulWidget {
  /// Creates a heatmap from [startDate] to [endDate] (default: the past year).
  const SmartHeatmapCalendar({
    super.key,
    required this.values,
    this.startDate,
    this.endDate,
    this.maxValue,
    this.levels = 4,
    this.cellSize = 16,
    this.gap = 4,
    this.valueLabel,
    this.onDayTap,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  }) : assert(levels >= 1);

  /// Value of each day; missing days count as zero. Pass a new map to update.
  final Map<DateTime, num> values;

  /// First day.
  final DateTime? startDate;

  /// Last day.
  final DateTime? endDate;

  /// Value of the strongest tint; the largest value by default.
  final num? maxValue;

  /// Number of tints above zero.
  final int levels;

  /// Square size.
  final double cellSize;

  /// Space between squares.
  final double gap;

  /// Describes a value, such as "3 commits". The plain number by default.
  final String Function(num value)? valueLabel;

  /// Called with a tapped day and its value.
  final void Function(DateTime day, num value)? onDayTap;

  /// Whether to draw the style's container.
  final bool showSurface;

  /// Design style; inherited when null.
  final SmartDateTimeStyle? style;

  /// Language; inherited when null.
  final Locale? locale;

  /// Theme override; inherited when null.
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off; inherited when null.
  final bool? enableAnimation;

  /// Turns haptics on or off; inherited when null.
  final bool? enableHaptics;

  @override
  State<SmartHeatmapCalendar> createState() => _SmartHeatmapCalendarState();
}

class _SmartHeatmapCalendarState extends State<SmartHeatmapCalendar> {
  late Map<int, num> _values = _index();
  int? _selected;
  bool _focused = false;

  // Cached so that selecting a day does not rebuild a year of levels.
  Object? _levelsKey;
  List<int?> _levels = const [];
  Object? _colorsKey;
  List<Color> _colors = const [];

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  Map<int, num> _index() => {
    for (final entry in widget.values.entries) _key(entry.key): entry.value,
  };

  @override
  void didUpdateWidget(SmartHeatmapCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values != widget.values) _values = _index();
  }

  DateTime get _end =>
      SmartCalendarMath.dateOnly(widget.endDate ?? clock.now());

  DateTime get _start => SmartCalendarMath.dateOnly(
    widget.startDate ??
        SmartCalendarMath.addDays(SmartCalendarMath.addMonths(_end, -12), 1),
  );

  num _valueOf(DateTime day) => _values[_key(day)] ?? 0;

  @override
  Widget build(BuildContext context) => SmartScope(
    style: widget.style,
    locale: widget.locale,
    theme: widget.theme,
    enableAnimation: widget.enableAnimation,
    enableHaptics: widget.enableHaptics,
    child: Builder(
      builder: (context) {
        final content = _buildContent(context, SmartScopeData.of(context));
        return widget.showSurface ? SmartSurface(child: content) : content;
      },
    ),
  );

  Widget _buildContent(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final start = _start;
    final end = _end;
    final lead = (start.weekday - scope.firstDayOfWeek + 7) % 7;
    final origin = SmartCalendarMath.addDays(start, -lead);
    final days = SmartCalendarMath.daysBetween(start, end) + 1;
    final cells = lead + days;
    final weeks = (cells / 7).ceil();
    final pitch = widget.cellSize + widget.gap;
    final direction = Directionality.of(context);

    final levelsKey = (origin, cells, _values, widget.maxValue, widget.levels);
    if (_levelsKey != levelsKey) {
      _levelsKey = levelsKey;
      final peak = widget.maxValue ?? _values.values.fold<num>(0, math.max);
      _levels = [
        for (var i = 0; i < cells; i++)
          if (i < lead)
            null
          else if (_valueOf(SmartCalendarMath.addDays(origin, i)) case final v
              when v > 0 && peak > 0)
            (v / peak * widget.levels).ceil().clamp(1, widget.levels)
          else
            0,
      ];
    }
    final colorsKey = (s.primary, s.fill, widget.levels);
    if (_colorsKey != colorsKey) {
      _colorsKey = colorsKey;
      _colors = [
        s.fill,
        for (var i = 1; i <= widget.levels; i++)
          s.primary.withValues(alpha: 0.2 + 0.8 * i / widget.levels),
      ];
    }

    DateTime dayAt(int index) => SmartCalendarMath.addDays(origin, index);
    String describe(int index) {
      final value = _valueOf(dayAt(index));
      final text = widget.valueLabel?.call(value) ?? l.localizeDigits('$value');
      return '${l.formatDate(dayAt(index))}: $text';
    }

    void choose(int index) {
      if (index < lead || index >= cells) return;
      scope.selectionHaptic();
      setState(() => _selected = index);
      widget.onDayTap?.call(dayAt(index), _valueOf(dayAt(index)));
    }

    final gridSize = Size(weeks * pitch - widget.gap, 7 * pitch - widget.gap);
    final forward = direction == TextDirection.ltr ? 7 : -7;
    final current = _selected ?? cells - 1;
    final grid = Semantics(
      container: true,
      label: '${l.formatDate(start)} – ${l.formatDate(end)}',
      value: describe(current),
      increasedValue: current + 1 < cells ? describe(current + 1) : null,
      decreasedValue: current - 1 >= lead ? describe(current - 1) : null,
      onIncrease: current + 1 < cells ? () => choose(current + 1) : null,
      onDecrease: current - 1 >= lead ? () => choose(current - 1) : null,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          final delta = switch (event.logicalKey) {
            LogicalKeyboardKey.arrowUp => -1,
            LogicalKeyboardKey.arrowDown => 1,
            LogicalKeyboardKey.arrowLeft => -forward,
            LogicalKeyboardKey.arrowRight => forward,
            _ => 0,
          };
          if (delta == 0) return KeyEventResult.ignored;
          choose(current + delta);
          return KeyEventResult.handled;
        },
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapUp: (details) {
            final x = direction == TextDirection.ltr
                ? details.localPosition.dx
                : gridSize.width - details.localPosition.dx;
            choose(
              x ~/ pitch * 7 + (details.localPosition.dy ~/ pitch).clamp(0, 6),
            );
          },
          child: RepaintBoundary(
            child: CustomPaint(
              size: gridSize,
              painter: HeatmapPainter(
                levels: _levels,
                colors: _colors,
                cell: widget.cellSize,
                gap: widget.gap,
                selected: _selected ?? (_focused ? current : null),
                outline: s.onSurface,
                textDirection: direction,
              ),
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScrollConfiguration(
          behavior: const SmartScrollBehavior(),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // Opens at the most recent week.
            reverse: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MonthLabels(
                  origin: origin,
                  weeks: weeks,
                  pitch: pitch,
                  start: start,
                ),
                const SizedBox(height: 4),
                // Leaves room for the selection outline.
                Padding(padding: const EdgeInsets.all(2), child: grid),
              ],
            ),
          ),
        ),
        SizedBox(height: s.tokens.spaceSm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: s.tokens.spaceMd,
          children: [
            ExcludeSemantics(
              child: Text(
                _selected == null ? '' : describe(_selected!),
                style: s.caption,
              ),
            ),
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.less, style: s.text(11, color: s.muted)),
                  for (final color in _colors)
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  Text(l.more, style: s.text(11, color: s.muted)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MonthLabels extends StatelessWidget {
  const _MonthLabels({
    required this.origin,
    required this.weeks,
    required this.pitch,
    required this.start,
  });

  final DateTime origin;
  final int weeks;
  final double pitch;
  final DateTime start;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    final l = SmartScope.stringsOf(context);
    final labels = <(int, String)>[];
    var last = -1;
    for (var week = 0; week < weeks; week++) {
      final day = SmartCalendarMath.addDays(origin, week * 7);
      final month = (day.isBefore(start) ? start : day).month;
      if (month != last) {
        // Too close to the previous label: replace it.
        if (labels.isNotEmpty && week - labels.last.$1 < 3) labels.removeLast();
        labels.add((week, l.shortMonths[month - 1]));
        last = month;
      }
    }
    return ExcludeSemantics(
      child: SizedBox(
        width: weeks * pitch,
        height: MediaQuery.textScalerOf(context).scale(11) * 1.6,
        child: Stack(
          children: [
            for (final (week, label) in labels)
              PositionedDirectional(
                start: week * pitch,
                child: Text(label, style: s.text(11, color: s.muted)),
              ),
          ],
        ),
      ),
    );
  }
}
