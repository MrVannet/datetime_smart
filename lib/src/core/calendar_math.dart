import 'dart:math' as math;

import 'package:timezone/timezone.dart' as tz;

/// Low-level calendar helpers shared by the extensions and widgets.
///
/// All methods do *calendar* arithmetic on wall-clock fields. They never add
/// fixed 24-hour durations, so they are unaffected by daylight saving time.
abstract final class SmartCalendarMath {
  /// Whether [year] is a leap year in the Gregorian calendar.
  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  /// The number of days in [month] (1–12) of [year].
  static int daysInMonth(int year, int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return month == 2 && isLeapYear(year) ? 29 : days[month - 1];
  }

  /// Builds a date-time of the same kind as [like] (UTC, local or zoned).
  static DateTime rebuild(
    DateTime like,
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
    int microsecond = 0,
  ]) {
    if (like is tz.TZDateTime) {
      return tz.TZDateTime(
        like.location,
        year,
        month,
        day,
        hour,
        minute,
        second,
        millisecond,
        microsecond,
      );
    }
    return like.isUtc
        ? DateTime.utc(
            year,
            month,
            day,
            hour,
            minute,
            second,
            millisecond,
            microsecond,
          )
        : DateTime(
            year,
            month,
            day,
            hour,
            minute,
            second,
            millisecond,
            microsecond,
          );
  }

  /// Returns [value] on another calendar day, keeping its wall-clock time.
  static DateTime withDate(DateTime value, int year, int month, int day) =>
      rebuild(
        value,
        year,
        month,
        day,
        value.hour,
        value.minute,
        value.second,
        value.millisecond,
        value.microsecond,
      );

  /// [value] without its time of day.
  static DateTime dateOnly(DateTime value) =>
      rebuild(value, value.year, value.month, value.day);

  /// Adds calendar [days], keeping the wall-clock time.
  static DateTime addDays(DateTime value, int days) =>
      withDate(value, value.year, value.month, value.day + days);

  /// Adds calendar [months], clamping to the last day of the target month.
  static DateTime addMonths(DateTime value, int months) {
    final index = value.year * 12 + value.month - 1 + months;
    final year = index ~/ 12;
    final month = index % 12 + 1;
    return withDate(
      value,
      year,
      month,
      math.min(value.day, daysInMonth(year, month)),
    );
  }

  /// The signed number of calendar days from [from] to [to].
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// The signed number of calendar months from [from] to [to].
  static int monthsBetween(DateTime from, DateTime to) =>
      (to.year - from.year) * 12 + to.month - from.month;

  /// The first day of the week containing [value].
  ///
  /// [firstDayOfWeek] uses [DateTime.monday]–[DateTime.sunday].
  static DateTime startOfWeek(
    DateTime value, [
    int firstDayOfWeek = DateTime.monday,
  ]) {
    RangeError.checkValueInInterval(firstDayOfWeek, 1, 7, 'firstDayOfWeek');
    return rebuild(
      value,
      value.year,
      value.month,
      value.day - (value.weekday - firstDayOfWeek + 7) % 7,
    );
  }

  /// Whether two values fall on the same wall-clock calendar day.
  static bool isSameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  /// The ISO 8601 week number (1–53).
  static int isoWeekNumber(DateTime value) {
    final date = DateTime.utc(value.year, value.month, value.day);
    // The ISO week belongs to the year containing its Thursday.
    final thursday = date.add(Duration(days: 4 - date.weekday));
    return thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7 + 1;
  }
}
