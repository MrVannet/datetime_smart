part of 'smart_localizations.dart';

/// Khmer (ភាសាខ្មែរ) strings.
class SmartDateTimeLocalizationsKm extends SmartDateTimeLocalizations {
  /// Creates Khmer strings; [nativeDigits] shows ០–៩.
  const SmartDateTimeLocalizationsKm({super.nativeDigits});

  @override
  String get zeroDigit => '០';

  @override
  String get datePattern => 'd MMMM y';

  @override
  String get fullDatePattern => "'ថ្ងៃ'EEEE 'ទី'd 'ខែ'MMMM 'ឆ្នាំ'y";

  @override
  String get localeName => 'km';

  @override
  String get am => 'ព្រឹក';

  @override
  String get pm => 'ល្ងាច';

  @override
  String get today => 'ថ្ងៃនេះ';

  @override
  String get yesterday => 'ម្សិលមិញ';

  @override
  String get tomorrow => 'ថ្ងៃស្អែក';

  @override
  String get now => 'ឥឡូវនេះ';

  @override
  String get confirm => 'យល់ព្រម';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get clear => 'សម្អាត';

  @override
  String get selectDate => 'ជ្រើសរើសកាលបរិច្ឆេទ';

  @override
  String get selectDates => 'ជ្រើសរើសកាលបរិច្ឆេទច្រើន';

  @override
  String get selectDateRange => 'ជ្រើសរើសចន្លោះកាលបរិច្ឆេទ';

  @override
  String get selectTime => 'ជ្រើសរើសម៉ោង';

  @override
  String get selectDateTime => 'ជ្រើសរើសកាលបរិច្ឆេទ និងម៉ោង';

  @override
  String get selectDuration => 'ជ្រើសរើសរយៈពេល';

  @override
  String get selectMonth => 'ជ្រើសរើសខែ';

  @override
  String get selectYear => 'ជ្រើសរើសឆ្នាំ';

  @override
  String get selectTimezone => 'ជ្រើសរើសតំបន់ម៉ោង';

  @override
  String get selectBirthday => 'ជ្រើសរើសថ្ងៃកំណើត';

  @override
  String get date => 'កាលបរិច្ឆេទ';

  @override
  String get time => 'ម៉ោង';

  @override
  String get startDate => 'ថ្ងៃចាប់ផ្តើម';

  @override
  String get endDate => 'ថ្ងៃបញ្ចប់';

  @override
  String get checkIn => 'ថ្ងៃចូល';

  @override
  String get checkOut => 'ថ្ងៃចេញ';

  @override
  String get previousMonth => 'ខែមុន';

  @override
  String get nextMonth => 'ខែបន្ទាប់';

  @override
  String get previousWeek => 'សប្តាហ៍មុន';

  @override
  String get nextWeek => 'សប្តាហ៍បន្ទាប់';

  @override
  String get localTime => 'ម៉ោងក្នុងតំបន់';

  @override
  String get daylightSaving => 'ម៉ោងរដូវក្តៅ';

  @override
  String results(int count) => 'លទ្ធផល ${number(count)}';

  @override
  String get previousYear => 'ឆ្នាំមុន';

  @override
  String get nextYear => 'ឆ្នាំបន្ទាប់';

  @override
  String get day => 'ថ្ងៃ';

  @override
  String get month => 'ខែ';

  @override
  String get year => 'ឆ្នាំ';

  @override
  String get hour => 'ម៉ោង';

  @override
  String get minute => 'នាទី';

  @override
  String get second => 'វិនាទី';

  @override
  String get selected => 'បានជ្រើសរើស';

  @override
  String get unavailable => 'មិនអាចជ្រើសរើសបាន';

  @override
  String get search => 'ស្វែងរក';

  @override
  String get noResults => 'រកមិនឃើញលទ្ធផល';

  @override
  String get noEvents => 'គ្មានព្រឹត្តិការណ៍';

  @override
  String get allDay => 'ពេញមួយថ្ងៃ';

  @override
  String get start => 'ចាប់ផ្តើម';

  @override
  String get pause => 'ផ្អាក';

  @override
  String get resume => 'បន្ត';

  @override
  String get reset => 'កំណត់ឡើងវិញ';

  @override
  String get lap => 'ជុំ';

  @override
  String get skip => 'រំលង';

  @override
  String get completed => 'បានបញ្ចប់';

  @override
  String get less => 'តិច';

  @override
  String get more => 'ច្រើន';

  @override
  String get repeatEvery => 'ធ្វើឡើងវិញរៀងរាល់';

  @override
  String get repeatOn => 'ធ្វើឡើងវិញនៅថ្ងៃ';

  @override
  String get ends => 'បញ្ចប់';

  @override
  String get never => 'មិនបញ្ចប់';

  @override
  String get onDate => 'នៅថ្ងៃ';

  @override
  String get after => 'បន្ទាប់ពី';

  @override
  String get nextDates => 'កាលបរិច្ឆេទបន្ទាប់';

