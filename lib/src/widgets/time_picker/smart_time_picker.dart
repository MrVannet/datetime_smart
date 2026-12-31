import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../enums/smart_enums.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../utilities/smart_time_math.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../common/smart_wheel_picker.dart';
import 'clock_dial.dart';

/// Picks a time of day on a clock face, with digits, or with wheels.
class SmartTimePicker extends SmartPicker<TimeOfDay> {
  /// Creates a time picker.
  const SmartTimePicker({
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
    this.mode = SmartTimePickerMode.analog,
    this.minuteInterval = 1,
    this.minTime,
    this.maxTime,
    this.use24HourFormat,
  }) : assert(minuteInterval >= 1 && minuteInterval <= 30);

  /// Input method.
  final SmartTimePickerMode mode;

  /// Minute step.
  final int minuteInterval;

  /// Earliest time. Earlier selections move to it.
  final TimeOfDay? minTime;

  /// Latest time. Later selections move to it.
  final TimeOfDay? maxTime;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<TimeOfDay?> show({
    required BuildContext context,
    TimeOfDay? initialTime,
    SmartTimePickerMode mode = SmartTimePickerMode.analog,
    int minuteInterval = 1,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
    bool? use24HourFormat,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<TimeOfDay>(
    context: context,
    initialValue: SmartTimeMath.clamp(
      SmartTimeMath.snap(
        initialTime ?? const TimeOfDay(hour: 12, minute: 0),
        minuteInterval,
      ),
      minTime,
      maxTime,
    ),
    title: (l) => title ?? l.selectTime,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartTimePicker(
      controller: value,
      mode: mode,
      minuteInterval: minuteInterval,
      minTime: minTime,
      maxTime: maxTime,
      use24HourFormat: use24HourFormat,
      showSurface: false,
    ),
  );

  @override
  State<SmartTimePicker> createState() => _SmartTimePickerState();
}

class _SmartTimePickerState
    extends SmartPickerState<TimeOfDay, SmartTimePicker> {
  bool _editMinutes = false;

  TimeOfDay get _time => value ?? const TimeOfDay(hour: 12, minute: 0);

  void _set(TimeOfDay time) => select(
    SmartTimeMath.clamp(
      SmartTimeMath.snap(time, widget.minuteInterval),
      widget.minTime,
      widget.maxTime,
    ),
  );

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final use24Hour = widget.use24HourFormat ?? scope.use24HourFormat;
    return switch (widget.mode) {
      SmartTimePickerMode.analog => _buildAnalog(scope, use24Hour),
      SmartTimePickerMode.digital => _buildDigital(scope, use24Hour),
      SmartTimePickerMode.wheel => _buildWheels(scope, use24Hour),
    };
  }

  int _displayHour(bool use24Hour) => use24Hour
      ? _time.hour
      : _time.hourOfPeriod == 0
      ? 12
      : _time.hourOfPeriod;

  Widget _periodSwitch(SmartScopeData scope) => SmartSegmentedControl<bool>(
    options: {false: scope.strings.am, true: scope.strings.pm},
    value: _time.hour >= 12,
    onChanged: (pm) =>
        _set(_time.replacing(hour: _time.hour % 12 + (pm ? 12 : 0))),
  );

  Widget _buildAnalog(SmartScopeData scope, bool use24Hour) {
    final s = scope.style;
    final l = scope.strings;
    Widget part(int number, bool minutes) {
      final active = minutes == _editMinutes;
      final text = l.number(number, width: 2);
      return SmartTappable(
        onTap: () => setState(() => _editMinutes = minutes),
        selected: active,
        semanticLabel: '${minutes ? l.minute : l.hour} $text',
        builder: (context, state) => AnimatedContainer(
          duration: scope.animation.transition,
          padding: EdgeInsets.symmetric(
            horizontal: s.tokens.spaceMd,
            vertical: s.tokens.spaceXs,
          ),
          decoration: BoxDecoration(
            color: active || state.hovered ? s.primaryTint : s.fill,
            borderRadius: BorderRadius.circular(s.controlRadius),
            border: Border.all(
              color: active ? s.primary : s.fill.withValues(alpha: 0),
              width: 2,
            ),
          ),
          child: SmartAnimatedDigits(
            text,
            style: s.text(38, weight: FontWeight.w700),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              part(_displayHour(use24Hour), false),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s.tokens.spaceXs),
                child: ExcludeSemantics(
                  child: Text(':', style: s.text(38, weight: FontWeight.w700)),
                ),
              ),
              part(_time.minute, true),
              if (!use24Hour) ...[
                SizedBox(width: s.tokens.spaceMd),
                SizedBox(width: 132, child: _periodSwitch(scope)),
              ],
            ],
          ),
        ),
        SizedBox(height: s.tokens.spaceLg),
        SmartClockDial(
          time: _time,
          editMinutes: _editMinutes,
          use24Hour: use24Hour,
          minuteInterval: widget.minuteInterval,
          onChanged: _set,
          onReleased: () {
            if (!_editMinutes) setState(() => _editMinutes = true);
          },
        ),
      ],
    );
  }

  Widget _buildDigital(SmartScopeData scope, bool use24Hour) {
    final s = scope.style;
    final l = scope.strings;
    final interval = widget.minuteInterval;
    Widget column(int number, String unit, int step) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartIconButton(
          icon: Icons.keyboard_arrow_up_rounded,
          label: '$unit +',
          onPressed: () => _set(
            SmartTimeMath.fromMinutes(SmartTimeMath.toMinutes(_time) + step),
          ),
        ),
        SmartAnimatedDigits(
          l.number(number, width: 2),
          semanticsLabel: '$unit ${l.number(number)}',
          style: s.text(64, weight: FontWeight.w700).copyWith(height: 1.15),
        ),
        SmartIconButton(
          icon: Icons.keyboard_arrow_down_rounded,
          label: '$unit −',
          onPressed: () => _set(
            SmartTimeMath.fromMinutes(SmartTimeMath.toMinutes(_time) - step),
          ),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              column(_displayHour(use24Hour), l.hour, 60),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s.tokens.spaceSm),
                child: ExcludeSemantics(
                  child: Text(':', style: s.text(56, weight: FontWeight.w700)),
                ),
              ),
              column(_time.minute, l.minute, interval),
            ],
          ),
        ),
        if (!use24Hour) ...[
          SizedBox(height: s.tokens.spaceMd),
          _periodSwitch(scope),
        ],
      ],
    );
  }

  Widget _buildWheels(SmartScopeData scope, bool use24Hour) {
    final l = scope.strings;
    final hours = use24Hour
        ? [for (var h = 0; h < 24; h++) h]
        : [12, for (var h = 1; h < 12; h++) h];
    return SmartWheelGroup(
      children: [
        SmartWheelPicker<int>(
          items: hours,
          value: _displayHour(use24Hour),
          looping: true,
          showIndicator: false,
          semanticLabel: l.hour,
          labelBuilder: (hour) => l.number(hour, width: use24Hour ? 2 : 1),
          onChanged: (hour) => _set(
            _time.replacing(
              hour: use24Hour ? hour : hour % 12 + (_time.hour >= 12 ? 12 : 0),
            ),
          ),
        ),
        SmartWheelPicker<int>(
          items: [for (var m = 0; m < 60; m += widget.minuteInterval) m],
          value: SmartTimeMath.snap(_time, widget.minuteInterval).minute,
          looping: true,
          showIndicator: false,
          semanticLabel: l.minute,
          labelBuilder: (minute) => l.number(minute, width: 2),
          onChanged: (minute) => _set(_time.replacing(minute: minute)),
        ),
        if (!use24Hour)
          SmartWheelPicker<bool>(
            items: const [false, true],
            value: _time.hour >= 12,
            showIndicator: false,
            semanticLabel: '${l.am} / ${l.pm}',
            labelBuilder: (pm) => pm ? l.pm : l.am,
            onChanged: (pm) =>
                _set(_time.replacing(hour: _time.hour % 12 + (pm ? 12 : 0))),
          ),
      ],
    );
  }
}
