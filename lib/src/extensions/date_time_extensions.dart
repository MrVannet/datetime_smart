import 'package:clock/clock.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/calendar_math.dart';
import '../enums/smart_enums.dart';
import '../formatters/smart_date_formatter.dart';
import '../localization/smart_localizations.dart';
import '../timezone/smart_timezone.dart';
import '../utilities/smart_timestamp.dart';

/// "Now" expressed in the same zone as [value].
DateTime _nowLike(DateTime value) {
  final now = clock.now();
  if (value is tz.TZDateTime) return tz.TZDateTime.from(now, value.location);
  return value.isUtc ? now.toUtc() : now.toLocal();
}

/// Formatting helpers.
extension SmartDateFormatting on DateTime {
  /// Formats this value with a CLDR [pattern] such as `dd/MM/yyyy`.
  ///
  /// [locale] is a language tag such as `en` or `km`. When [nativeDigits] is
  /// true, digits use the locale's own numerals if it has them.
  String format(String pattern, {String? locale, bool nativeDigits = false}) =>
      SmartDateFormatter.format(
        this,
        pattern,
        locale: locale,
        nativeDigits: nativeDigits,
      );

  /// Describes this instant relative to [relativeTo] (default: now), in the
  /// past ("5 minutes ago") or in the future ("in 5 minutes").
  String timeAgo({
    String? locale,
    DateTime? relativeTo,
    bool nativeDigits = false,
  }) => SmartDateTimeLocalizations.lookupTag(
    locale,
    nativeDigits: nativeDigits,
  ).relativeTime(this, relativeTo ?? _nowLike(this));
}

/// Boolean and descriptive date properties.
///
/// Comparisons with "now" use `package:clock`, so they can be controlled in
/// tests with `withClock`.
extension SmartDateProperties on DateTime {
  /// Whether this is on the current calendar day.
  bool get isToday => isSameDay(_nowLike(this));

  /// Whether this is on the previous calendar day.
  bool get isYesterday =>
      SmartCalendarMath.daysBetween(this, _nowLike(this)) == 1;

  /// Whether this is on the next calendar day.
  bool get isTomorrow =>
      SmartCalendarMath.daysBetween(this, _nowLike(this)) == -1;

  /// Whether this is a Saturday or Sunday.
  ///
  /// Use `SmartBusinessCalendar` for other working weeks.
  bool get isWeekend =>
      weekday == DateTime.saturday || weekday == DateTime.sunday;

  /// Whether this is Monday to Friday.
  bool get isWeekday => !isWeekend;

  /// Whether this is in a leap year.
  bool get isLeapYear => SmartCalendarMath.isLeapYear(year);

  /// Whether this instant is before now.
  bool get isPast => isBefore(clock.now());

  /// Whether this instant is after now.
  bool get isFuture => isAfter(clock.now());

  /// Number of days in this value's month.
  int get daysInMonth => SmartCalendarMath.daysInMonth(year, month);

  /// Day of the year, from 1 to 366.
  int get dayOfYear => SmartCalendarMath.daysBetween(DateTime(year), this) + 1;

  /// ISO 8601 week number.
  int get isoWeekNumber => SmartCalendarMath.isoWeekNumber(this);

  /// Quarter of the year, from 1 to 4.
  int get quarter => (month - 1) ~/ 3 + 1;
}

/// First and last moments of calendar periods.
///
/// End boundaries are the last representable microsecond of the period.
extension SmartDateBoundaries on DateTime {
  DateTime _endBefore(int year, int month, int day) =>
      SmartCalendarMath.rebuild(
        this,
        year,
        month,
        day - 1,
        23,
        59,
        59,
        999,
        999,
      );

  /// This value without its time of day.
  DateTime get dateOnly => SmartCalendarMath.dateOnly(this);

  /// Midnight at the start of this day.
  DateTime get startOfDay => dateOnly;

  /// The last microsecond of this day.
  DateTime get endOfDay => _endBefore(year, month, day + 1);

  /// Monday 00:00 of this ISO week.
  DateTime get startOfWeek => startOfWeekFrom(DateTime.monday);

  /// The last microsecond of Sunday in this ISO week.
  DateTime get endOfWeek => endOfWeekFrom(DateTime.monday);

  /// Start of the week for a week beginning on [firstDayOfWeek].
  DateTime startOfWeekFrom(int firstDayOfWeek) =>
      SmartCalendarMath.startOfWeek(this, firstDayOfWeek);

