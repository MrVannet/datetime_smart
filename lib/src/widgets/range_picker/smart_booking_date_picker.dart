import 'package:material_ui/material_ui.dart';

import '../../constants/smart_defaults.dart';
import '../../controllers/smart_calendar_controller.dart';
import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../models/smart_date_range.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';
import 'smart_date_range_picker.dart';

/// Picks check-in and check-out dates.
///
/// Dates disabled by the constraints are *nights* that cannot be booked, so a
/// stay may still end on such a day.
class SmartBookingDatePicker extends SmartPicker<SmartDateRange> {
  /// Creates a booking picker.
  const SmartBookingDatePicker({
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
    this.minNights = 1,
    this.maxNights,
    this.priceLabel,
    this.summaryBuilder,
  }) : assert(minNights >= 1);

  /// Which nights can be booked.
  final SmartDateConstraints? constraints;

  /// Shortest stay.
  final int minNights;

  /// Longest stay.
  final int? maxNights;

  /// Price shown for a night, already formatted.
  final String? Function(DateTime night)? priceLabel;

  /// Extra content for a complete stay, such as the total price.
  final Widget Function(BuildContext context, SmartDateRange stay)?
  summaryBuilder;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<SmartDateRange?> show({
    required BuildContext context,
    SmartDateRange? initialStay,
    SmartDateConstraints? constraints,
    int minNights = 1,
    int? maxNights,
    String? Function(DateTime night)? priceLabel,
    Widget Function(BuildContext context, SmartDateRange stay)? summaryBuilder,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<SmartDateRange>(
    context: context,
    initialValue: initialStay,
    title: (l) => title ?? l.selectDates,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    maxWidth: kSmartPickerMaxWidth * 2,
    builder: (context, value) => SmartBookingDatePicker(
      controller: value,
      constraints: constraints,
      minNights: minNights,
      maxNights: maxNights,
      priceLabel: priceLabel,
      summaryBuilder: summaryBuilder,
      showSurface: false,
    ),
  );

  @override
  State<SmartBookingDatePicker> createState() => _SmartBookingDatePickerState();
}

class _SmartBookingDatePickerState
    extends SmartPickerState<SmartDateRange, SmartBookingDatePicker>
    with SmartCalendarBacked<SmartDateRange, SmartBookingDatePicker> {
  @override
  double get maxWidth => kSmartPickerMaxWidth * 2;

  @override
  SmartCalendarSelection toSelection(SmartDateRange? value) =>
      rangeSelection(value);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final limits = widget.constraints ?? SmartDateConstraints();
    final stay = value;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SmartRangeSummary(
            startLabel: l.checkIn,
            endLabel: l.checkOut,
            selection: calendar.selection,
          ),
          SmartCalendar(
            controller: calendar,
            selectionMode: SmartCalendarSelectionMode.range,
            constraints: limits,
            minRangeDays: widget.minNights + 1,
            maxRangeDays: widget.maxNights == null
                ? null
                : widget.maxNights! + 1,
            rangePredicate: (start, end) => limits.isRangeSelectable(
              start,
              SmartCalendarMath.addDays(end, -1),
            ),
            daySubtitle: widget.priceLabel == null
                ? null
                : (day) =>
                      limits.isSelectable(day) ? widget.priceLabel!(day) : null,
            monthsVisible: constraints.maxWidth >= 640 ? 2 : 1,
            showSurface: false,
            onSelectionChanged: (selection) {
              setState(() {});
              select(selection.range);
            },
          ),
          if (stay != null)
            Padding(
              padding: EdgeInsets.only(top: s.tokens.spaceSm),
              child: Row(
                children: [
                  Icon(Icons.nights_stay_rounded, size: 18, color: s.primary),
                  SizedBox(width: s.tokens.spaceSm),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(l.nights(stay.nights), style: s.body),
                    ),
                  ),
                  if (widget.summaryBuilder != null)
                    widget.summaryBuilder!(context, stay),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
