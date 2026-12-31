import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../extensions/duration_extensions.dart';
import '../../localization/smart_localizations.dart';
import '../../models/smart_date_constraints.dart';
import '../../models/smart_date_range.dart';
import '../../models/smart_quick_range.dart';
import '../../utilities/smart_date_validator.dart';
import '../../utilities/smart_time_math.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';
import '../datetime_picker/smart_date_time_picker.dart';
import '../range_picker/smart_date_range_picker.dart';
import '../time_picker/smart_duration_picker.dart';
import '../time_picker/smart_time_picker.dart';
import 'smart_picker_field.dart';

/// A form field for a date.
class SmartDateField extends SmartPickerField<DateTime> {
  /// Creates a date field.
  SmartDateField({
    super.key,
    super.controller,
    super.initialValue,
    super.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.options,
    this.constraints,
    this.mode = SmartDatePickerMode.calendar,
    this.pattern,
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Calendar or wheels.
  final SmartDatePickerMode mode;

  /// Display pattern; the locale's medium date by default.
  final String? pattern;

  /// Adapts a [SmartDateValidator] to a form validator with messages in the
  /// language of [context].
  static FormFieldValidator<DateTime> validatorOf(
    BuildContext context,
    SmartDateValidator validator,
  ) =>
      (date) =>
          validator.validate(date, SmartDateTimeLocalizations.of(context));

  @override
  IconData get icon => Icons.calendar_today_rounded;

  @override
  String hint(SmartDateTimeLocalizations strings) => strings.selectDate;

  @override
  String format(DateTime value, SmartScopeData scope) => pattern == null
      ? scope.strings.formatDate(value)
      : scope.strings.format(value, pattern!);

  @override
  Future<DateTime?> open(BuildContext context, DateTime? value) =>
      SmartDatePicker.show(
        context: context,
        initialDate: value,
        firstDate: constraints?.firstDate,
        lastDate: constraints?.lastDate,
        // Applies the remaining rules (disabled dates and weekdays) too.
        selectableDayPredicate: constraints?.isSelectable,
        mode: mode,
        presentation: options.presentation,
        title: options.labelText,
      );

  @override
  Widget buildInline(
    BuildContext context,
    DateTime? value,
    ValueChanged<DateTime> onChanged,
  ) => SmartDatePicker(
    value: value,
    constraints: constraints,
    mode: mode,
    onChanged: onChanged,
  );
}

/// A form field for a time of day.
class SmartTimeField extends SmartPickerField<TimeOfDay> {
  /// Creates a time field.
  SmartTimeField({
    super.key,
    super.controller,
    super.initialValue,
    super.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.options,
    this.mode = SmartTimePickerMode.analog,
    this.minuteInterval = 1,
    this.minTime,
    this.maxTime,
    this.use24HourFormat,
  });

  /// Input method.
  final SmartTimePickerMode mode;

  /// Minute step.
  final int minuteInterval;

  /// Earliest time.
  final TimeOfDay? minTime;

  /// Latest time.
  final TimeOfDay? maxTime;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  @override
  IconData get icon => Icons.schedule_rounded;

  @override
  String hint(SmartDateTimeLocalizations strings) => strings.selectTime;

  @override
  String format(TimeOfDay value, SmartScopeData scope) =>
      scope.strings.formatTime(
        SmartTimeMath.toDateTime(value),
        use24Hour: use24HourFormat ?? scope.use24HourFormat,
      );

  @override
  Future<TimeOfDay?> open(BuildContext context, TimeOfDay? value) =>
      SmartTimePicker.show(
        context: context,
        initialTime: value,
        mode: mode,
        minuteInterval: minuteInterval,
        minTime: minTime,
        maxTime: maxTime,
        use24HourFormat: use24HourFormat,
        presentation: options.presentation,
        title: options.labelText,
      );

  @override
  Widget buildInline(
    BuildContext context,
    TimeOfDay? value,
    ValueChanged<TimeOfDay> onChanged,
  ) => SmartTimePicker(
    value: value,
    mode: mode,
    minuteInterval: minuteInterval,
    minTime: minTime,
    maxTime: maxTime,
    use24HourFormat: use24HourFormat,
    onChanged: onChanged,
  );
}

/// A form field for a date with a time.
class SmartDateTimeField extends SmartPickerField<DateTime> {
  /// Creates a date-time field.
  SmartDateTimeField({
    super.key,
    super.controller,
    super.initialValue,
    super.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.options,
    this.firstDate,
    this.lastDate,
    this.timeMode = SmartTimePickerMode.wheel,
    this.minuteInterval = 1,
    this.use24HourFormat,
  });

  /// Earliest moment.
  final DateTime? firstDate;

  /// Latest moment.
  final DateTime? lastDate;

  /// Time input method.
  final SmartTimePickerMode timeMode;

  /// Minute step.
  final int minuteInterval;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  @override
  IconData get icon => Icons.event_rounded;

  @override
  String hint(SmartDateTimeLocalizations strings) => strings.selectDateTime;

  @override
  String format(DateTime value, SmartScopeData scope) {
    final time = scope.strings.formatTime(
      value,
      use24Hour: use24HourFormat ?? scope.use24HourFormat,
    );
    return '${scope.strings.formatDate(value)}, $time';
  }

  @override
  Future<DateTime?> open(BuildContext context, DateTime? value) =>
      SmartDateTimePicker.show(
        context: context,
        initialDate: value,
        firstDate: firstDate,
        lastDate: lastDate,
        timeMode: timeMode,
        minuteInterval: minuteInterval,
        use24HourFormat: use24HourFormat,
        presentation: options.presentation,
        title: options.labelText,
      );

  @override
  Widget buildInline(
    BuildContext context,
    DateTime? value,
    ValueChanged<DateTime> onChanged,
  ) => SmartDateTimePicker(
    value: value,
    firstDate: firstDate,
    lastDate: lastDate,
    timeMode: timeMode,
    minuteInterval: minuteInterval,
    use24HourFormat: use24HourFormat,
    onChanged: onChanged,
  );
}

/// A form field for a date range.
class SmartDateRangeField extends SmartPickerField<SmartDateRange> {
  /// Creates a range field.
  SmartDateRangeField({
    super.key,
    super.controller,
    super.initialValue,
    super.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.options,
    this.constraints,
    this.minDays = 1,
    this.maxDays,
    this.presets = const [],
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Fewest days, counting both ends.
  final int minDays;

  /// Most days, counting both ends.
  final int? maxDays;

  /// Presets offered above the calendar.
  final List<SmartQuickRange> presets;

  @override
  IconData get icon => Icons.date_range_rounded;

  @override
  String hint(SmartDateTimeLocalizations strings) => strings.selectDateRange;

  @override
  String format(SmartDateRange value, SmartScopeData scope) =>
      '${scope.strings.formatDate(value.start)} – '
      '${scope.strings.formatDate(value.end)}';

  @override
  Future<SmartDateRange?> open(BuildContext context, SmartDateRange? value) =>
      SmartDateRangePicker.show(
        context: context,
        initialRange: value,
        constraints: constraints,
        minDays: minDays,
        maxDays: maxDays,
        presets: presets,
        presentation: options.presentation,
        title: options.labelText,
      );

  @override
  Widget buildInline(
    BuildContext context,
    SmartDateRange? value,
    ValueChanged<SmartDateRange> onChanged,
  ) => SmartDateRangePicker(
    value: value,
    constraints: constraints,
    minDays: minDays,
    maxDays: maxDays,
    presets: presets,
    onChanged: onChanged,
  );
}

/// A form field for a duration.
class SmartDurationField extends SmartPickerField<Duration> {
  /// Creates a duration field.
  SmartDurationField({
    super.key,
    super.controller,
    super.initialValue,
    super.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.options,
    this.min = Duration.zero,
    this.max = const Duration(hours: 23, minutes: 59, seconds: 59),
    this.minuteInterval = 1,
    this.showSeconds = false,
  });

  /// Shortest duration.
  final Duration min;

  /// Longest duration.
  final Duration max;

  /// Minute step.
  final int minuteInterval;

  /// Whether seconds can be chosen.
  final bool showSeconds;

  @override
  IconData get icon => Icons.timelapse_rounded;

  @override
  String hint(SmartDateTimeLocalizations strings) => strings.selectDuration;

  @override
  String format(Duration value, SmartScopeData scope) =>
      scope.strings.localizeDigits(value.toClockString(alwaysShowHours: true));

  @override
  Future<Duration?> open(BuildContext context, Duration? value) =>
      SmartDurationPicker.show(
        context: context,
        initialDuration: value ?? min,
        min: min,
        max: max,
        minuteInterval: minuteInterval,
        showSeconds: showSeconds,
        presentation: options.presentation,
        title: options.labelText,
      );

  @override
  Widget buildInline(
    BuildContext context,
    Duration? value,
    ValueChanged<Duration> onChanged,
  ) => SmartDurationPicker(
    value: value,
    min: min,
    max: max,
    minuteInterval: minuteInterval,
    showSeconds: showSeconds,
    onChanged: onChanged,
  );
}
