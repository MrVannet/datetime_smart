import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../constants/smart_defaults.dart';
import '../../controllers/smart_calendar_controller.dart';
import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_calendar_event.dart';
import '../../models/smart_date_constraints.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';
import '../common/smart_scroll_behavior.dart';
import '../common/smart_surface.dart';
import 'day_cell.dart';
import 'month_year_grids.dart';

/// Returns the events of a day.
typedef SmartEventLoader = List<SmartCalendarEvent> Function(DateTime day);

/// The calendar engine behind every month-based component.
///
/// Supports single, multiple and range selection, swiping, month and year
/// zoom, event markers, mouse hover and full keyboard control:
///
/// * arrow keys move by a day or a week,
/// * Home and End go to the ends of the week,
/// * Page Up and Page Down change the month,
/// * Enter and Space select.
class SmartCalendar extends StatefulWidget {
  /// Creates a calendar.
  const SmartCalendar({
    super.key,
    this.controller,
    this.selectionMode = SmartCalendarSelectionMode.single,
    this.constraints,
    this.onSelectionChanged,
    this.onDayTap,
    this.onMonthChanged,
    this.eventLoader,
    this.dayBuilder,
    this.daySubtitle,
    this.maxSelection,
    this.minRangeDays = 1,
    this.maxRangeDays,
    this.rangePredicate,
    this.monthsVisible = 1,
    this.showWeekNumbers = false,
    this.showOutsideDays = true,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  }) : assert(monthsVisible == 1 || monthsVisible == 2);

  /// External controller, owned by the caller.
  final SmartCalendarController? controller;

  /// How taps change the selection.
  final SmartCalendarSelectionMode selectionMode;

  /// Which days can be selected.
  final SmartDateConstraints? constraints;

  /// Called after the user changes the selection.
  final ValueChanged<SmartCalendarSelection>? onSelectionChanged;

  /// Called for every tap on an enabled day.
  final ValueChanged<DateTime>? onDayTap;

  /// Called with the first day of the month that became visible.
  final ValueChanged<DateTime>? onMonthChanged;

  /// Supplies event markers.
  final SmartEventLoader? eventLoader;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Small text below each day number.
  final String? Function(DateTime day)? daySubtitle;

  /// Most dates selectable in multiple mode.
  final int? maxSelection;

  /// Fewest days in a range, counting both ends.
  final int minRangeDays;

  /// Most days in a range, counting both ends.
  final int? maxRangeDays;

  /// Decides whether a range may be selected.
  ///
  /// By default no day in the range may be disabled. A custom predicate may
  /// also accept a disabled end day, as for a hotel check-out.
  final bool Function(DateTime start, DateTime end)? rangePredicate;

  /// Shows one or two months side by side.
  final int monthsVisible;

  /// Shows ISO week numbers.
  final bool showWeekNumbers;

  /// Shows days of neighbouring months.
  final bool showOutsideDays;

  /// Whether to draw the style's container behind the calendar.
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
  State<SmartCalendar> createState() => _SmartCalendarState();
}

class _SmartCalendarState extends State<SmartCalendar> {
  SmartCalendarController? _ownController;
  SmartCalendarController get _controller =>
      widget.controller ?? (_ownController ??= SmartCalendarController());

  late SmartDateConstraints _limits;
  late DateTime _firstMonth;
  late int _monthCount;
  late PageController _pages;
  late DateTime _shownMonth;
  final FocusNode _focus = FocusNode(debugLabel: 'SmartCalendar');

  DateTime? _focusedDay;
  DateTime? _hoveredDay;
  int _programmaticScrolls = 0;

  @override
  void initState() {
    super.initState();
    _applyLimits();
    _controller.addListener(_onControllerChanged);
    _focus.addListener(_onFocusChanged);
  }

