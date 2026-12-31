import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../enums/smart_enums.dart';
import '../../painters/calendar_painters.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';

/// All twelve months of a year at a glance.
class SmartYearCalendar extends StatefulWidget {
  /// Creates a year calendar.
  const SmartYearCalendar({
    super.key,
    this.initialYear,
    this.firstYear = 1900,
    this.lastYear = 2100,
    this.highlightedDates = const {},
    this.onMonthTap,
    this.onYearChanged,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  }) : assert(firstYear <= lastYear);

  /// Year shown first; the current one by default.
  final int? initialYear;

  /// First year that can be shown.
  final int firstYear;

  /// Last year that can be shown.
  final int lastYear;

  /// Dates with a filled marker. Pass a new set to change them.
  final Set<DateTime> highlightedDates;

  /// Called with the first day of a tapped month.
  final ValueChanged<DateTime>? onMonthTap;

  /// Called when another year is shown.
  final ValueChanged<int>? onYearChanged;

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
  State<SmartYearCalendar> createState() => _SmartYearCalendarState();
}

class _SmartYearCalendarState extends State<SmartYearCalendar> {
  late int _year = (widget.initialYear ?? clock.now().year).clamp(
    widget.firstYear,
    widget.lastYear,
  );
  bool _back = false;
  late Set<int> _highlighted = _keys();

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  Set<int> _keys() => {for (final d in widget.highlightedDates) _key(d)};

  @override
  void didUpdateWidget(SmartYearCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlightedDates != widget.highlightedDates) {
      _highlighted = _keys();
    }
    if (oldWidget.initialYear != widget.initialYear &&
        widget.initialYear != null) {
      _year = widget.initialYear!;
    }
  }

  void _move(int delta) {
    setState(() {
      _back = delta < 0;
      _year += delta;
    });
    widget.onYearChanged?.call(_year);
  }

  @override
  Widget build(BuildContext context) => SmartScope(
    style: widget.style,
    locale: widget.locale,
    theme: widget.theme,
    enableAnimation: widget.enableAnimation,
    enableHaptics: widget.enableHaptics,
    child: Builder(
      builder: (context) {
        final scope = SmartScopeData.of(context);
        final l = scope.strings;
        final ltr = Directionality.of(context) == TextDirection.ltr;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SmartIconButton(
                  icon: ltr
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  label: l.previousYear,
                  onPressed: _year > widget.firstYear ? () => _move(-1) : null,
                ),
                Expanded(
                  child: Center(
                    child: SmartAnimatedDigits(
                      l.number(_year),
                      style: scope.style.text(22, weight: FontWeight.w700),
                    ),
                  ),
                ),
                SmartIconButton(
                  icon: ltr
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  label: l.nextYear,
                  onPressed: _year < widget.lastYear ? () => _move(1) : null,
                ),
              ],
            ),
            ClipRect(
              child: SmartSharedAxisSwitcher(
                reverse: _back,
                child: KeyedSubtree(
                  key: ValueKey(_year),
                  child: _buildMonths(scope, _year),
                ),
              ),
            ),
          ],
        );
        return widget.showSurface ? SmartSurface(child: content) : content;
      },
    ),
  );

  Widget _buildMonths(SmartScopeData scope, int year) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = switch (constraints.maxWidth) {
        >= 900 => 6,
        >= 600 => 4,
        >= 300 => 3,
        _ => 2,
      };
      final today = clock.now();
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var start = 1; start <= 12; start += columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var month = start; month < start + columns; month++)
                  Expanded(child: _buildMonth(scope, year, month, today)),
              ],
            ),
        ],
      );
    },
  );

  Widget _buildMonth(
    SmartScopeData scope,
    int year,
    int month,
    DateTime today,
  ) {
    final s = scope.style;
    final l = scope.strings;
    final date = DateTime(year, month);
    final current = today.year == year && today.month == month;
    Widget content(bool hovered) => Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: hovered ? s.primaryTint : null,
        borderRadius: BorderRadius.circular(s.controlRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.shortMonths[month - 1],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: s.text(
              13,
              weight: FontWeight.w700,
              color: current ? s.primary : s.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          AspectRatio(
            aspectRatio: 7 / 6,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: MiniMonthPainter(
                  year: year,
                  month: month,
                  firstDayOfWeek: scope.firstDayOfWeek,
                  isHighlighted: (day) => _highlighted.contains(_key(day)),
                  highlightVersion: _highlighted,
                  today: today,
                  textStyle: s.text(10),
                  accent: s.primary,
                  onAccent: s.onPrimary,
                  numberOf: l.number,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final label = l.format(date, l.monthYearPattern);
    return widget.onMonthTap == null
        ? Semantics(label: label, excludeSemantics: true, child: content(false))
        : SmartTappable(
            onTap: () => widget.onMonthTap!(date),
            semanticLabel: label,
            builder: (context, state) => content(state.hovered),
          );
  }
}
