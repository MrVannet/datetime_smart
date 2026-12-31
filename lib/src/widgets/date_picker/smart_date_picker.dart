import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../controllers/smart_calendar_controller.dart';
import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../models/smart_date_range.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/day_cell.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import 'smart_date_wheels.dart';

/// Picks one date from a calendar or wheels.
///
/// The `style` gives the minimal, Material 3, Liquid Glass and OLED variants;
/// [SmartDatePicker.wheel] is the Cupertino one. Use [show] for a modal.
///
/// Values have no time of day.
class SmartDatePicker extends SmartPicker<DateTime> {
  /// Creates a calendar date picker.
  const SmartDatePicker({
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
    this.mode = SmartDatePickerMode.calendar,
    this.constraints,
    this.dayBuilder,
    this.eventLoader,
    this.showWeekNumbers = false,
  });

  /// Creates a wheel date picker in the Cupertino style.
  const SmartDatePicker.wheel({
    super.key,
    super.value,
    super.controller,
    super.onChanged,
    super.onConfirm,
    super.onCancel,
    super.title,
    super.showSurface,
    super.style = SmartDateTimeStyle.cupertino,
    super.locale,
    super.theme,
    super.enableAnimation,
    super.enableHaptics,
    this.constraints,
  }) : mode = SmartDatePickerMode.wheel,
       dayBuilder = null,
       eventLoader = null,
       showWeekNumbers = false;

  /// Calendar or wheels.
  final SmartDatePickerMode mode;

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Supplies event markers.
  final SmartEventLoader? eventLoader;

  /// Shows ISO week numbers.
  final bool showWeekNumbers;

  /// Opens a modal date picker.
  ///
  /// Completes with the confirmed date, or null if it was cancelled.
  static Future<DateTime?> show({
    required BuildContext context,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    Iterable<DateTime> disabledDates = const [],
    Set<int> disabledWeekdays = const {},
    SmartDatePredicate? selectableDayPredicate,
    SmartDatePickerMode mode = SmartDatePickerMode.calendar,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
    SmartDayBuilder? dayBuilder,
    SmartEventLoader? eventLoader,
  }) {
    final constraints = SmartDateConstraints(
      firstDate: firstDate,
      lastDate: lastDate,
      disabledDates: disabledDates,
      disabledWeekdays: disabledWeekdays,
      selectableDayPredicate: selectableDayPredicate,
    );
    return showSmartPicker<DateTime>(
      context: context,
      initialValue: initialSelection(
        initialDate,
        constraints,
        useToday: mode == SmartDatePickerMode.wheel,
      ),
      title: (l) => title ?? l.selectDate,
      headline: (date, l) => l.formatDate(date),
      presentation: presentation,
      style: style,
      locale: locale,
      theme: theme,
      enableAnimation: enableAnimation,
      enableHaptics: enableHaptics,
      builder: (context, value) => SmartDatePicker(
        controller: value,
        mode: mode,
        constraints: constraints,
        dayBuilder: dayBuilder,
        eventLoader: eventLoader,
        showSurface: false,
      ),
    );
  }

  /// The date a modal starts with: [date] if it can be selected.
  ///
  /// Wheels always show some date, so with [useToday] they start on the
  /// allowed date nearest today, and that date can be confirmed directly.
  static DateTime? initialSelection(
    DateTime? date,
    SmartDateConstraints constraints, {
    bool useToday = false,
  }) {
    final candidate =
        date ?? (useToday ? constraints.clamp(clock.now()) : null);
    return candidate != null && constraints.isSelectable(candidate)
        ? SmartCalendarMath.dateOnly(candidate)
        : null;
  }

  @override
  State<SmartDatePicker> createState() => _SmartDatePickerState();
}

class _SmartDatePickerState extends SmartPickerState<DateTime, SmartDatePicker>
    with SmartCalendarBacked<DateTime, SmartDatePicker> {
  @override
  SmartCalendarSelection toSelection(DateTime? value) =>
      SmartCalendarSelection.single(value);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    if (widget.mode == SmartDatePickerMode.wheel) {
      return SmartDateWheels(
        value: value,
        constraints: widget.constraints ?? SmartDateConstraints(),
        onChanged: select,
      );
    }
    return SmartCalendar(
      controller: calendar,
      constraints: widget.constraints,
      dayBuilder: widget.dayBuilder,
      eventLoader: widget.eventLoader,
      showWeekNumbers: widget.showWeekNumbers,
      showSurface: false,
      onSelectionChanged: (selection) => select(selection.date),
    );
  }
}

/// Keeps a [SmartCalendarController] in step with a picker's value.
mixin SmartCalendarBacked<T extends Object, W extends SmartPicker<T>>
    on SmartPickerState<T, W> {
  /// Drives the embedded calendar.
  late final SmartCalendarController calendar = SmartCalendarController(
    selection: toSelection(value),
  );

  /// Converts a picker value to a calendar selection.
  SmartCalendarSelection toSelection(T? value);

  @override
  void valueReplaced() {
    super.valueReplaced();
    final selection = toSelection(value);
    calendar.selection = selection;
    if (selection.date case final date?) calendar.goTo(date);
  }

  @override
  void dispose() {
    calendar.dispose();
    super.dispose();
  }
}

/// Converts a range to a calendar selection.
SmartCalendarSelection rangeSelection(SmartDateRange? range) =>
    SmartCalendarSelection.range(range?.start, range?.end);
