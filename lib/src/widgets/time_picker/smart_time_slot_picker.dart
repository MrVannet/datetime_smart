import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../utilities/smart_time_math.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';

/// A bookable period of a day.
@immutable
class SmartTimeSlot {
  /// Creates a slot.
  const SmartTimeSlot({
    required this.start,
    this.duration = const Duration(minutes: 30),
    this.isAvailable = true,
  });

  /// Generates slots every [interval] that end no later than [end].
  static List<SmartTimeSlot> generate({
    required TimeOfDay start,
    required TimeOfDay end,
    Duration interval = const Duration(minutes: 30),
    Duration? duration,
    bool Function(TimeOfDay start)? isAvailable,
  }) {
    if (interval.inMinutes < 1) {
      throw ArgumentError.value(interval, 'interval', 'must be >= 1 minute');
    }
    final length = duration ?? interval;
    final last = SmartTimeMath.toMinutes(end) - length.inMinutes;
    return [
      for (
        var minute = SmartTimeMath.toMinutes(start);
        minute <= last;
        minute += interval.inMinutes
      )
        SmartTimeSlot(
          start: SmartTimeMath.fromMinutes(minute),
          duration: length,
          isAvailable:
              isAvailable?.call(SmartTimeMath.fromMinutes(minute)) ?? true,
        ),
    ];
  }

  /// Start time.
  final TimeOfDay start;

  /// Length.
  final Duration duration;

  /// Whether the slot can be selected.
  final bool isAvailable;

  /// End time.
  TimeOfDay get end => SmartTimeMath.fromMinutes(
    SmartTimeMath.toMinutes(start) + duration.inMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is SmartTimeSlot &&
      other.start == start &&
      other.duration == duration;

  @override
  int get hashCode => Object.hash(start, duration);
}

/// Picks one of several time slots.
class SmartTimeSlotPicker extends SmartPicker<SmartTimeSlot> {
  /// Creates a slot picker.
  const SmartTimeSlotPicker({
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
    required this.slots,
    this.showEndTime = false,
    this.use24HourFormat,
  });

  /// Slots offered; unavailable ones are shown but disabled.
  final List<SmartTimeSlot> slots;

  /// Shows "9:00 – 9:30" instead of "9:00".
  final bool showEndTime;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<SmartTimeSlot?> show({
    required BuildContext context,
    required List<SmartTimeSlot> slots,
    SmartTimeSlot? initialSlot,
    bool showEndTime = false,
    bool? use24HourFormat,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<SmartTimeSlot>(
    context: context,
    initialValue: initialSlot,
    title: (l) => title ?? l.selectTime,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartTimeSlotPicker(
      controller: value,
      slots: slots,
      showEndTime: showEndTime,
      use24HourFormat: use24HourFormat,
      showSurface: false,
    ),
  );

  @override
  State<SmartTimeSlotPicker> createState() => _SmartTimeSlotPickerState();
}

class _SmartTimeSlotPickerState
    extends SmartPickerState<SmartTimeSlot, SmartTimeSlotPicker> {
  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final use24Hour = widget.use24HourFormat ?? scope.use24HourFormat;
    String format(TimeOfDay time) =>
        l.formatTime(SmartTimeMath.toDateTime(time), use24Hour: use24Hour);

    if (widget.slots.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(s.tokens.spaceXl),
        child: Text(l.noResults, textAlign: TextAlign.center, style: s.caption),
      );
    }
    return Wrap(
      spacing: s.tokens.spaceSm,
      runSpacing: s.tokens.spaceSm,
      children: [
        for (final slot in widget.slots)
          _SlotChip(
            label: widget.showEndTime
                ? '${format(slot.start)} – ${format(slot.end)}'
                : format(slot.start),
            isAvailable: slot.isAvailable,
            isSelected: slot == value,
            onTap: () => select(slot),
          ),
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.label,
    required this.isAvailable,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isAvailable;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    if (isAvailable) {
      return SmartButton(
        label: label,
        compact: true,
        kind: isSelected ? SmartButtonKind.filled : SmartButtonKind.tonal,
        selected: isSelected,
        onPressed: onTap,
      );
    }
    return SmartTappable(
      onTap: null,
      semanticLabel: '$label, ${scope.strings.unavailable}',
      builder: (context, _) => Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(
          horizontal: s.tokens.spaceMd,
          vertical: s.tokens.spaceSm,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: s.outline),
          borderRadius: BorderRadius.circular(s.controlRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                style: s
                    .text(15, color: s.muted)
                    .copyWith(decoration: TextDecoration.lineThrough),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
