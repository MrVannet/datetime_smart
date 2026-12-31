import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import 'smart_date_wheels.dart';

/// Picks a date of birth and shows the resulting age.
class SmartBirthdayPicker extends SmartPicker<DateTime> {
  /// Creates a birthday picker.
  const SmartBirthdayPicker({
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
    this.minimumAge = 0,
    this.maximumAge = 120,
  }) : assert(minimumAge >= 0 && maximumAge > minimumAge);

  /// Youngest accepted age in years.
  final int minimumAge;

  /// Oldest accepted age in years.
  final int maximumAge;

  /// Completed years between [birthday] and [on] (default: today).
  ///
  /// People born on 29 February turn a year older on 1 March in common years.
  static int ageOf(DateTime birthday, {DateTime? on}) {
    final today = on ?? clock.now();
    final hadBirthday =
        today.month > birthday.month ||
        (today.month == birthday.month && today.day >= birthday.day);
    return today.year - birthday.year - (hadBirthday ? 0 : 1);
  }

  static SmartDateConstraints _limits(int minimumAge, int maximumAge) {
    final today = SmartCalendarMath.dateOnly(clock.now());
    return SmartDateConstraints(
      firstDate: DateTime(
        today.year - maximumAge - 1,
        today.month,
        today.day,
      ).add(const Duration(days: 1)),
      lastDate: SmartCalendarMath.addMonths(today, -12 * minimumAge),
    );
  }

  static DateTime _start(SmartDateConstraints limits) =>
      limits.clamp(SmartCalendarMath.addMonths(clock.now(), -12 * 25));

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<DateTime?> show({
    required BuildContext context,
    DateTime? initialDate,
    int minimumAge = 0,
    int maximumAge = 120,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<DateTime>(
    context: context,
    initialValue: SmartCalendarMath.dateOnly(
      initialDate ?? _start(_limits(minimumAge, maximumAge)),
    ),
    title: (l) => title ?? l.selectBirthday,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartBirthdayPicker(
      controller: value,
      minimumAge: minimumAge,
      maximumAge: maximumAge,
      showSurface: false,
    ),
  );

  @override
  State<SmartBirthdayPicker> createState() => _SmartBirthdayPickerState();
}

class _SmartBirthdayPickerState
    extends SmartPickerState<DateTime, SmartBirthdayPicker> {
  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final limits = SmartBirthdayPicker._limits(
      widget.minimumAge,
      widget.maximumAge,
    );
    final date = value;
    final label = date == null
        ? l.selectBirthday
        : l.age(SmartBirthdayPicker.ageOf(date));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cake_rounded, color: s.primary),
            SizedBox(width: s.tokens.spaceSm),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: SmartSharedAxisSwitcher(
                  axis: SmartSharedAxis.vertical,
                  child: Text(label, key: ValueKey(label), style: s.title),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: s.tokens.spaceMd),
        SmartDateWheels(
          value: date,
          initialDate: SmartBirthdayPicker._start(limits),
          constraints: limits,
          onChanged: select,
        ),
      ],
    );
  }
}