  void _applyLimits() {
    _limits = widget.constraints ?? SmartDateConstraints();
    _firstMonth = DateTime(_limits.firstDate.year, _limits.firstDate.month);
    _monthCount =
        SmartCalendarMath.monthsBetween(_firstMonth, _limits.lastDate) + 1;
    _shownMonth = _monthAt(_indexOf(_controller.displayedMonth));
    _pages = PageController(
      initialPage: _indexOf(_shownMonth),
      viewportFraction: 1 / widget.monthsVisible,
    );
  }

  int get _lastIndex => math.max(0, _monthCount - widget.monthsVisible);

  int _indexOf(DateTime month) =>
      SmartCalendarMath.monthsBetween(_firstMonth, month).clamp(0, _lastIndex);

  DateTime _monthAt(int index) =>
      DateTime(_firstMonth.year, _firstMonth.month + index);

  @override
  void didUpdateWidget(SmartCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _onControllerChanged,
      );
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_onControllerChanged);
    }
    final next = widget.constraints ?? SmartDateConstraints();
    final boundsChanged =
        next.firstDate != _limits.firstDate ||
        next.lastDate != _limits.lastDate ||
        oldWidget.monthsVisible != widget.monthsVisible;
    if (boundsChanged) {
      final old = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      _applyLimits();
    } else {
      _limits = next;
      if (oldWidget.controller != widget.controller) _syncPage();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _ownController?.dispose();
    _pages.dispose();
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      if (_focus.hasFocus) _focusedDay ??= _initialFocus();
    });
  }

  DateTime _initialFocus() {
    final selected = _controller.selection.date;
    final month = _shownMonth;
    if (selected != null &&
        SmartCalendarMath.monthsBetween(month, selected) == 0) {
      return selected;
    }
    final now = clock.now();
    if (SmartCalendarMath.monthsBetween(month, now) == 0) {
      return _limits.clamp(SmartCalendarMath.dateOnly(now));
    }
    return _limits.clamp(month);
  }

  void _onControllerChanged() {
    _syncPage();
    setState(() {});
  }

  void _syncPage() {
    final target = _monthAt(_indexOf(_controller.displayedMonth));
    if (target == _shownMonth) return;
    final distance = SmartCalendarMath.monthsBetween(_shownMonth, target).abs();
    _shownMonth = target;
    if (_focusedDay != null &&
        SmartCalendarMath.monthsBetween(target, _focusedDay!) != 0) {
      _focusedDay = null;
      if (_focus.hasFocus) _focusedDay = _initialFocus();
    }
    widget.onMonthChanged?.call(target);
    if (!_pages.hasClients) {
      _pages.dispose();
      _pages = PageController(
        initialPage: _indexOf(target),
        viewportFraction: 1 / widget.monthsVisible,
      );
      return;
    }
    final motion = _motion;
    if (distance <= 2 && motion.enabled) {
      unawaited(_animateTo(_indexOf(target), motion.transition));
    } else {
      _programmaticScrolls++;
      _pages.jumpToPage(_indexOf(target));
      _programmaticScrolls--;
    }
  }

  Future<void> _animateTo(int page, Duration duration) async {
    _programmaticScrolls++;
    await _pages.animateToPage(
      page,
      duration: duration,
      curve: _motion.transitionCurve,
    );
    _programmaticScrolls--;
  }

  // Set by the builder below the scope, which knows the resolved motion.
  late var _motion = SmartScope.animationOf(context);

  void _onPageChanged(int index) {
    if (_programmaticScrolls > 0) return;
    final month = _monthAt(index);
    if (month == _shownMonth) return;
    _shownMonth = month;
    _focusedDay = null;
    widget.onMonthChanged?.call(month);
    _controller.displayedMonth = month;
  }

  bool _isEnabled(DateTime day) {
    if (_limits.isSelectable(day)) return true;
    final predicate = widget.rangePredicate;
    final selection = _controller.selection;
    return predicate != null &&
        selection.isPending &&
        _limits.isInBounds(day) &&
        SmartCalendarMath.daysBetween(selection.start!, day) > 0 &&
        predicate(selection.start!, day);
  }

  bool _isRangeAllowed(DateTime start, DateTime end) {
    final days = SmartCalendarMath.daysBetween(start, end) + 1;
    return days >= widget.minRangeDays &&
        days <= (widget.maxRangeDays ?? days) &&
        (widget.rangePredicate ?? _limits.isRangeSelectable)(start, end);
  }

  void _tap(DateTime day) {
    if (!_isEnabled(day)) return;
    _focusedDay = day;
    widget.onDayTap?.call(day);
    final current = _controller.selection;
    final SmartCalendarSelection next;
    switch (widget.selectionMode) {
      case SmartCalendarSelectionMode.none:
        setState(() {});
        return;
      case SmartCalendarSelectionMode.single:
        next = SmartCalendarSelection.single(day);
      case SmartCalendarSelectionMode.multiple:
        if (current.isSelected(day)) {
          next = SmartCalendarSelection.multiple(
            current.dates.where((d) => !SmartCalendarMath.isSameDay(d, day)),
          );
        } else if (current.dates.length >=
            (widget.maxSelection ?? double.infinity)) {
          return;
        } else {
          next = SmartCalendarSelection.multiple([...current.dates, day]);
        }
      case SmartCalendarSelectionMode.range:
        final start = current.start;
        if (current.isPending &&
            SmartCalendarMath.daysBetween(start!, day) >= 0 &&
            _isRangeAllowed(start, day)) {
          next = SmartCalendarSelection.range(start, day);
        } else if (_limits.isSelectable(day)) {
          next = SmartCalendarSelection.range(day);
        } else {
          return;
        }
    }
    _controller.selection = next;
    // A tap on a neighbouring month's day brings that month into view, unless
    // two months are shown and it is already visible.
    final offset = SmartCalendarMath.monthsBetween(_shownMonth, day);
    if (offset < 0 || offset >= widget.monthsVisible) _controller.goTo(day);
    widget.onSelectionChanged?.call(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _controller.view != SmartCalendarView.day) {
      return KeyEventResult.ignored;
    }
    final day = _focusedDay ?? _initialFocus();
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final weekStart = SmartCalendarMath.startOfWeek(day, _firstDayOfWeek);
    final DateTime next;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        next = SmartCalendarMath.addDays(day, -forward);
      case LogicalKeyboardKey.arrowRight:
        next = SmartCalendarMath.addDays(day, forward);
      case LogicalKeyboardKey.arrowUp:
        next = SmartCalendarMath.addDays(day, -7);
      case LogicalKeyboardKey.arrowDown:
        next = SmartCalendarMath.addDays(day, 7);
      case LogicalKeyboardKey.home:
        next = weekStart;
      case LogicalKeyboardKey.end:
        next = SmartCalendarMath.addDays(weekStart, 6);
      case LogicalKeyboardKey.pageUp:
        next = SmartCalendarMath.addMonths(day, -1);
      case LogicalKeyboardKey.pageDown:
        next = SmartCalendarMath.addMonths(day, 1);
      case LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.space ||
          LogicalKeyboardKey.numpadEnter:
        if (event is KeyDownEvent) _tap(day);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
    setState(() => _focusedDay = _limits.clamp(next));
    final offset = SmartCalendarMath.monthsBetween(_shownMonth, _focusedDay!);
    if (offset < 0) {
      _controller.goTo(_focusedDay!);
    } else if (offset >= widget.monthsVisible) {
      _controller.goTo(
        SmartCalendarMath.addMonths(_focusedDay!, 1 - widget.monthsVisible),
      );
    }
    return KeyEventResult.handled;
  }

  int _firstDayOfWeek = DateTime.monday;

  double _rowHeight(BuildContext context) {
    final text = MediaQuery.textScalerOf(context).scale(15) * 1.3;
    final extra = widget.daySubtitle != null ? 8.0 : 0.0;
    return math.max(kSmartMinTouchTarget, text + 18) + extra;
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
        _firstDayOfWeek = scope.firstDayOfWeek;
        _motion = scope.animation;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(scope),
            const SizedBox(height: 4),
            SmartSharedAxisSwitcher(
              axis: SmartSharedAxis.scaled,
              child: KeyedSubtree(
                key: ValueKey(_controller.view),
                child: _buildView(context, scope),
              ),
            ),
          ],
        );
        if (!widget.showSurface) return content;
        return Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: kSmartPickerMaxWidth * widget.monthsVisible,
            ),
            child: SmartSurface(child: content),
          ),
        );
      },
    ),
  );

  Widget _buildHeader(SmartScopeData scope) {
    final l = scope.strings;
    final view = _controller.view;
    final byMonth = view == SmartCalendarView.day;
    final index = _indexOf(_shownMonth);
    final step = byMonth ? 1 : 12;
    // Reads the current month when tapped: two quick taps can arrive before a
    // rebuild.
    void move(int months) => _controller.goTo(
      _monthAt((_indexOf(_shownMonth) + months).clamp(0, _lastIndex)),
    );
    final label = switch (view) {
      SmartCalendarView.day => l.format(_shownMonth, l.monthYearPattern),
      _ => l.number(_shownMonth.year),
    };
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SmartTappable(
              onTap: () => _controller.view = switch (view) {
                SmartCalendarView.day => SmartCalendarView.month,
                SmartCalendarView.month => SmartCalendarView.year,
                SmartCalendarView.year => SmartCalendarView.day,
              },
              semanticLabel:
                  '$label, ${byMonth ? l.selectMonth : l.selectYear}',
              builder: (context, state) => Container(
                constraints: const BoxConstraints(
                  minHeight: kSmartMinTouchTarget,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SmartSharedAxisSwitcher(
                        axis: SmartSharedAxis.vertical,
                        child: Text(
                          label,
                          key: ValueKey(label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: scope.style.title,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: view == SmartCalendarView.year ? 0.5 : 0,
                      duration: scope.animation.transition,
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        color: scope.style.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (view != SmartCalendarView.year) ...[
          SmartIconButton(
            icon: Directionality.of(context) == TextDirection.ltr
                ? Icons.chevron_left_rounded
                : Icons.chevron_right_rounded,
            label: byMonth ? l.previousMonth : l.previousYear,
            onPressed: index > 0 ? () => move(-step) : null,
          ),
          SmartIconButton(
            icon: Directionality.of(context) == TextDirection.ltr
                ? Icons.chevron_right_rounded
                : Icons.chevron_left_rounded,
            label: byMonth ? l.nextMonth : l.nextYear,
            onPressed: index < _lastIndex ? () => move(step) : null,
          ),
        ],
      ],
    );
  }

  Widget _buildView(BuildContext context, SmartScopeData scope) {
    final rowHeight = _rowHeight(context);
    final labelHeight = MediaQuery.textScalerOf(context).scale(12) * 1.4 + 12;
    final titleHeight = widget.monthsVisible > 1 ? labelHeight + 6 : 0.0;
    final height = rowHeight * 6 + labelHeight + titleHeight;
    switch (_controller.view) {
      case SmartCalendarView.month:
        return SmartMonthGrid(
          year: _shownMonth.year,
          selected: _shownMonth,
          firstDate: _limits.firstDate,
          lastDate: _limits.lastDate,
          height: height,
          onSelected: (month) {
            _controller
              ..goTo(month)
              ..view = SmartCalendarView.day;
          },
        );
      case SmartCalendarView.year:
        return SmartYearGrid(
          selected: _shownMonth.year,
          firstYear: _limits.firstDate.year,
          lastYear: _limits.lastDate.year,
          height: height,
          onSelected: (year) {
            _controller
              ..goTo(DateTime(year, _shownMonth.month))
              ..view = SmartCalendarView.month;
          },
        );
      case SmartCalendarView.day:
        return SizedBox(
          height: height,
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: MouseRegion(
              onExit: (_) {
                if (_hoveredDay != null) setState(() => _hoveredDay = null);
              },
              child: ScrollConfiguration(
                behavior: const SmartScrollBehavior(),
                child: SmartSnappedWidth(
                  pages: widget.monthsVisible,
                  child: PageView.builder(
                    controller: _pages,
                    padEnds: false,
                    itemCount: _monthCount,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) => _buildMonth(
                      scope,
                      _monthAt(index),
                      rowHeight,
                      labelHeight,
                      titleHeight,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    }
  }

  Widget _buildMonth(
    SmartScopeData scope,
    DateTime month,
    double rowHeight,
    double labelHeight,
    double titleHeight,
  ) {
    final l = scope.strings;
    final s = scope.style;
    final gridStart = SmartCalendarMath.startOfWeek(month, _firstDayOfWeek);
    final today = clock.now();
    final selection = _controller.selection;
    final showFocus =
        _focus.hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    // While the end is being chosen, preview the range under the mouse.
    final rangeEnd =
        selection.end ??
        (selection.isPending &&
                _hoveredDay != null &&
                SmartCalendarMath.daysBetween(selection.start!, _hoveredDay!) >
                    0 &&
                _isRangeAllowed(selection.start!, _hoveredDay!)
            ? _hoveredDay
            : null);

    Widget weekNumber(String text, double height) => SizedBox(
      width: 28,
      height: height,
      child: Center(
        child: Text(text, style: s.text(11, color: s.muted)),
      ),
    );

    Widget cell(DateTime date, int column) {
      final outside = date.month != month.month;
      if (outside && (!widget.showOutsideDays || widget.monthsVisible > 1)) {
        return const SizedBox.shrink();
      }
      final inRange =
          selection.start != null &&
          rangeEnd != null &&
          SmartCalendarMath.daysBetween(selection.start!, date) >= 0 &&
          SmartCalendarMath.daysBetween(date, rangeEnd) >= 0;
      return SmartDayCell(
        key: ValueKey(date),
        isRowStart: column == 0,
        isRowEnd: column == 6,
        builder: widget.dayBuilder,
        onTap: () => _tap(date),
        onHover: selection.isPending
            ? () => setState(() => _hoveredDay = date)
            : null,
        day: SmartDayDetails(
          date: date,
          isSelected: selection.isSelected(date),
          isInRange: inRange,
          isRangeStart: SmartCalendarMath.isSameDay(date, selection.start),
          isRangeEnd: SmartCalendarMath.isSameDay(date, rangeEnd),
          isToday: SmartCalendarMath.isSameDay(date, today),
          isEnabled: _isEnabled(date),
          isOutside: outside,
          isFocused:
              showFocus && SmartCalendarMath.isSameDay(date, _focusedDay),
          subtitle: widget.daySubtitle?.call(date),
          events: widget.eventLoader?.call(date) ?? const [],
        ),
      );
    }

    return Column(
      children: [
        if (titleHeight > 0)
          SizedBox(
            height: titleHeight,
            child: Center(
              child: Text(
                l.format(month, l.monthYearPattern),
                style: s.text(14, weight: FontWeight.w600),
              ),
            ),
          ),
        Row(
          children: [
            if (widget.showWeekNumbers) weekNumber('', labelHeight),
            for (var i = 0; i < 7; i++)
              Expanded(
                child: SizedBox(
                  height: labelHeight,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l.shortWeekdays[(_firstDayOfWeek - 1 + i) % 7],
                        semanticsLabel:
                            l.weekdays[(_firstDayOfWeek - 1 + i) % 7],
                        style: s.text(
                          12,
                          weight: FontWeight.w600,
                          color: s.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (var week = 0; week < 6; week++)
          SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.showWeekNumbers)
                  weekNumber(
                    l.number(
                      SmartCalendarMath.isoWeekNumber(
                        SmartCalendarMath.addDays(gridStart, week * 7 + 3),
                      ),
                    ),
                    rowHeight,
                  ),
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: cell(
                      SmartCalendarMath.addDays(gridStart, week * 7 + i),
                      i,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
