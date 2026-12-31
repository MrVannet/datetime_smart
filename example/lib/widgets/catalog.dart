import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import 'demo_card.dart';

/// One entry of the component gallery.
class Demo {
  const Demo(this.section, this.en, this.km, this.code, this.builder);

  final AppSection section;
  final String en;
  final String km;
  final String code;
  final WidgetBuilder builder;

  String title(BuildContext context) => tr(context, en, km);

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return needle.isEmpty ||
        en.toLowerCase().contains(needle) ||
        km.contains(needle) ||
        code.toLowerCase().contains(needle);
  }
}

DateTime get _today => DateTime.now().dateOnly;

List<SmartCalendarEvent> sampleEvents() {
  final today = _today;
  DateTime at(int day, int hour, [int minute = 0]) =>
      today.addDays(day).add(Duration(hours: hour, minutes: minute));
  return [
    SmartCalendarEvent(
      title: 'Team standup',
      start: at(0, 9),
      end: at(0, 9, 15),
      icon: Icons.groups_rounded,
    ),
    SmartCalendarEvent(
      title: 'Design review',
      description: 'Liquid Glass components',
      start: at(0, 14),
      end: at(0, 15),
      color: const Color(0xFFDB2777),
      icon: Icons.brush_rounded,
    ),
    SmartCalendarEvent(
      title: 'Release day',
      start: at(2, 0),
      isAllDay: true,
      color: const Color(0xFF059669),
      icon: Icons.rocket_launch_rounded,
    ),
    SmartCalendarEvent(
      title: 'Workshop',
      start: at(5, 10),
      end: at(6, 16),
      color: const Color(0xFFD97706),
      icon: Icons.school_rounded,
    ),
  ];
}

Map<DateTime, num> sampleActivity() => {
  for (var i = 0; i < 365; i++)
    _today.addDays(-i): (i * i + 3 * i) % 13 < 5 ? 0 : (i * i + 3 * i) % 13 - 4,
};

String _date(DateTime d) => d.format('yyyy-MM-dd');

