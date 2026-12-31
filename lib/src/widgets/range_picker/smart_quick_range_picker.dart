import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../controllers/smart_calendar_controller.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_date_constraints.dart';
import '../../models/smart_date_range.dart';
import '../../models/smart_quick_range.dart';
import '../../themes/smart_datetime_theme.dart';
import '../calendar/smart_calendar.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';

/// Picks a preset range such as "Last 7 days", or a custom one.
class SmartQuickRangePicker extends SmartPicker<SmartDateRange> {
  /// Creates a quick range picker.
  const SmartQuickRangePicker({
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
    this.presets = SmartQuickRange.values,
    this.constraints,
    this.onPresetChanged,
  });

  /// Presets offered, in order.
  final List<SmartQuickRange> presets;

  /// Limits of the custom range calendar.
  final SmartDateConstraints? constraints;

  /// Called with the chosen preset.
  final ValueChanged<SmartQuickRange>? onPresetChanged;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<SmartDateRange?> show({
    required BuildContext context,
    SmartDateRange? initialRange,
    List<SmartQuickRange> presets = SmartQuickRange.values,
    SmartDateConstraints? constraints,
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
    headline: (range, l) =>
        '${l.formatDate(range.start)} – ${l.formatDate(range.end)}',
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartQuickRangePicker(
      controller: value,
      presets: presets,
      constraints: constraints,
      showSurface: false,
    ),
  );

  @override
  State<SmartQuickRangePicker> createState() => _SmartQuickRangePickerState();
}

class _SmartQuickRangePickerState
    extends SmartPickerState<SmartDateRange, SmartQuickRangePicker>
    with SmartCalendarBacked<SmartDateRange, SmartQuickRangePicker> {
  bool _custom = false;

  @override
  SmartCalendarSelection toSelection(SmartDateRange? value) =>
      rangeSelection(value);

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SmartPresetChips(
        presets: widget.presets,
        selected: value,
        customSelected: _custom,
        isEnabled: (range) =>
            widget.constraints?.isRangeSelectable(range.start, range.end) ??
            true,
        onSelected: (preset, range) {
          setState(() => _custom = preset == SmartQuickRange.custom);
          widget.onPresetChanged?.call(preset);
          if (range != null) {
            select(range);
            valueReplaced();
          }
        },
      ),
      AnimatedSize(
        duration: scope.animation.enabled
            ? scope.animation.transition
            : const Duration(microseconds: 1),
        curve: scope.animation.transitionCurve,
        alignment: Alignment.topCenter,
        child: _custom
            ? SmartEntrance(
                child: SmartCalendar(
                  controller: calendar,
                  selectionMode: SmartCalendarSelectionMode.range,
                  constraints: widget.constraints,
                  showSurface: false,
                  onSelectionChanged: (selection) => select(selection.range),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    ],
  );
}

/// Preset ranges as selectable chips.
class SmartPresetChips extends StatelessWidget {
  /// Creates the chips.
  const SmartPresetChips({
    super.key,
    required this.presets,
    required this.selected,
    required this.onSelected,
    this.customSelected = false,
    this.isEnabled,
  });

  /// Presets, in order.
  final List<SmartQuickRange> presets;

  /// Range that highlights the first matching preset.
  final SmartDateRange? selected;

  /// Whether the custom chip is highlighted instead.
  final bool customSelected;

  /// Whether a resolved range may be chosen.
  final bool Function(SmartDateRange range)? isEnabled;

  /// Called with the preset and its range (null for custom).
  final void Function(SmartQuickRange preset, SmartDateRange? range) onSelected;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final gap = scope.style.tokens.spaceSm;
    final ranges = {
      for (final preset in presets)
        preset: preset.resolve(firstDayOfWeek: scope.firstDayOfWeek),
    };
    final active = customSelected
        ? SmartQuickRange.custom
        : selected == null
        ? null
        : presets.where((p) => ranges[p] == selected).firstOrNull;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final MapEntry(key: preset, value: range) in ranges.entries)
          SmartButton(
            label: scope.strings.quickRange(preset),
            compact: true,
            kind: preset == active
                ? SmartButtonKind.filled
                : SmartButtonKind.tonal,
            selected: preset == active,
            onPressed: range != null && !(isEnabled?.call(range) ?? true)
                ? null
                : () => onSelected(preset, range),
          ),
      ],
    );
  }
}
