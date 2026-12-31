import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_math.dart';
import '../../models/smart_date_constraints.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_scope.dart';
import '../common/smart_scroll_behavior.dart';
import 'day_cell.dart';
import 'smart_calendar.dart';

double _stripHeight(BuildContext context, bool hasEvents) =>
    MediaQuery.textScalerOf(context).scale(30) * 1.3 + 28 + (hasEvents ? 8 : 0);

/// A continuously scrolling strip of days.
class SmartHorizontalCalendar extends SmartPicker<DateTime> {
  /// Creates a horizontal calendar.
  const SmartHorizontalCalendar({
    super.key,
    super.value,
    super.controller,
    super.onChanged,
    super.title,
    super.showSurface,
    super.style,
    super.locale,
    super.theme,
    super.enableAnimation,
    super.enableHaptics,
    this.constraints,
    this.dayBuilder,
    this.eventLoader,
    this.itemWidth = 60,
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Supplies event markers.
  final SmartEventLoader? eventLoader;

  /// Width of one day.
  final double itemWidth;

  @override
  State<SmartHorizontalCalendar> createState() =>
      _SmartHorizontalCalendarState();
}

class _SmartHorizontalCalendarState
    extends SmartPickerState<DateTime, SmartHorizontalCalendar> {
  ScrollController? _scroll;
  double _viewport = 0;
  late DateTime _visible = value ?? clock.now();
  late SmartDateConstraints _limits =
      widget.constraints ?? SmartDateConstraints();

  @override
  double get maxWidth => double.infinity;

  @override
  void didUpdateWidget(SmartHorizontalCalendar oldWidget) {
    final oldFirst = _limits.firstDate;
    _limits = widget.constraints ?? SmartDateConstraints();
    super.didUpdateWidget(oldWidget);
    if (_limits.firstDate != oldFirst) _reveal(animate: false);
  }

  double get _itemWidth => snapExtent(widget.itemWidth);

  double _offsetOf(DateTime date) {
    final index = SmartCalendarMath.daysBetween(
      _limits.firstDate,
      _limits.clamp(date),
    );
    final count =
        SmartCalendarMath.daysBetween(_limits.firstDate, _limits.lastDate) + 1;
    return (index * _itemWidth - _viewport / 2 + _itemWidth / 2).clamp(
      0.0,
      math.max(0, count * _itemWidth - _viewport),
    );
  }

  void _reveal({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scroll = _scroll;
      if (!mounted || scroll == null || !scroll.hasClients) return;
      final target = _offsetOf(value ?? clock.now());
      final motion = SmartScope.animationOf(context);
      if (animate && motion.enabled) {
        unawaited(
          scroll.animateTo(
            target,
            duration: motion.transition,
            curve: motion.transitionCurve,
          ),
        );
      } else {
        scroll.jumpTo(target);
      }
    });
  }

  @override
  void valueReplaced() => _reveal();

  void _onScroll() {
    final index = ((_scroll!.offset + _viewport / 2) / _itemWidth).floor();
    final day = SmartCalendarMath.addDays(_limits.firstDate, index);
    if (day.month != _visible.month || day.year != _visible.year) {
      setState(() => _visible = day);
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    final today = clock.now();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.format(_visible, l.monthYearPattern),
                style: scope.style.title,
              ),
            ),
            SmartButton(
              label: l.today,
              kind: SmartButtonKind.text,
              compact: true,
              onPressed: _limits.isSelectable(today)
                  ? () {
                      select(SmartCalendarMath.dateOnly(today));
                      _reveal();
                    }
                  : null,
            ),
          ],
        ),
        SizedBox(
          height: _stripHeight(context, widget.eventLoader != null),
          child: LayoutBuilder(
            builder: (context, constraints) {
              _viewport = constraints.maxWidth;
              _scroll ??= ScrollController(
                initialScrollOffset: _offsetOf(_visible),
              )..addListener(_onScroll);
              return ScrollConfiguration(
                behavior: const SmartScrollBehavior(),
                child: ListView.builder(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  itemExtent: _itemWidth,
                  itemCount:
                      SmartCalendarMath.daysBetween(
                        _limits.firstDate,
                        _limits.lastDate,
                      ) +
                      1,
                  itemBuilder: (context, index) {
                    final day = SmartCalendarMath.addDays(
                      _limits.firstDate,
                      index,
                    );
                    return _StripDay(
                      day: day,
                      isSelected: SmartCalendarMath.isSameDay(day, value),
                      isEnabled: _limits.isSelectable(day),
                      eventLoader: widget.eventLoader,
                      builder: widget.dayBuilder,
                      onTap: () {
                        select(day);
                        _reveal();
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One week at a time, swiped page by page.
class SmartWeekCalendar extends SmartPicker<DateTime> {
  /// Creates a week calendar.
  const SmartWeekCalendar({
    super.key,
    super.value,
    super.controller,
    super.onChanged,
    super.title,
    super.showSurface,
    super.style,
    super.locale,
    super.theme,
    super.enableAnimation,
    super.enableHaptics,
    this.constraints,
    this.dayBuilder,
    this.eventLoader,
    this.onWeekChanged,
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Supplies event markers.
  final SmartEventLoader? eventLoader;

  /// Called with the first day of the week that became visible.
  final ValueChanged<DateTime>? onWeekChanged;

  @override
  State<SmartWeekCalendar> createState() => _SmartWeekCalendarState();
}

class _SmartWeekCalendarState
    extends SmartPickerState<DateTime, SmartWeekCalendar> {
  PageController? _pages;
  int _page = 0;
  int _firstDayOfWeek = DateTime.monday;

  @override
  double get maxWidth => 720;

  SmartDateConstraints get _limits =>
      widget.constraints ?? SmartDateConstraints();

  DateTime get _origin =>
      SmartCalendarMath.startOfWeek(_limits.firstDate, _firstDayOfWeek);

  int _pageOf(DateTime date) =>
      SmartCalendarMath.daysBetween(_origin, _limits.clamp(date)) ~/ 7;

  DateTime _weekAt(int page) => SmartCalendarMath.addDays(_origin, page * 7);

  void _goTo(int page) {
    final pages = _pages;
    if (pages == null || !pages.hasClients || page == _page) return;
    final motion = SmartScope.animationOf(context);
    if (motion.enabled && (page - _page).abs() <= 2) {
      unawaited(
        pages.animateToPage(
          page,
          duration: motion.transition,
          curve: motion.transitionCurve,
        ),
      );
    } else {
      pages.jumpToPage(page);
    }
  }

  @override
  void valueReplaced() {
    if (value case final value?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goTo(_pageOf(value));
      });
    }
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    if (_pages == null || _firstDayOfWeek != scope.firstDayOfWeek) {
      _firstDayOfWeek = scope.firstDayOfWeek;
      final visible = _pages == null ? value ?? clock.now() : _weekAt(_page);
      _page = _pageOf(visible);
      final old = _pages;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      _pages = PageController(initialPage: _page);
    }
    final l = scope.strings;
    final count = _pageOf(_limits.lastDate) + 1;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    // Name the month that owns most of the week.
    final middle = SmartCalendarMath.addDays(_weekAt(_page), 3);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.format(middle, l.monthYearPattern),
                style: scope.style.title,
              ),
            ),
            SmartIconButton(
              icon: ltr
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              label: l.previousWeek,
              onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
            ),
            SmartIconButton(
              icon: ltr
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              label: l.nextWeek,
              onPressed: _page < count - 1 ? () => _goTo(_page + 1) : null,
            ),
          ],
        ),
        SizedBox(
          height: _stripHeight(context, widget.eventLoader != null),
          child: ScrollConfiguration(
            behavior: const SmartScrollBehavior(),
            child: SmartSnappedWidth(
              child: PageView.builder(
                controller: _pages,
                itemCount: count,
                onPageChanged: (page) {
                  setState(() => _page = page);
                  widget.onWeekChanged?.call(_weekAt(page));
                },
                itemBuilder: (context, page) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: _day(
                          SmartCalendarMath.addDays(_weekAt(page), i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _day(DateTime day) => _StripDay(
    day: day,
    isSelected: SmartCalendarMath.isSameDay(day, value),
    isEnabled: _limits.isSelectable(day),
    eventLoader: widget.eventLoader,
    builder: widget.dayBuilder,
    onTap: () => select(day),
  );
}

/// A keyboard-focusable day in a strip.
class _StripDay extends StatefulWidget {
  const _StripDay({
    required this.day,
    required this.isSelected,
    required this.isEnabled,
    required this.eventLoader,
    required this.builder,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isEnabled;
  final SmartEventLoader? eventLoader;
  final SmartDayBuilder? builder;
  final VoidCallback onTap;

  @override
  State<_StripDay> createState() => _StripDayState();
}

class _StripDayState extends State<_StripDay> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => FocusableActionDetector(
    enabled: widget.isEnabled,
    onShowFocusHighlight: (focused) => setState(() => _focused = focused),
    actions: {
      ActivateIntent: CallbackAction<ActivateIntent>(
        onInvoke: (_) {
          widget.onTap();
          return null;
        },
      ),
    },
    child: SmartDayCell(
      weekdayLabel: SmartScope.stringsOf(context)
          .shortWeekdays[widget.day.weekday - 1],
      onTap: widget.onTap,
      builder: widget.builder,
      day: SmartDayDetails(
        date: widget.day,
        isSelected: widget.isSelected,
        isEnabled: widget.isEnabled,
        isToday: SmartCalendarMath.isSameDay(widget.day, clock.now()),
        isFocused: _focused,
        events: widget.eventLoader?.call(widget.day) ?? const [],
      ),
    ),
  );
}
