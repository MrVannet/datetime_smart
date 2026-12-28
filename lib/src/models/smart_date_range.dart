import 'package:flutter/foundation.dart';

import '../core/calendar_math.dart';

/// An inclusive range of calendar days.
@immutable
class SmartDateRange {
  /// Creates a range from [start] to [end]; time of day is dropped.
  ///
  /// The dates are swapped if they are out of order.
  factory SmartDateRange(DateTime start, DateTime end) {
    final a = SmartCalendarMath.dateOnly(start);
    final b = SmartCalendarMath.dateOnly(end);
    return SmartCalendarMath.daysBetween(a, b) < 0
        ? SmartDateRange._(b, a)
        : SmartDateRange._(a, b);
  }

  const SmartDateRange._(this.start, this.end);

  /// First day.
  final DateTime start;

  /// Last day, included in the range.
  final DateTime end;

  /// Number of days, counting both ends.
  int get dayCount => nights + 1;

  /// Number of nights between the two days.
  int get nights => SmartCalendarMath.daysBetween(start, end);

  /// Whether [date]'s calendar day is inside the range.
  bool contains(DateTime date) =>
      SmartCalendarMath.daysBetween(start, date) >= 0 &&
      SmartCalendarMath.daysBetween(date, end) >= 0;

  /// Every day in the range, in order.
  Iterable<DateTime> get days =>
      Iterable.generate(dayCount, (i) => SmartCalendarMath.addDays(start, i));

  @override
  bool operator ==(Object other) =>
      other is SmartDateRange &&
      SmartCalendarMath.isSameDay(start, other.start) &&
      SmartCalendarMath.isSameDay(end, other.end);

  @override
  int get hashCode => Object.hash(
    start.year,
    start.month,
    start.day,
    end.year,
    end.month,
    end.day,
  );

  @override
  String toString() => 'SmartDateRange($start – $end)';
}
