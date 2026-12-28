part of 'smart_localizations.dart';

/// English strings.
class SmartDateTimeLocalizationsEn extends SmartDateTimeLocalizations {
  /// Creates English strings.
  const SmartDateTimeLocalizationsEn({super.nativeDigits});

  @override
  String get localeName => 'en';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get now => 'Now';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get selectDate => 'Select date';

  @override
  String get selectDates => 'Select dates';

  @override
  String get selectDateRange => 'Select date range';

  @override
  String get selectTime => 'Select time';

  @override
  String get selectDateTime => 'Select date and time';

  @override
  String get selectDuration => 'Select duration';

  @override
  String get selectMonth => 'Select month';

  @override
  String get selectYear => 'Select year';

  @override
  String get selectTimezone => 'Select timezone';

  @override
  String get selectBirthday => 'Select birthday';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get checkIn => 'Check-in';

  @override
  String get checkOut => 'Check-out';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get localTime => 'Local time';

  @override
  String get daylightSaving => 'Daylight saving time';

  @override
  String results(int count) => _plural(count, 'result');

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get day => 'Day';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get hour => 'Hour';

  @override
  String get minute => 'Minute';

  @override
  String get second => 'Second';

  @override
  String get selected => 'Selected';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get search => 'Search';

  @override
  String get noResults => 'No results';

  @override
  String get noEvents => 'No events';

  @override
  String get allDay => 'All day';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get reset => 'Reset';

  @override
  String get lap => 'Lap';

  @override
  String get skip => 'Skip';

  @override
  String get completed => 'Completed';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get repeatEvery => 'Repeat every';

  @override
  String get repeatOn => 'Repeat on';

  @override
  String get ends => 'Ends';

  @override
  String get never => 'Never';

  @override
  String get onDate => 'On date';

  @override
  String get after => 'After';

  @override
  String get nextDates => 'Next dates';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorInvalidDate => 'Enter a valid date';

  @override
  String get errorUnavailable => 'This date is not available';

  @override
  String get justNow => 'Just now';

  @override
  List<String> get months => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  List<String> get shortMonths => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  List<String> get weekdays => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  List<String> get shortWeekdays => const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  List<String> get narrowWeekdays => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String _plural(int n, String one, [String? many]) =>
      '${number(n)} ${n == 1 ? one : many ?? '${one}s'}';

  @override
  String errorTooEarly(String minimum) => 'Choose $minimum or later';

  @override
  String errorTooLate(String maximum) => 'Choose $maximum or earlier';

  @override
  String errorRangeTooShort(int days) =>
      'Select at least ${_plural(days, 'day')}';

  @override
  String errorRangeTooLong(int days) =>
      'Select at most ${_plural(days, 'day')}';

  @override
  String relativeUnit(
    SmartRelativeUnit unit,
    int count, {
    required bool isFuture,
  }) {
    final text = _plural(count, unit.name);
    return isFuture ? 'in $text' : '$text ago';
  }

  @override
  String nights(int count) => _plural(count, 'night');

  @override
  String days(int count) => _plural(count, 'day');

  @override
  String selectedCount(int count) => '${number(count)} selected';

  @override
  String events(int count) => _plural(count, 'event');

  @override
  String age(int years) => '${_plural(years, 'year')} old';

  @override
  String occurrences(int count) => _plural(count, 'time');

  @override
  String quickRange(SmartQuickRange range) => switch (range) {
    SmartQuickRange.today => today,
    SmartQuickRange.yesterday => yesterday,
    SmartQuickRange.last7Days => 'Last 7 days',
    SmartQuickRange.last30Days => 'Last 30 days',
    SmartQuickRange.thisWeek => 'This week',
    SmartQuickRange.lastWeek => 'Last week',
    SmartQuickRange.thisMonth => 'This month',
    SmartQuickRange.lastMonth => 'Last month',
    SmartQuickRange.thisYear => 'This year',
    SmartQuickRange.lastYear => 'Last year',
    SmartQuickRange.custom => 'Custom range',
  };

  @override
  String frequencyUnit(SmartRecurrenceFrequency frequency, int interval) {
    final unit = switch (frequency) {
      SmartRecurrenceFrequency.daily => 'day',
      SmartRecurrenceFrequency.weekly => 'week',
      SmartRecurrenceFrequency.monthly => 'month',
      SmartRecurrenceFrequency.yearly => 'year',
    };
    return interval == 1 ? unit : '${unit}s';
  }

  @override
  String pomodoroPhase(SmartPomodoroPhase phase) => switch (phase) {
    SmartPomodoroPhase.focus => 'Focus',
    SmartPomodoroPhase.shortBreak => 'Short break',
    SmartPomodoroPhase.longBreak => 'Long break',
  };
}
