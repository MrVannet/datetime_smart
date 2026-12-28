import 'package:flutter/foundation.dart';

import '../constants/smart_defaults.dart';
import '../core/calendar_math.dart';

/// Decides whether a date can be selected.
typedef SmartDatePredicate = bool Function(DateTime date);

/// Limits which dates a picker accepts.
@immutable
class SmartDateConstraints {
  /// Creates constraints. All rules must pass for a date to be selectable.
  SmartDateConstraints({
    DateTime? firstDate,
    DateTime? lastDate,
    Iterable<DateTime> disabledDates = const [],
    this.disabledWeekdays = const {},
    this.selectableDayPredicate,
  }) : firstDate = SmartCalendarMath.dateOnly(
         firstDate ?? kSmartDefaultFirstDate,
       ),
       lastDate = SmartCalendarMath.dateOnly(lastDate ?? kSmartDefaultLastDate),
       _disabled = {
         for (final d in disabledDates) DateTime.utc(d.year, d.month, d.day),
       } {
    if (this.lastDate.isBefore(this.firstDate)) {
      throw ArgumentError('lastDate must not be before firstDate');
    }
  }

  /// Earliest selectable day.
  final DateTime firstDate;

  /// Latest selectable day.
  final DateTime lastDate;

  /// Weekdays (1 = Monday … 7 = Sunday) that cannot be selected.
  final Set<int> disabledWeekdays;

  /// Custom rule; return false to disable a day.
  final SmartDatePredicate? selectableDayPredicate;

  final Set<DateTime> _disabled;

  /// Whether [date] lies between [firstDate] and [lastDate].
  bool isInBounds(DateTime date) =>
      SmartCalendarMath.daysBetween(firstDate, date) >= 0 &&
      SmartCalendarMath.daysBetween(date, lastDate) >= 0;

  /// Whether [date] can be selected.
  bool isSelectable(DateTime date) =>
      isInBounds(date) &&
      !disabledWeekdays.contains(date.weekday) &&
      !_disabled.contains(DateTime.utc(date.year, date.month, date.day)) &&
      (selectableDayPredicate?.call(date) ?? true);

  /// Whether every day from [start] to [end] can be selected.
  bool isRangeSelectable(DateTime start, DateTime end) {
    final days = SmartCalendarMath.daysBetween(start, end);
    for (var i = 0; i <= days; i++) {
      if (!isSelectable(SmartCalendarMath.addDays(start, i))) return false;
    }
    return true;
  }

  /// Moves [date] into bounds, ignoring the other rules.
  DateTime clamp(DateTime date) {
    if (SmartCalendarMath.daysBetween(date, firstDate) > 0) return firstDate;
    if (SmartCalendarMath.daysBetween(lastDate, date) > 0) return lastDate;
    return date;
  }
}
