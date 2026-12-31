import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_math.dart';
import '../../models/smart_date_constraints.dart';
import '../common/smart_scope.dart';
import '../common/smart_wheel_picker.dart';

/// Day, month and year wheels shared by the date and birthday pickers.
///
/// The day adjusts itself when a month is too short. Reports null while the
/// centred date is not selectable.
class SmartDateWheels extends StatefulWidget {
  /// Creates the wheels.
  const SmartDateWheels({
    super.key,
    required this.value,
    required this.constraints,
    required this.onChanged,
    this.initialDate,
  });

  /// Selected date.
  final DateTime? value;

  /// Limits.
  final SmartDateConstraints constraints;

  /// Called with the new date, or null if it cannot be selected.
  final ValueChanged<DateTime?> onChanged;

  /// Date centred while [value] is null; today by default.
  final DateTime? initialDate;

  @override
  State<SmartDateWheels> createState() => _SmartDateWheelsState();
}

class _SmartDateWheelsState extends State<SmartDateWheels> {
  late DateTime _shown = SmartCalendarMath.dateOnly(
    widget.constraints.clamp(widget.value ?? widget.initialDate ?? clock.now()),
  );

  @override
  void didUpdateWidget(SmartDateWheels oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value case final value?) {
      _shown = SmartCalendarMath.dateOnly(value);
    }
  }

  void _set({int? year, int? month, int? day}) {
    final y = year ?? _shown.year;
    final m = month ?? _shown.month;
    final last = SmartCalendarMath.daysInMonth(y, m);
    final wanted = day ?? _shown.day;
    final next = widget.constraints.clamp(
      SmartCalendarMath.rebuild(_shown, y, m, wanted > last ? last : wanted),
    );
    setState(() => _shown = next);
    widget.onChanged(widget.constraints.isSelectable(next) ? next : null);
  }

  static List<int> _range(int from, int to) => [
    for (var i = from; i <= to; i++) i,
  ];

  @override
  Widget build(BuildContext context) {
    final l = SmartScope.stringsOf(context);
    final c = widget.constraints;
    final days = SmartCalendarMath.daysInMonth(_shown.year, _shown.month);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartWheelGroup(
          flex: const [2, 3, 2],
          children: [
            SmartWheelPicker<int>(
              items: _range(1, days),
              value: _shown.day,
              looping: true,
              showIndicator: false,
              semanticLabel: l.day,
              labelBuilder: l.number,
              onChanged: (day) => _set(day: day),
            ),
            SmartWheelPicker<int>(
              items: _range(1, 12),
              value: _shown.month,
              looping: true,
              showIndicator: false,
              semanticLabel: l.month,
              labelBuilder: (month) => l.standaloneMonths[month - 1],
              onChanged: (month) => _set(month: month),
            ),
            SmartWheelPicker<int>(
              items: _range(c.firstDate.year, c.lastDate.year),
              value: _shown.year,
              showIndicator: false,
              semanticLabel: l.year,
              labelBuilder: l.number,
              onChanged: (year) => _set(year: year),
            ),
          ],
        ),
        // Tells the user why the date cannot be confirmed.
        if (!c.isSelectable(_shown))
          Semantics(
            liveRegion: true,
            child: Text(l.errorUnavailable, style: _errorStyle(context)),
          ),
      ],
    );
  }

  TextStyle _errorStyle(BuildContext context) {
    final s = SmartScope.styleOf(context);
    return s.text(13, color: s.error);
  }
}
