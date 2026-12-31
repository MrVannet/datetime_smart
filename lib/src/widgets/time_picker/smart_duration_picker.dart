import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../extensions/duration_extensions.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../common/smart_wheel_picker.dart';

/// Picks a length of time with hour, minute and optional second wheels.
class SmartDurationPicker extends SmartPicker<Duration> {
  /// Creates a duration picker.
  const SmartDurationPicker({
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
    this.min = Duration.zero,
    this.max = const Duration(hours: 23, minutes: 59, seconds: 59),
    this.minuteInterval = 1,
    this.showSeconds = false,
    this.presets = const [],
  }) : assert(minuteInterval >= 1 && minuteInterval <= 30);

  /// Shortest duration. Shorter selections move to it.
  final Duration min;

  /// Longest duration. Longer selections move to it.
  final Duration max;

  /// Minute step.
  final int minuteInterval;

  /// Whether to show a second wheel.
  final bool showSeconds;

  /// Durations offered as shortcuts.
  final List<Duration> presets;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<Duration?> show({
    required BuildContext context,
    Duration initialDuration = Duration.zero,
    Duration min = Duration.zero,
    Duration max = const Duration(hours: 23, minutes: 59, seconds: 59),
    int minuteInterval = 1,
    bool showSeconds = false,
    List<Duration> presets = const [],
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<Duration>(
    context: context,
    initialValue: _clamp(initialDuration, min, max),
    title: (l) => title ?? l.selectDuration,
    headline: (d, l) =>
        l.localizeDigits(d.toClockString(alwaysShowHours: true)),
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartDurationPicker(
      controller: value,
      min: min,
      max: max,
      minuteInterval: minuteInterval,
      showSeconds: showSeconds,
      presets: presets,
      showSurface: false,
    ),
  );

  static Duration _clamp(Duration d, Duration min, Duration max) => d < min
      ? min
      : d > max
      ? max
      : d;

  @override
  State<SmartDurationPicker> createState() => _SmartDurationPickerState();
}

class _SmartDurationPickerState
    extends SmartPickerState<Duration, SmartDurationPicker> {
  void _set({int? hours, int? minutes, int? seconds}) {
    final d = value ?? widget.min;
    select(
      SmartDurationPicker._clamp(
        Duration(
          hours: hours ?? d.inHours,
          minutes: minutes ?? d.inMinutes.remainder(60),
          seconds: seconds ?? d.inSeconds.remainder(60),
        ),
        widget.min,
        widget.max,
      ),
    );
  }

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final l = scope.strings;
    final gap = scope.style.tokens.spaceSm;
    final d = value ?? widget.min;
    final step = widget.minuteInterval;
    Widget wheel(
      String label,
      List<int> items,
      int current,
      ValueChanged<int> onChanged, {
      bool looping = true,
    }) => SmartWheelPicker<int>(
      items: items,
      value: current,
      looping: looping,
      showIndicator: false,
      semanticLabel: label,
      labelBuilder: (n) => l.number(n, width: 2),
      onChanged: onChanged,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartWheelGroup(
          labels: [l.hour, l.minute, if (widget.showSeconds) l.second],
          children: [
            wheel(
              l.hour,
              [for (var h = 0; h <= widget.max.inHours; h++) h],
              d.inHours,
              (h) => _set(hours: h),
              looping: false,
            ),
            wheel(
              l.minute,
              [for (var m = 0; m < 60; m += step) m],
              d.inMinutes.remainder(60) ~/ step * step,
              (m) => _set(minutes: m),
            ),
            if (widget.showSeconds)
              wheel(
                l.second,
                [for (var s = 0; s < 60; s++) s],
                d.inSeconds.remainder(60),
                (s) => _set(seconds: s),
              ),
          ],
        ),
        if (widget.presets.isNotEmpty) ...[
          SizedBox(height: gap),
          Wrap(
            spacing: gap,
            runSpacing: gap,
            alignment: WrapAlignment.center,
            children: [
              for (final preset in widget.presets)
                SmartButton(
                  label: l.localizeDigits(preset.toClockString()),
                  compact: true,
                  kind: preset == value
                      ? SmartButtonKind.filled
                      : SmartButtonKind.tonal,
                  selected: preset == value,
                  onPressed: () => select(preset),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