/// All components, in the order of the package documentation.
final List<Demo> catalog = [
  // ---- Date pickers ------------------------------------------------------
  Demo(
    AppSection.datePickers,
    'Minimal date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃបែបសាមញ្ញ',
    '''
SmartDatePicker(
  value: DateTime.now(),
  style: SmartDateTimeStyle.minimal,
  onChanged: (date) {},
)''',
    (_) => SmartDatePicker(value: _today, style: SmartDateTimeStyle.minimal),
  ),
  Demo(
    AppSection.datePickers,
    'Material 3 Expressive date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃបែប Material 3',
    '''
SmartDatePicker(
  value: DateTime.now(),
  style: SmartDateTimeStyle.material3,
  showWeekNumbers: true,
)''',
    (_) => SmartDatePicker(
      value: _today,
      style: SmartDateTimeStyle.material3,
      showWeekNumbers: true,
    ),
  ),
  Demo(
    AppSection.datePickers,
    'Liquid Glass date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃបែបកញ្ចក់',
    '''
SmartDatePicker(
  value: DateTime.now(),
  style: SmartDateTimeStyle.liquidGlass,
)''',
    (_) =>
        SmartDatePicker(value: _today, style: SmartDateTimeStyle.liquidGlass),
  ),
  Demo(
    AppSection.datePickers,
    'Cupertino wheel date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃបែបកង់រមូរ',
    '''
SmartDatePicker.wheel(
  value: DateTime.now(),
  onChanged: (date) {},
)''',
    (_) => SmartDatePicker.wheel(value: _today),
  ),
  Demo(
    AppSection.datePickers,
    'Bottom sheet date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃខាងក្រោម',
    '''
final date = await SmartDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
  presentation: SmartPresentation.bottomSheet,
);''',
    (context) => ModalDemo<DateTime>(
      key: const ValueKey('sheet-date-picker'),
      label: tr(context, 'Open sheet', 'បើក'),
      describe: _date,
      open: (context) => SmartDatePicker.show(
        context: context,
        initialDate: _today,
        presentation: SmartPresentation.bottomSheet,
      ),
    ),
  ),
  Demo(
    AppSection.datePickers,
    'Glass dialog date picker',
    'ប្រអប់កញ្ចក់ជ្រើសរើសថ្ងៃ',
    '''
final date = await SmartDatePicker.show(
  context: context,
  style: SmartDateTimeStyle.liquidGlass,
  presentation: SmartPresentation.dialog,
);''',
    (context) => ModalDemo<DateTime>(
      label: tr(context, 'Open dialog', 'បើកប្រអប់'),
      describe: _date,
      open: (context) => SmartDatePicker.show(
        context: context,
        style: SmartDateTimeStyle.liquidGlass,
        presentation: SmartPresentation.dialog,
      ),
    ),
  ),
  Demo(
    AppSection.datePickers,
    'OLED dark date picker',
    'កម្មវិធីជ្រើសរើសថ្ងៃបែប OLED',
    '''
SmartDatePicker(
  value: DateTime.now(),
  style: SmartDateTimeStyle.oled,
)''',
    (_) => SmartDatePicker(value: _today, style: SmartDateTimeStyle.oled),
  ),
  Demo(
    AppSection.datePickers,
    'Multiple date picker',
    'ជ្រើសរើសថ្ងៃច្រើន',
    '''
SmartMultiDatePicker(
  maxSelection: 5,
  onChanged: (dates) {},
)''',
    (_) => SmartMultiDatePicker(
      maxSelection: 5,
      value: [_today, _today.addDays(2)],
    ),
  ),
  Demo(AppSection.datePickers, 'Birthday picker', 'ជ្រើសរើសថ្ងៃកំណើត', '''
SmartBirthdayPicker(
  value: DateTime(2000, 4, 14),
  minimumAge: 13,
)''', (_) => SmartBirthdayPicker(value: DateTime(2000, 4, 14), minimumAge: 13)),
  Demo(AppSection.datePickers, 'Recurring date picker', 'ថ្ងៃកើតឡើងដដែលៗ', '''
SmartRecurrencePicker(
  onChanged: (rule) {
    print(rule.toRRule());
    print(rule.occurrences(DateTime.now()).take(5));
  },
)''', (_) => const SmartRecurrencePicker()),
  // ---- Time pickers ------------------------------------------------------
  Demo(
    AppSection.timePickers,
    'Analog clock time picker',
    'ជ្រើសរើសម៉ោងតាមនាឡិកា',
    '''
SmartTimePicker(
  value: TimeOfDay.now(),
  onChanged: (time) {},
)''',
    (_) => SmartTimePicker(value: TimeOfDay.now()),
  ),
  Demo(
    AppSection.timePickers,
    'Digital time picker',
    'ជ្រើសរើសម៉ោងឌីជីថល',
    '''
SmartTimePicker(
  mode: SmartTimePickerMode.digital,
  minuteInterval: 5,
)''',
    (_) => const SmartTimePicker(
      value: TimeOfDay(hour: 9, minute: 30),
      mode: SmartTimePickerMode.digital,
      minuteInterval: 5,
    ),
  ),
  Demo(
    AppSection.timePickers,
    'Wheel time picker',
    'ជ្រើសរើសម៉ោងបែបកង់រមូរ',
    '''
SmartTimePicker(
  mode: SmartTimePickerMode.wheel,
)''',
    (_) => const SmartTimePicker(
      value: TimeOfDay(hour: 9, minute: 30),
      mode: SmartTimePickerMode.wheel,
    ),
  ),
  Demo(
    AppSection.timePickers,
    'Time slot picker',
    'ជ្រើសរើសម៉ោងណាត់ជួប',
    '''
SmartTimeSlotPicker(
  slots: SmartTimeSlot.generate(
    start: const TimeOfDay(hour: 9, minute: 0),
    end: const TimeOfDay(hour: 12, minute: 0),
    isAvailable: (time) => time.hour != 10,
  ),
  onChanged: (slot) {},
)''',
    (_) => SmartTimeSlotPicker(
      slots: SmartTimeSlot.generate(
        start: const TimeOfDay(hour: 9, minute: 0),
        end: const TimeOfDay(hour: 12, minute: 0),
        isAvailable: (time) => time.hour != 10,
      ),
    ),
  ),
  Demo(
    AppSection.timePickers,
    'Liquid Glass time picker',
    'ជ្រើសរើសម៉ោងបែបកញ្ចក់',
    '''
SmartTimePicker(
  style: SmartDateTimeStyle.liquidGlass,
  use24HourFormat: true,
)''',
    (_) => const SmartTimePicker(
      value: TimeOfDay(hour: 16, minute: 20),
      style: SmartDateTimeStyle.liquidGlass,
      use24HourFormat: true,
    ),
  ),
  Demo(
    AppSection.timePickers,
    'Duration picker',
    'ជ្រើសរើសរយៈពេល',
    '''
SmartDurationPicker(
  value: const Duration(minutes: 45),
  presets: const [
    Duration(minutes: 15),
    Duration(minutes: 45),
    Duration(hours: 1, minutes: 30),
  ],
)''',
    (_) => const SmartDurationPicker(
      value: Duration(minutes: 45),
      presets: [
        Duration(minutes: 15),
        Duration(minutes: 45),
        Duration(hours: 1, minutes: 30),
      ],
    ),
  ),
  // ---- DateTime pickers --------------------------------------------------
  Demo(
    AppSection.dateTimePickers,
    'Combined DateTime picker',
    'ជ្រើសរើសថ្ងៃ និងម៉ោង',
    '''
SmartDateTimePicker(
  value: DateTime.now(),
  minuteInterval: 5,
)''',
    (_) => SmartDateTimePicker(value: DateTime.now(), minuteInterval: 5),
  ),
  for (final presentation in [
    SmartPresentation.bottomSheet,
    SmartPresentation.dialog,
    SmartPresentation.popover,
    SmartPresentation.fullscreen,
  ])
    Demo(
      AppSection.dateTimePickers,
      'Presentation: ${presentation.name}',
      'ការបង្ហាញ៖ ${presentation.name}',
      '''
final value = await SmartDateTimePicker.show(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(1900),
  lastDate: DateTime(2100),
  presentation: SmartPresentation.${presentation.name},
);''',
      (context) => ModalDemo<DateTime>(
        label: tr(context, 'Open', 'បើក'),
        describe: (value) => value.format('yyyy-MM-dd HH:mm'),
        open: (context) => SmartDateTimePicker.show(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
          presentation: presentation,
        ),
      ),
    ),
  // ---- Ranges ------------------------------------------------------------
  Demo(
    AppSection.ranges,
    'Date range picker',
    'ជ្រើសរើសចន្លោះថ្ងៃ',
    '''
SmartDateRangePicker(
  onChanged: (range) => print(range.dayCount),
)''',
    (_) =>
        SmartDateRangePicker(value: SmartDateRange(_today, _today.addDays(6))),
  ),
  Demo(
    AppSection.ranges,
    'Booking date picker',
    'ជ្រើសរើសថ្ងៃកក់',
    r'''
SmartBookingDatePicker(
  minNights: 2,
  priceLabel: (night) => night.isWeekend ? r'$140' : r'$95',
  constraints: SmartDateConstraints(
    firstDate: DateTime.now(),
    disabledDates: soldOutNights,
  ),
)''',
    (_) => SmartBookingDatePicker(
      minNights: 2,
      priceLabel: (night) => night.isWeekend ? r'$140' : r'$95',
      constraints: SmartDateConstraints(
        firstDate: _today,
        lastDate: _today.addYears(1),
        disabledDates: [_today.addDays(5), _today.addDays(6)],
      ),
      summaryBuilder: (context, stay) {
        final total = stay.days
            .take(stay.nights)
            .fold(0, (sum, night) => sum + (night.isWeekend ? 140 : 95));
        return Text('\$$total');
      },
    ),
  ),
  Demo(AppSection.ranges, 'Quick range picker', 'ចន្លោះថ្ងៃរហ័ស', '''
SmartQuickRangePicker(
  onChanged: (range) {},
  onPresetChanged: (preset) {},
)''', (_) => const SmartQuickRangePicker()),
  // ---- Calendars ---------------------------------------------------------
  Demo(
    AppSection.calendars,
    'Horizontal calendar',
    'ប្រតិទិនផ្ដេក',
    'SmartHorizontalCalendar(value: DateTime.now())',
    (_) => SmartHorizontalCalendar(value: _today),
  ),
  Demo(
    AppSection.calendars,
    'Weekly calendar',
    'ប្រតិទិនប្រចាំសប្តាហ៍',
    'SmartWeekCalendar(value: DateTime.now())',
    (_) => SmartWeekCalendar(value: _today),
  ),
  Demo(AppSection.calendars, 'Monthly calendar', 'ប្រតិទិនប្រចាំខែ', '''
SmartMonthCalendar(
  value: DateTime.now(),
  events: events,
  onEventTap: (event) {},
)''', (_) => SmartMonthCalendar(value: _today, events: sampleEvents())),
  Demo(
    AppSection.calendars,
    'Yearly calendar',
    'ប្រតិទិនប្រចាំឆ្នាំ',
    'SmartYearCalendar(onMonthTap: (month) {})',
    (_) => SmartYearCalendar(
      onMonthTap: (_) {},
      highlightedDates: {for (final event in sampleEvents()) event.start},
    ),
  ),
  Demo(
    AppSection.calendars,
    'Month picker',
    'ជ្រើសរើសខែ',
    'SmartMonthPicker(value: DateTime.now())',
    (_) => SmartMonthPicker(value: _today),
  ),
  Demo(
    AppSection.calendars,
    'Year picker',
    'ជ្រើសរើសឆ្នាំ',
    'SmartYearPicker(value: DateTime.now().year)',
    (_) => SmartYearPicker(value: _today.year),
  ),
  Demo(AppSection.calendars, 'Heatmap calendar', 'ប្រតិទិនកម្តៅ', '''
SmartHeatmapCalendar(
  values: {DateTime(2025, 1, 5): 3},
  valueLabel: (value) => '\$value commits',
)''', (_) => SmartHeatmapCalendar(values: sampleActivity())),
  Demo(AppSection.calendars, 'Agenda timeline', 'កាលវិភាគ', '''
SmartAgendaTimeline(
  events: events,
  shrinkWrap: true,
)''', (_) => SmartAgendaTimeline(events: sampleEvents(), shrinkWrap: true)),
  // ---- Clocks ------------------------------------------------------------
  Demo(
    AppSection.clocks,
    'Digital clock',
    'នាឡិកាឌីជីថល',
    'const SmartClock.digital()',
    (_) => const SmartClock.digital(),
  ),
  Demo(
    AppSection.clocks,
    'Analog clock',
    'នាឡិកាទ្រនិច',
    'const SmartClock.analog(size: 220)',
    (_) => const SmartClock.analog(),
  ),
  Demo(
    AppSection.clocks,
    'Glass clock',
    'នាឡិកាកញ្ចក់',
    '''
const SmartClock.analog(
  style: SmartDateTimeStyle.liquidGlass,
  timezone: 'Asia/Tokyo',
)''',
    (_) => const SmartClock.analog(
      style: SmartDateTimeStyle.liquidGlass,
      timezone: 'Asia/Tokyo',
    ),
  ),
  // ---- Countdowns --------------------------------------------------------
  Demo(AppSection.countdowns, 'Circular countdown', 'រាប់ថយក្រោយរាងមូល', '''
SmartCountdown.circular(
  duration: const Duration(minutes: 5),
  onCompleted: () {},
)''', (_) => const SmartCountdown.circular(duration: Duration(minutes: 5))),
  Demo(AppSection.countdowns, 'Flip countdown', 'រាប់ថយក្រោយបែបត្រឡប់', '''
SmartCountdown.flip(
  target: DateTime(DateTime.now().year + 1),
)''', (_) => SmartCountdown.flip(target: DateTime(DateTime.now().year + 1))),
  // ---- Stopwatch ---------------------------------------------------------
  Demo(
    AppSection.stopwatches,
    'Stopwatch',
    'នាឡិកាវាស់ពេល',
    'SmartStopwatch(onLap: (lap) {})',
    (_) => const SmartStopwatch(),
  ),
  Demo(AppSection.stopwatches, 'Pomodoro timer', 'នាឡិកា Pomodoro', '''
SmartPomodoroTimer(
  config: const SmartPomodoroConfig(
    focus: Duration(minutes: 25),
    shortBreak: Duration(minutes: 5),
  ),
  onPhaseCompleted: (phase) {},
)''', (_) => const SmartPomodoroTimer()),
  // ---- Timezones ---------------------------------------------------------
  Demo(
    AppSection.timezones,
    'World clock',
    'នាឡិកាពិភពលោក',
    '''
const SmartWorldClock(
  timezones: [
    'Asia/Phnom_Penh',
    'Asia/Tokyo',
    'Europe/London',
    'America/New_York',
  ],
)''',
    (_) => const SmartWorldClock(
      timezones: [
        'Asia/Phnom_Penh',
        'Asia/Tokyo',
        'Europe/London',
        'America/New_York',
      ],
    ),
  ),
  Demo(AppSection.timezones, 'Timezone picker', 'ជ្រើសរើសតំបន់ម៉ោង', '''
SmartTimezonePicker(
  value: 'Asia/Phnom_Penh',
  onChanged: (zone) => print(date.inTimezone(zone)),
)''', (_) => const SmartTimezonePicker(value: 'Asia/Phnom_Penh')),
];