  @override
  String get errorRequired => 'សូមបំពេញព័ត៌មាននេះ';

  @override
  String get errorInvalidDate => 'សូមបញ្ចូលកាលបរិច្ឆេទត្រឹមត្រូវ';

  @override
  String get errorUnavailable => 'កាលបរិច្ឆេទនេះមិនអាចជ្រើសរើសបានទេ';

  @override
  String get justNow => 'អម្បាញ់មិញ';

  @override
  List<String> get months => const [
    'មករា',
    'កុម្ភៈ',
    'មីនា',
    'មេសា',
    'ឧសភា',
    'មិថុនា',
    'កក្កដា',
    'សីហា',
    'កញ្ញា',
    'តុលា',
    'វិច្ឆិកា',
    'ធ្នូ',
  ];

  @override
  List<String> get shortMonths => months;

  @override
  List<String> get weekdays => const [
    'ច័ន្ទ',
    'អង្គារ',
    'ពុធ',
    'ព្រហស្បតិ៍',
    'សុក្រ',
    'សៅរ៍',
    'អាទិត្យ',
  ];

  @override
  List<String> get shortWeekdays => const [
    'ច័ន្ទ',
    'អង្គារ',
    'ពុធ',
    'ព្រហ',
    'សុក្រ',
    'សៅរ៍',
    'អាទិត្យ',
  ];

  @override
  List<String> get narrowWeekdays => const ['ច', 'អ', 'ព', 'ព', 'ស', 'ស', 'អ'];

  @override
  String errorTooEarly(String minimum) => 'សូមជ្រើសរើសចាប់ពី $minimum ឡើងទៅ';

  @override
  String errorTooLate(String maximum) => 'សូមជ្រើសរើសមិនឱ្យលើស $maximum';

  @override
  String errorRangeTooShort(int days) =>
      'សូមជ្រើសរើសយ៉ាងតិច ${this.days(days)}';

  @override
  String errorRangeTooLong(int days) =>
      'សូមជ្រើសរើសយ៉ាងច្រើន ${this.days(days)}';

  @override
  String relativeUnit(
    SmartRelativeUnit unit,
    int count, {
    required bool isFuture,
  }) {
    final name = switch (unit) {
      SmartRelativeUnit.minute => 'នាទី',
      SmartRelativeUnit.hour => 'ម៉ោង',
      SmartRelativeUnit.day => 'ថ្ងៃ',
      SmartRelativeUnit.week => 'សប្តាហ៍',
      SmartRelativeUnit.month => 'ខែ',
      SmartRelativeUnit.year => 'ឆ្នាំ',
    };
    return '${number(count)} $name${isFuture ? 'ទៀត' : 'មុន'}';
  }

  @override
  String nights(int count) => '${number(count)} យប់';

  @override
  String days(int count) => '${number(count)} ថ្ងៃ';

  @override
  String selectedCount(int count) => 'បានជ្រើសរើស ${number(count)}';

  @override
  String events(int count) => '${number(count)} ព្រឹត្តិការណ៍';

  @override
  String age(int years) => 'អាយុ ${number(years)} ឆ្នាំ';

  @override
  String occurrences(int count) => '${number(count)} ដង';

  @override
  String quickRange(SmartQuickRange range) => switch (range) {
    SmartQuickRange.today => today,
    SmartQuickRange.yesterday => yesterday,
    SmartQuickRange.last7Days => '${number(7)} ថ្ងៃចុងក្រោយ',
    SmartQuickRange.last30Days => '${number(30)} ថ្ងៃចុងក្រោយ',
    SmartQuickRange.thisWeek => 'សប្តាហ៍នេះ',
    SmartQuickRange.lastWeek => 'សប្តាហ៍មុន',
    SmartQuickRange.thisMonth => 'ខែនេះ',
    SmartQuickRange.lastMonth => 'ខែមុន',
    SmartQuickRange.thisYear => 'ឆ្នាំនេះ',
    SmartQuickRange.lastYear => 'ឆ្នាំមុន',
    SmartQuickRange.custom => 'កំណត់ដោយខ្លួនឯង',
  };

  @override
  String frequencyUnit(SmartRecurrenceFrequency frequency, int interval) =>
      switch (frequency) {
        SmartRecurrenceFrequency.daily => 'ថ្ងៃ',
        SmartRecurrenceFrequency.weekly => 'សប្តាហ៍',
        SmartRecurrenceFrequency.monthly => 'ខែ',
        SmartRecurrenceFrequency.yearly => 'ឆ្នាំ',
      };

  @override
  String pomodoroPhase(SmartPomodoroPhase phase) => switch (phase) {
    SmartPomodoroPhase.focus => 'ផ្តោតអារម្មណ៍',
    SmartPomodoroPhase.shortBreak => 'សម្រាកខ្លី',
    SmartPomodoroPhase.longBreak => 'សម្រាកវែង',
  };
}
