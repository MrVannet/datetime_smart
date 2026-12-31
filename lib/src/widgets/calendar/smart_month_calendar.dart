import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../controllers/smart_calendar_controller.dart';
import '../../core/calendar_math.dart';
import '../../models/smart_calendar_event.dart';
import '../../models/smart_date_constraints.dart';
import '../common/smart_picker.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';
import '../timeline/smart_agenda_timeline.dart';
import 'day_cell.dart';
import 'smart_calendar.dart';

/// A month with event markers and the agenda of the selected day below it.
class SmartMonthCalendar extends SmartPicker<DateTime> {
  /// Creates a month calendar.
  const SmartMonthCalendar({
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
    this.events = const [],
    this.constraints,
    this.dayBuilder,
    this.showAgenda = true,
    this.showWeekNumbers = false,
    this.onEventTap,
    this.onMonthChanged,
  });

  /// Events of any day. An event is shown on each day it spans.
  final List<SmartCalendarEvent> events;

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Whether to list the selected day's events.
  final bool showAgenda;

  /// Shows ISO week numbers.
  final bool showWeekNumbers;

  /// Called when an event is tapped.
  final ValueChanged<SmartCalendarEvent>? onEventTap;

  /// Called with the first day of the month that became visible.
  final ValueChanged<DateTime>? onMonthChanged;

  @override
  State<SmartMonthCalendar> createState() => _SmartMonthCalendarState();
}

class _SmartMonthCalendarState
    extends SmartPickerState<DateTime, SmartMonthCalendar>
    with SmartCalendarBacked<DateTime, SmartMonthCalendar> {
  late Map<DateTime, List<SmartCalendarEvent>> _byDay = _index();

  static DateTime _key(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  Map<DateTime, List<SmartCalendarEvent>> _index() {
    final result = <DateTime, List<SmartCalendarEvent>>{};
    for (final event in widget.events) {
      var last = event.end ?? event.start;
      // An event ending at midnight does not touch the next day.
      if (last.isAfter(event.start) &&
          last == SmartCalendarMath.dateOnly(last)) {
        last = SmartCalendarMath.addDays(last, -1);
      }
      final span = SmartCalendarMath.daysBetween(event.start, last);
      for (var i = 0; i <= span; i++) {
        final day = SmartCalendarMath.addDays(event.start, i);
        (result[_key(day)] ??= []).add(event);
      }
    }
    return result;
  }

  @override
  void didUpdateWidget(SmartMonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.events != widget.events) _byDay = _index();
  }

  @override
  SmartCalendarSelection toSelection(DateTime? value) =>
      SmartCalendarSelection.single(value);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SmartCalendar(
        controller: calendar,
        constraints: widget.constraints,
        dayBuilder: widget.dayBuilder,
        showWeekNumbers: widget.showWeekNumbers,
        eventLoader: (day) => _byDay[_key(day)] ?? const [],
        showSurface: false,
        onMonthChanged: widget.onMonthChanged,
        onSelectionChanged: (selection) => select(selection.date),
      ),
      if (widget.showAgenda) ...[
        Divider(height: scope.style.tokens.spaceXl, color: scope.style.outline),
        AnimatedSize(
          duration: scope.animation.enabled
              ? scope.animation.transition
              : const Duration(microseconds: 1),
          alignment: Alignment.topCenter,
          child: SmartAgendaTimeline(
            events: _byDay[_key(value ?? clock.now())] ?? const [],
            shrinkWrap: true,
            showDayHeaders: false,
            showSurface: false,
            onEventTap: widget.onEventTap,
          ),
        ),
      ],
    ],
  );
}
