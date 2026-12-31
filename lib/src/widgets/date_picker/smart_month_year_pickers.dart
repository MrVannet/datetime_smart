import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/month_year_grids.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';

/// Picks a month. The value is its first day.
class SmartMonthPicker extends SmartPicker<DateTime> {
  /// Creates a month picker.
  const SmartMonthPicker({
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
  });

  /// Months before this one are disabled.
  final DateTime? firstDate;

  /// Months after this one are disabled.
  final DateTime? lastDate;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<DateTime?> show({
    required BuildContext context,
    DateTime? initialMonth,
    DateTime? firstDate,
    DateTime? lastDate,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<DateTime>(
    context: context,
    initialValue: initialMonth == null
        ? null
        : DateTime(initialMonth.year, initialMonth.month),
    title: (l) => title ?? l.selectMonth,
    headline: (month, l) => l.format(month, l.monthYearPattern),
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartMonthPicker(
      controller: value,
      firstDate: firstDate,
      lastDate: lastDate,
      showSurface: false,
    ),
  );

  @override
  State<SmartMonthPicker> createState() => _SmartMonthPickerState();
}

class _SmartMonthPickerState
    extends SmartPickerState<DateTime, SmartMonthPicker> {
  late int _year = (value ?? clock.now()).year;
  bool _back = false;

  @override
  void valueReplaced() => _year = value?.year ?? _year;

  void _move(int delta) => setState(() {
    _back = delta < 0;
    _year += delta;
  });

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    final limits = SmartDateConstraints(
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SmartIconButton(
              icon: ltr
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              label: l.previousYear,
              onPressed: _year > limits.firstDate.year ? () => _move(-1) : null,
            ),
            Expanded(
              child: Center(
                child: SmartAnimatedDigits(
                  l.number(_year),
                  style: scope.style.title,
                ),
              ),
            ),
            SmartIconButton(
              icon: ltr
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              label: l.nextYear,
              onPressed: _year < limits.lastDate.year ? () => _move(1) : null,
            ),
          ],
        ),
        ClipRect(
          child: SmartSharedAxisSwitcher(
            reverse: _back,
            child: SmartMonthGrid(
              key: ValueKey(_year),
              year: _year,
              selected: value,
              firstDate: limits.firstDate,
              lastDate: limits.lastDate,
              height: 232,
              onSelected: select,
            ),
          ),
        ),
      ],
    );
  }
}

/// Picks a year.
class SmartYearPicker extends SmartPicker<int> {
  /// Creates a year picker.
  const SmartYearPicker({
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
    this.firstYear = 1900,
    this.lastYear = 2100,
    this.height = 280,
  }) : assert(firstYear <= lastYear);

  /// First year offered.
  final int firstYear;

  /// Last year offered.
  final int lastYear;

  /// Height of the scrolling grid.
  final double height;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<int?> show({
    required BuildContext context,
    int? initialYear,
    int firstYear = 1900,
    int lastYear = 2100,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<int>(
    context: context,
    initialValue: initialYear,
    title: (l) => title ?? l.selectYear,
    headline: (year, l) => l.number(year),
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartYearPicker(
      controller: value,
      firstYear: firstYear,
      lastYear: lastYear,
      showSurface: false,
    ),
  );

  @override
  State<SmartYearPicker> createState() => _SmartYearPickerState();
}

class _SmartYearPickerState extends SmartPickerState<int, SmartYearPicker> {
  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) =>
      SmartYearGrid(
        selected: value,
        firstYear: widget.firstYear,
        lastYear: widget.lastYear,
        height: widget.height,
        onSelected: select,
      );
}
