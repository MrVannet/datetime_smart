import 'package:clock/clock.dart';

import '../core/calendar_math.dart';
import 'smart_date_range.dart';

/// Preset ranges relative to today.
enum SmartQuickRange {
  /// The current day.
  today,

  /// The previous day.
  yesterday,

  /// Seven days ending today.
  last7Days,

  /// Thirty days ending today.
  last30Days,

  /// The whole current week.
  thisWeek,

  /// The whole previous week.
  lastWeek,

  /// The whole current month.
  thisMonth,

  /// The whole previous month.
  lastMonth,

  /// The whole current year.
  thisYear,

  /// The whole previous year.
  lastYear,

  /// Chosen by the user in a calendar.
  custom;

  /// Resolves the preset for [now] (default: the current time).
  ///
  /// Returns null for [custom].
  SmartDateRange? resolve({
    DateTime? now,
    int firstDayOfWeek = DateTime.monday,
  }) {
    final today = SmartCalendarMath.dateOnly(now ?? clock.now());
    final y = today.year;
    final m = today.month;
    DateTime day(int offset) => SmartCalendarMath.addDays(today, offset);
    DateTime at(int year, int month, int d) =>
        SmartCalendarMath.rebuild(today, year, month, d);
    final week = SmartCalendarMath.startOfWeek(today, firstDayOfWeek);
    return switch (this) {
      SmartQuickRange.today => SmartDateRange(today, today),
      SmartQuickRange.yesterday => SmartDateRange(day(-1), day(-1)),
      SmartQuickRange.last7Days => SmartDateRange(day(-6), today),
      SmartQuickRange.last30Days => SmartDateRange(day(-29), today),
      SmartQuickRange.thisWeek => SmartDateRange(
        week,
        SmartCalendarMath.addDays(week, 6),
      ),
      SmartQuickRange.lastWeek => SmartDateRange(
        SmartCalendarMath.addDays(week, -7),
        SmartCalendarMath.addDays(week, -1),
      ),
      SmartQuickRange.thisMonth => SmartDateRange(at(y, m, 1), at(y, m + 1, 0)),
      SmartQuickRange.lastMonth => SmartDateRange(at(y, m - 1, 1), at(y, m, 0)),
      SmartQuickRange.thisYear => SmartDateRange(at(y, 1, 1), at(y, 12, 31)),
      SmartQuickRange.lastYear => SmartDateRange(
        at(y - 1, 1, 1),
        at(y - 1, 12, 31),
      ),
      SmartQuickRange.custom => null,
    };
  }
}
