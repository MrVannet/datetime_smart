import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../constants/smart_defaults.dart';
import '../../controllers/smart_calendar_controller.dart';
import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../utilities/smart_time_math.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';
import '../time_picker/smart_time_picker.dart';

/// Picks a date and a time together.
///
/// Uses tabs on narrow layouts and places both side by side on wide ones. The
/// result is UTC, local or zoned like the initial value.
class SmartDateTimePicker extends SmartPicker<DateTime> {
  /// Creates a combined picker.
  const SmartDateTimePicker({
    super.key,
    super.value,
    super.controller,
    super.onChanged,
    super.onConfirm,
    super.onCancel,
    super.title,
    super.showSurface,
    super.style,
    super.locale,
    super.theme,
    super.enableAnimation,
    super.enableHaptics,
    this.firstDate,
    this.lastDate,
    this.disabledDates = const [],
    this.selectableDayPredicate,
    this.timeMode = SmartTimePickerMode.wheel,
    this.minuteInterval = 1,
    this.use24HourFormat,
  });

  /// Earliest moment. Its time of day applies on the first day.
  final DateTime? firstDate;

  /// Latest moment. Its time of day applies on the last day, unless it is
  /// midnight, which allows the whole day.
  final DateTime? lastDate;

  /// Dates that cannot be selected.
  final List<DateTime> disabledDates;

  /// Custom date rule.
  final SmartDatePredicate? selectableDayPredicate;

  /// Time input method.
  final SmartTimePickerMode timeMode;

  /// Minute step.
  final int minuteInterval;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Opens a modal date-time picker.
  ///
  /// Completes with the confirmed value, or null if it was cancelled.
  static Future<DateTime?> show({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    List<DateTime> disabledDates = const [],
    SmartDatePredicate? selectableDayPredicate,
    SmartTimePickerMode timeMode = SmartTimePickerMode.wheel,
    int minuteInterval = 1,
    bool? use24HourFormat,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) {
    final scopeUses24Hour =
        use24HourFormat ??
        (theme ?? SmartDateTimeTheme.of(context)).use24HourFormat ??
        MediaQuery.alwaysUse24HourFormatOf(context);
    return showSmartPicker<DateTime>(
      context: context,
      initialValue: initialDate == null
          ? null
          : _fit(
              initialDate,
              SmartTimeMath.snap(
                TimeOfDay.fromDateTime(initialDate),
                minuteInterval,
              ),
              firstDate,
              lastDate,
            ),
      title: (l) => title ?? l.selectDateTime,
      headline: (value, l) =>
          '${l.formatDate(value)}, '
          '${l.formatTime(value, use24Hour: scopeUses24Hour)}',
      presentation: presentation,
      style: style,
      locale: locale,
      theme: theme,
      enableAnimation: enableAnimation,
      enableHaptics: enableHaptics,
      maxWidth: kSmartPickerMaxWidth * 1.8,
      builder: (context, value) => SmartDateTimePicker(
        controller: value,
        firstDate: firstDate,
        lastDate: lastDate,
        disabledDates: disabledDates,
        selectableDayPredicate: selectableDayPredicate,
        timeMode: timeMode,
        minuteInterval: minuteInterval,
        use24HourFormat: use24HourFormat,
        showSurface: false,
      ),
    );
  }

  static TimeOfDay? _minTime(DateTime day, DateTime? first) =>
      SmartCalendarMath.isSameDay(day, first)
      ? TimeOfDay.fromDateTime(first!)
      : null;

  static TimeOfDay? _maxTime(DateTime day, DateTime? last) {
    if (!SmartCalendarMath.isSameDay(day, last)) return null;
    final time = TimeOfDay.fromDateTime(last!);
    return SmartTimeMath.toMinutes(time) == 0 ? null : time;
  }

  static DateTime _fit(
    DateTime day,
    TimeOfDay time,
    DateTime? first,
    DateTime? last,
  ) {
    final t = SmartTimeMath.clamp(
      time,
      _minTime(day, first),
      _maxTime(day, last),
    );
    return SmartCalendarMath.rebuild(
      day,
      day.year,
      day.month,
      day.day,
      t.hour,
      t.minute,
    );
  }

  @override
  State<SmartDateTimePicker> createState() => _SmartDateTimePickerState();
}

class _SmartDateTimePickerState
    extends SmartPickerState<DateTime, SmartDateTimePicker>
    with SmartCalendarBacked<DateTime, SmartDateTimePicker> {
  bool _showTime = false;

  // Remembered so a time chosen before a date is kept.
  late TimeOfDay _time = SmartTimeMath.snap(
    TimeOfDay.fromDateTime(value ?? clock.now()),
    widget.minuteInterval,
  );

  @override
  SmartCalendarSelection toSelection(DateTime? value) =>
      SmartCalendarSelection.single(value);

  @override
  void valueReplaced() {
    super.valueReplaced();
    if (value case final value?) _time = TimeOfDay.fromDateTime(value);
  }

  void _update(DateTime day) {
    // Keep the zone of the existing value; calendar days are plain dates.
    final base = value == null
        ? day
        : SmartCalendarMath.rebuild(value!, day.year, day.month, day.day);
    final next = SmartDateTimePicker._fit(
      base,
      _time,
      widget.firstDate,
      widget.lastDate,
    );
    select(next);
    _time = TimeOfDay.fromDateTime(next);
  }

  @override
  double get maxWidth => kSmartPickerMaxWidth * 1.8;

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    final gap = scope.style.tokens.spaceLg;
    final day = value;
    final dates = SmartCalendar(
      controller: calendar,
      constraints: SmartDateConstraints(
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        disabledDates: widget.disabledDates,
        selectableDayPredicate: widget.selectableDayPredicate,
      ),
      showSurface: false,
      onSelectionChanged: (selection) => _update(selection.date!),
    );
    final times = SmartTimePicker(
      value: _time,
      mode: widget.timeMode,
      minuteInterval: widget.minuteInterval,
      use24HourFormat: widget.use24HourFormat,
      minTime: day == null
          ? null
          : SmartDateTimePicker._minTime(day, widget.firstDate),
      maxTime: day == null
          ? null
          : SmartDateTimePicker._maxTime(day, widget.lastDate),
      showSurface: false,
      onChanged: (time) {
        setState(() => _time = time);
        if (value case final value?) _update(value);
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Row(
            children: [
              Expanded(flex: 4, child: dates),
              SizedBox(width: gap * 1.5),
              Expanded(flex: 3, child: times),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SmartSegmentedControl<bool>(
              options: {false: l.date, true: l.time},
              value: _showTime,
              onChanged: (time) => setState(() => _showTime = time),
            ),
            SizedBox(height: gap / 2),
            AnimatedSize(
              duration: scope.animation.enabled
                  ? scope.animation.transition
                  : const Duration(microseconds: 1),
              curve: scope.animation.transitionCurve,
              alignment: Alignment.topCenter,
              child: SmartSharedAxisSwitcher(
                reverse: !_showTime,
                child: KeyedSubtree(
                  key: ValueKey(_showTime),
                  child: _showTime ? times : dates,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
