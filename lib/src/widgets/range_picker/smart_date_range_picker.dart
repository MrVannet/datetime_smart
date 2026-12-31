import 'package:material_ui/material_ui.dart';

import '../../constants/smart_defaults.dart';
import '../../controllers/smart_calendar_controller.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../models/smart_date_range.dart';
import '../../models/smart_quick_range.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';
import 'smart_quick_range_picker.dart';

/// Picks a start and an end date.
///
/// Shows two months side by side where there is room.
class SmartDateRangePicker extends SmartPicker<SmartDateRange> {
  /// Creates a range picker.
  const SmartDateRangePicker({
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
    this.constraints,
    this.minDays = 1,
    this.maxDays,
    this.presets = const [],
    this.allowTwoMonths = true,
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Fewest days, counting both ends.
  final int minDays;

  /// Most days, counting both ends.
  final int? maxDays;

  /// Presets offered above the calendar.
  final List<SmartQuickRange> presets;

  /// Whether wide layouts show two months.
  final bool allowTwoMonths;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<SmartDateRange?> show({
    required BuildContext context,
    SmartDateRange? initialRange,
    SmartDateConstraints? constraints,
    int minDays = 1,
    int? maxDays,
    List<SmartQuickRange> presets = const [],
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<SmartDateRange>(
    context: context,
    initialValue: initialRange,
    title: (l) => title ?? l.selectDateRange,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    maxWidth: kSmartPickerMaxWidth * 2,
    builder: (context, value) => SmartDateRangePicker(
      controller: value,
      constraints: constraints,
      minDays: minDays,
      maxDays: maxDays,
      presets: presets,
      showSurface: false,
    ),
  );

  @override
  State<SmartDateRangePicker> createState() => _SmartDateRangePickerState();
}

class _SmartDateRangePickerState
    extends SmartPickerState<SmartDateRange, SmartDateRangePicker>
    with SmartCalendarBacked<SmartDateRange, SmartDateRangePicker> {
  @override
  double get maxWidth => kSmartPickerMaxWidth * (widget.allowTwoMonths ? 2 : 1);

  @override
  SmartCalendarSelection toSelection(SmartDateRange? value) =>
      rangeSelection(value);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SmartRangeSummary(
            startLabel: l.startDate,
            endLabel: l.endDate,
            selection: calendar.selection,
          ),
          if (widget.presets.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: scope.style.tokens.spaceMd),
              child: SmartPresetChips(
                presets: widget.presets,
                selected: value,
                isEnabled: _isPresetAllowed,
                onSelected: (_, range) {
                  if (range == null) return;
                  select(range);
                  valueReplaced();
                },
              ),
            ),
          SmartCalendar(
            controller: calendar,
            selectionMode: SmartCalendarSelectionMode.range,
            constraints: widget.constraints,
            minRangeDays: widget.minDays,
            maxRangeDays: widget.maxDays,
            monthsVisible: widget.allowTwoMonths && constraints.maxWidth >= 640
                ? 2
                : 1,
            showSurface: false,
            onSelectionChanged: (selection) {
              setState(() {});
              select(selection.range);
            },
          ),
        ],
      ),
    );
  }

  bool _isPresetAllowed(SmartDateRange range) =>
      range.dayCount >= widget.minDays &&
      range.dayCount <= (widget.maxDays ?? range.dayCount) &&
      (widget.constraints?.isRangeSelectable(range.start, range.end) ?? true);
}

/// Two cards showing the chosen start and end.
class SmartRangeSummary extends StatelessWidget {
  /// Creates a summary.
  const SmartRangeSummary({
    super.key,
    required this.startLabel,
    required this.endLabel,
    required this.selection,
  });

  /// Label of the first card.
  final String startLabel;

  /// Label of the second card.
  final String endLabel;

  /// Current, possibly unfinished selection.
  final SmartCalendarSelection selection;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    Widget card(String label, DateTime? date, bool active) => Expanded(
      child: AnimatedContainer(
        duration: scope.animation.transition,
        padding: EdgeInsets.all(s.tokens.spaceMd),
        decoration: BoxDecoration(
          color: active ? s.primaryTint : s.fill,
          borderRadius: BorderRadius.circular(s.controlRadius),
          border: Border.all(
            color: active ? s.primary : s.fill.withValues(alpha: 0),
            width: 1.5,
          ),
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: s.text(12, color: s.muted)),
              Text(
                date == null ? '–' : scope.strings.formatDate(date),
                style: s.text(15, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card(startLabel, selection.start, selection.start == null),
          SizedBox(width: s.tokens.spaceSm),
          card(endLabel, selection.end, selection.isPending),
        ],
      ),
    );
  }
}