  /// End of the week for a week beginning on [firstDayOfWeek].
  DateTime endOfWeekFrom(int firstDayOfWeek) {
    final start = startOfWeekFrom(firstDayOfWeek);
    return _endBefore(start.year, start.month, start.day + 7);
  }

  /// The first day of this month at midnight.
  DateTime get startOfMonth => SmartCalendarMath.rebuild(this, year, month, 1);

  /// The last microsecond of this month.
  DateTime get endOfMonth => _endBefore(year, month + 1, 1);

  /// 1 January at midnight.
  DateTime get startOfYear => SmartCalendarMath.rebuild(this, year, 1, 1);

  /// The last microsecond of 31 December.
  DateTime get endOfYear => _endBefore(year + 1, 1, 1);
}

/// Calendar arithmetic.
///
/// These methods move wall-clock fields: adding one day to 09:00 always gives
/// 09:00 the next day, even across a daylight saving change where only 23
/// hours elapse. For *elapsed* time, use [DateTime.add] with a [Duration].
///
/// Month and year arithmetic clamps to the end of the target month:
/// 31 January + 1 month is 28 (or 29) February.
extension SmartDateArithmetic on DateTime {
  /// Adds calendar [days].
  DateTime addDays(int days) => SmartCalendarMath.addDays(this, days);

  /// Adds calendar [weeks].
  DateTime addWeeks(int weeks) => addDays(weeks * 7);

  /// Adds calendar [months], clamping to the month end.
  DateTime addMonths(int months) => SmartCalendarMath.addMonths(this, months);

  /// Adds calendar [years]; 29 February clamps to 28 February.
  DateTime addYears(int years) => addMonths(years * 12);

  /// Subtracts calendar [days].
  DateTime subtractDays(int days) => addDays(-days);

  /// Subtracts calendar [weeks].
  DateTime subtractWeeks(int weeks) => addWeeks(-weeks);

  /// Subtracts calendar [months], clamping to the month end.
  DateTime subtractMonths(int months) => addMonths(-months);

  /// Subtracts calendar [years].
  DateTime subtractYears(int years) => addYears(-years);

  /// Signed number of calendar days until [other], ignoring time of day.
  int calendarDaysUntil(DateTime other) =>
      SmartCalendarMath.daysBetween(this, other);
}

/// Comparison helpers. Day, week, month and year checks compare wall-clock
/// fields as they are; convert both values to one zone first if they differ.
extension SmartDateComparison on DateTime {
  /// Whether both fall on the same calendar day.
  bool isSameDay(DateTime other) => SmartCalendarMath.isSameDay(this, other);

  /// Whether both fall in the same week beginning on [firstDayOfWeek].
  bool isSameWeek(DateTime other, {int firstDayOfWeek = DateTime.monday}) =>
      startOfWeekFrom(firstDayOfWeek)
          .isSameDay(other.startOfWeekFrom(firstDayOfWeek));

  /// Whether both fall in the same month of the same year.
  bool isSameMonth(DateTime other) =>
      year == other.year && month == other.month;

  /// Whether both fall in the same year.
  bool isSameYear(DateTime other) => year == other.year;

  /// Whether this instant lies between [start] and [end].
  ///
  /// Boundaries count unless [inclusive] is false.
  bool isBetween(DateTime start, DateTime end, {bool inclusive = true}) =>
      inclusive
      ? !isBefore(start) && !isAfter(end)
      : isAfter(start) && isBefore(end);
}

/// Conversions to timestamps and named zones.
extension SmartDateConversion on DateTime {
  /// Whole Unix seconds, rounded down.
  int get unixSeconds => toUnix(SmartTimestampUnit.seconds);

  /// Unix milliseconds.
  int get unixMilliseconds => toUnix(SmartTimestampUnit.milliseconds);

  /// Unix microseconds.
  int get unixMicroseconds => toUnix(SmartTimestampUnit.microseconds);

  /// Unix timestamp in the given [unit].
  int toUnix(SmartTimestampUnit unit) => SmartTimestamp.toUnix(this, unit);

  /// ISO 8601 in UTC, such as `2025-01-31T17:00:00.000Z`.
  String toIso8601Utc() => toUtc().toIso8601String();

  /// This instant shown in an IANA zone such as `Asia/Phnom_Penh`.
  ///
  /// The instant does not change, only the wall-clock fields. To *interpret*
  /// wall-clock fields in a zone use [SmartTimezone.resolve]. Throws an
  /// [ArgumentError] for unknown zone names.
  tz.TZDateTime inTimezone(String zoneName) =>
      SmartTimezone.convert(this, zoneName);
}
