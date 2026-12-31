import 'package:material_ui/material_ui.dart';

import '../../controllers/smart_calendar_controller.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/day_cell.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import 'smart_date_picker.dart';

/// Picks any number of individual dates. The value is sorted.
class SmartMultiDatePicker extends SmartPicker<List<DateTime>> {
  /// Creates a multi-date picker.
  const SmartMultiDatePicker({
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
    this.maxSelection,
    this.dayBuilder,
  });

  /// Which dates can be selected.
  final SmartDateConstraints? constraints;

  /// Most dates that can be selected.
  final int? maxSelection;

  /// Replaces the content of day cells.
  final SmartDayBuilder? dayBuilder;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<List<DateTime>?> show({
    required BuildContext context,
    List<DateTime> initialDates = const [],
    SmartDateConstraints? constraints,
    int? maxSelection,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<List<DateTime>>(
    context: context,
    initialValue: initialDates,
    title: (l) => title ?? l.selectDates,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartMultiDatePicker(
      controller: value,
      constraints: constraints,
      maxSelection: maxSelection,
      showSurface: false,
    ),
  );

  @override
  State<SmartMultiDatePicker> createState() => _SmartMultiDatePickerState();
}

class _SmartMultiDatePickerState
    extends SmartPickerState<List<DateTime>, SmartMultiDatePicker>
    with SmartCalendarBacked<List<DateTime>, SmartMultiDatePicker> {
  @override
  SmartCalendarSelection toSelection(List<DateTime>? value) =>
      SmartCalendarSelection.multiple(value ?? const []);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    final count = value?.length ?? 0;
    final max = widget.maxSelection;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartCalendar(
          controller: calendar,
          selectionMode: SmartCalendarSelectionMode.multiple,
          constraints: widget.constraints,
          maxSelection: max,
          dayBuilder: widget.dayBuilder,
          showSurface: false,
          onSelectionChanged: (selection) => select(selection.dates),
        ),
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  max == null
                      ? l.selectedCount(count)
                      : '${l.selectedCount(count)} / ${l.number(max)}',
                  style: scope.style.caption,
                ),
              ),
            ),
            SmartButton(
              label: l.clear,
              kind: SmartButtonKind.text,
              compact: true,
              onPressed: count == 0
                  ? null
                  : () {
                      calendar.clear();
                      select(const []);
                    },
            ),
          ],
        ),
      ],
    );
  }
}
