import '../core/calendar_math.dart';

/// Working-day calculations for a configurable week and holiday set.
///
/// No public holidays are built in: they vary by country and year and are
/// often announced late. Supply dates from a source you trust.
class SmartBusinessCalendar {
  /// Creates a business calendar.
  ///
  /// [workingWeekdays] uses [DateTime.monday]–[DateTime.sunday]. [holidays]
  /// are matched by calendar day; [isHoliday] allows computed holidays.
  SmartBusinessCalendar({
    Set<int> workingWeekdays = const {1, 2, 3, 4, 5},
    Iterable<DateTime> holidays = const [],
    this.isHoliday,
  }) : workingWeekdays = Set.unmodifiable(workingWeekdays),
       _holidays = {for (final d in holidays) _key(d)} {
    if (workingWeekdays.isEmpty ||
        workingWeekdays.any((day) => day < 1 || day > 7)) {
      throw ArgumentError.value(
        workingWeekdays,
        'workingWeekdays',
        'must contain at least one weekday from 1 to 7',
      );
    }
  }

  /// Weekdays that are worked.
  final Set<int> workingWeekdays;

  /// Extra holiday rule, checked in addition to the fixed holidays.
  final bool Function(DateTime date)? isHoliday;

  final Set<int> _holidays;

  // Prevents an endless search if a predicate marks every day as a holiday.
  static const int _maxGap = 3660;

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  /// Whether [date] is outside the working week.
  bool isWeekend(DateTime date) => !workingWeekdays.contains(date.weekday);

  /// Whether [date] is worked: neither a weekend nor a holiday.
  bool isWorkingDay(DateTime date) =>
      !isWeekend(date) &&
      !_holidays.contains(_key(date)) &&
      !(isHoliday?.call(date) ?? false);

  /// Adds [days] working days, keeping the time of day.
  ///
  /// The start day is not counted. Zero returns [date] unchanged; a negative
  /// count moves backwards.
  DateTime addBusinessDays(DateTime date, int days) {
    final step = days.sign;
    var remaining = days.abs();
    var result = date;
    var gap = 0;
    while (remaining > 0) {
      result = SmartCalendarMath.addDays(result, step);
      if (isWorkingDay(result)) {
        remaining--;
        gap = 0;
      } else if (++gap > _maxGap) {
        throw StateError('No working day found within $_maxGap days');
      }
    }
    return result;
  }

  /// Subtracts [days] working days.
  DateTime subtractBusinessDays(DateTime date, int days) =>
      addBusinessDays(date, -days);

  /// The first working day after [date].
  DateTime nextWorkingDay(DateTime date) => addBusinessDays(date, 1);

  /// The last working day before [date].
  DateTime previousWorkingDay(DateTime date) => addBusinessDays(date, -1);

  /// Counts working days from [start] up to and including [end].
  ///
  /// The result is negative when [end] is before [start].
  int workingDaysBetween(DateTime start, DateTime end) {
    final span = SmartCalendarMath.daysBetween(start, end);
    final from = span < 0 ? end : start;
    var count = 0;
    for (var i = 0; i <= span.abs(); i++) {
      if (isWorkingDay(SmartCalendarMath.addDays(from, i))) count++;
    }
    return span < 0 ? -count : count;
  }
}
