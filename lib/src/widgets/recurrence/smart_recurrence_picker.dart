import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../models/smart_recurrence_rule.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_picker.dart';
import '../common/smart_presenter.dart';
import '../common/smart_scope.dart';
import '../date_picker/smart_date_picker.dart';

enum _End { never, onDate, after }

/// Builds a repeating date rule and previews its next dates.
class SmartRecurrencePicker extends SmartPicker<SmartRecurrenceRule> {
  /// Creates a recurrence picker.
  const SmartRecurrencePicker({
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
    this.startDate,
    this.previewCount = 4,
  });

  /// First date of the series; today by default.
  final DateTime? startDate;

  /// Number of dates previewed.
  final int previewCount;

  /// Opens a modal picker. Completes with null if it was cancelled.
  static Future<SmartRecurrenceRule?> show({
    required BuildContext context,
    SmartRecurrenceRule? initialRule,
    DateTime? startDate,
    SmartPresentation presentation = SmartPresentation.adaptive,
    SmartDateTimeStyle? style,
    Locale? locale,
    SmartDateTimeTheme? theme,
    bool? enableAnimation,
    bool? enableHaptics,
    String? title,
  }) => showSmartPicker<SmartRecurrenceRule>(
    context: context,
    initialValue: initialRule ?? SmartRecurrenceRule(),
    title: (l) => title ?? l.selectDates,
    presentation: presentation,
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    builder: (context, value) => SmartRecurrencePicker(
      controller: value,
      startDate: startDate,
      showSurface: false,
    ),
  );

  @override
  State<SmartRecurrencePicker> createState() => _SmartRecurrencePickerState();
}

class _SmartRecurrencePickerState
    extends SmartPickerState<SmartRecurrenceRule, SmartRecurrencePicker> {
  SmartRecurrenceRule get _rule => value ?? SmartRecurrenceRule();

  DateTime get _start =>
      SmartCalendarMath.dateOnly(widget.startDate ?? clock.now());

  @override
  Widget buildPicker(BuildContext context, SmartScopeData scope) {
    final s = scope.style;
    final l = scope.strings;
    final rule = _rule;
    final gap = SizedBox(height: s.tokens.spaceLg);
    final end = rule.count != null
        ? _End.after
        : rule.until != null
        ? _End.onDate
        : _End.never;
    final days = rule.weekdays.isEmpty ? {_start.weekday} : rule.weekdays;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SmartSegmentedControl<SmartRecurrenceFrequency>(
          options: {
            for (final f in SmartRecurrenceFrequency.values)
              f: _capitalize(l.frequencyUnit(f, 1)),
          },
          value: rule.frequency,
          onChanged: (f) => select(rule.copyWith(frequency: f)),
        ),
        gap,
        _Stepper(
          label: l.repeatEvery,
          value: rule.interval,
          max: 99,
          text:
              '${l.number(rule.interval)} '
              '${l.frequencyUnit(rule.frequency, rule.interval)}',
          onChanged: (n) => select(rule.copyWith(interval: n)),
        ),
        if (rule.frequency == SmartRecurrenceFrequency.weekly) ...[
          gap,
          Text(l.repeatOn, style: s.caption),
          SizedBox(height: s.tokens.spaceSm),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: _weekday(
                    scope,
                    (scope.firstDayOfWeek - 1 + i) % 7 + 1,
                    days,
                  ),
                ),
            ],
          ),
        ],
        gap,
        Text(l.ends, style: s.caption),
        SizedBox(height: s.tokens.spaceSm),
        SmartSegmentedControl<_End>(
          options: {
            _End.never: l.never,
            _End.onDate: l.onDate,
            _End.after: l.after,
          },
          value: end,
          onChanged: (next) => select(switch (next) {
            _End.never => rule.copyWith(neverEnds: true),
            _End.onDate => rule.copyWith(
              until: SmartCalendarMath.addMonths(_start, 3),
            ),
            _End.after => rule.copyWith(count: 10),
          }),
        ),
        if (rule.count case final count?) ...[
          SizedBox(height: s.tokens.spaceMd),
          _Stepper(
            label: l.after,
            value: count,
            max: 999,
            text: l.occurrences(count),
            onChanged: (n) => select(rule.copyWith(count: n)),
          ),
        ],
        if (rule.until case final until?) ...[
          SizedBox(height: s.tokens.spaceMd),
          SmartButton(
            label: l.formatDate(until),
            icon: Icons.event_rounded,
            kind: SmartButtonKind.tonal,
            onPressed: () async {
              final picked = await SmartDatePicker.show(
                context: context,
                initialDate: until,
                firstDate: _start,
              );
              if (picked != null && mounted) {
                select(_rule.copyWith(until: picked));
              }
            },
          ),
        ],
        gap,
        Text(l.nextDates, style: s.caption),
        SizedBox(height: s.tokens.spaceXs),
        for (final date in rule.occurrences(_start).take(widget.previewCount))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(l.formatFullDate(date), style: s.text(14)),
          ),
      ],
    );
  }

  // Safe for scripts without case, such as Khmer.
  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

  Widget _weekday(SmartScopeData scope, int day, Set<int> days) {
    final s = scope.style;
    final selected = days.contains(day);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: SmartTappable(
        semanticLabel: scope.strings.weekdays[day - 1],
        selected: selected,
        onTap: () {
          final next = {...days};
          // At least one weekday must stay selected.
          if (!next.remove(day)) {
            next.add(day);
          } else if (next.isEmpty) {
            return;
          }
          select(_rule.copyWith(weekdays: next));
        },
        builder: (context, state) => AnimatedContainer(
          duration: scope.animation.transition,
          height: 48,
          alignment: Alignment.center,
          decoration: selected
              ? s.selection(radius: s.controlRadius)
              : BoxDecoration(
                  color: state.hovered ? s.primaryTint : s.fill,
                  borderRadius: BorderRadius.circular(s.controlRadius),
                ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              scope.strings.narrowWeekdays[day - 1],
              style: s.text(
                14,
                weight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? s.onPrimary : s.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.max,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final String text;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: s.caption),
              Semantics(
                liveRegion: true,
                child: Text(text, style: s.text(17, weight: FontWeight.w700)),
              ),
            ],
          ),
        ),
        SmartIconButton(
          icon: Icons.remove_rounded,
          label: '$label −',
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
        ),
        SmartIconButton(
          icon: Icons.add_rounded,
          label: '$label +',
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}
