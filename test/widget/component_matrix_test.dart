import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Every public component with representative content.
final Map<String, Widget Function()> components = {
  'date picker': () => SmartDatePicker(
    value: testNow,
    title: 'Date',
    onConfirm: (_) {},
    onCancel: () {},
    showWeekNumbers: true,
  ),
  'wheel date picker': () => SmartDatePicker.wheel(value: testNow, style: null),
  'multi date picker': () =>
      SmartMultiDatePicker(value: [testNow], maxSelection: 3),
  'birthday picker': () => SmartBirthdayPicker(value: DateTime(2000, 2, 29)),
  'month picker': () => SmartMonthPicker(value: testNow),
  'year picker': () => const SmartYearPicker(value: 2025),
  'range picker': () => SmartDateRangePicker(
    value: SmartDateRange(testNow, testNow.addDays(5)),
    presets: SmartQuickRange.values,
  ),
  'booking picker': () => SmartBookingDatePicker(
    value: SmartDateRange(testNow, testNow.addDays(3)),
    priceLabel: (_) => r'$120',
    summaryBuilder: (_, stay) => Text('\$${stay.nights * 120}'),
  ),
  'quick range picker': () => const SmartQuickRangePicker(),
  'analog time picker': () =>
      const SmartTimePicker(value: TimeOfDay(hour: 9, minute: 41)),
  'digital time picker': () => const SmartTimePicker(
    value: TimeOfDay(hour: 21, minute: 41),
    mode: SmartTimePickerMode.digital,
  ),
  'wheel time picker': () => const SmartTimePicker(
    value: TimeOfDay(hour: 9, minute: 41),
    mode: SmartTimePickerMode.wheel,
  ),
  'slot picker': () => SmartTimeSlotPicker(
    showEndTime: true,
    slots: SmartTimeSlot.generate(
      start: const TimeOfDay(hour: 9, minute: 0),
      end: const TimeOfDay(hour: 12, minute: 0),
      isAvailable: (t) => t.hour != 10,
    ),
  ),
  'duration picker': () => const SmartDurationPicker(
    value: Duration(minutes: 90),
    showSeconds: true,
    presets: [Duration(minutes: 5), Duration(hours: 1)],
  ),
  'date time picker': () => SmartDateTimePicker(value: testNow),
  'timezone picker': () =>
      const SmartTimezonePicker(value: 'Asia/Phnom_Penh', height: 200),
  'recurrence picker': () => SmartRecurrencePicker(
    value: SmartRecurrenceRule(count: 5),
    startDate: testNow,
  ),
  'horizontal calendar': () => SmartHorizontalCalendar(value: testNow),
  'week calendar': () => SmartWeekCalendar(value: testNow),
  'month calendar': () => SmartMonthCalendar(
    value: testNow,
    events: [
      SmartCalendarEvent(
        title: 'Planning',
        description: 'Room 4',
        start: testNow,
        end: testNow.addDays(1),
        icon: Icons.groups,
      ),
    ],
  ),
  'year calendar': () =>
      SmartYearCalendar(highlightedDates: {testNow}, onMonthTap: (_) {}),
  'heatmap': () => SmartHeatmapCalendar(
    endDate: testNow,
    values: {for (var i = 0; i < 99; i += 3) testNow.addDays(-i): i % 7},
  ),
  'agenda': () => SmartAgendaTimeline(
    shrinkWrap: true,
    onEventTap: (_) {},
    events: [
      SmartCalendarEvent(title: 'Holiday', start: testNow, isAllDay: true),
      SmartCalendarEvent(
        title: 'Standup',
        start: testNow.subtract(const Duration(hours: 1)),
        end: testNow,
      ),
      SmartCalendarEvent(
        title: 'Review',
        start: testNow.add(const Duration(hours: 2)),
      ),
    ],
  ),
  'digital clock': () => const SmartClock.digital(),
  'analog clock': () => const SmartClock.analog(timezone: 'Asia/Tokyo'),
  'world clock': () =>
      const SmartWorldClock(timezones: ['Asia/Phnom_Penh', 'Europe/London']),
  'circular countdown': () =>
      const SmartCountdown.circular(duration: Duration(minutes: 5)),
  'flip countdown': () =>
      const SmartCountdown.flip(duration: Duration(days: 3)),
  'stopwatch': () => const SmartStopwatch(),
  'pomodoro': () => const SmartPomodoroTimer(),
  'fields': () => Column(
    children: [
      SmartDateField(
        initialValue: testNow,
        options: const SmartFieldOptions(labelText: 'Date'),
      ),
      SmartTimeField(),
      SmartDateTimeField(initialValue: testNow),
      SmartDateRangeField(enabled: false),
      SmartDurationField(initialValue: const Duration(minutes: 5)),
    ],
  ),
};

void main() {
  Future<void> check(WidgetTester tester, Widget app) =>
      atTime(tester, () async {
        await tester.pumpWidget(app);
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        // Unmounting must leave no timer or ticker behind; the test binding
        // fails the test if it does.
        await tester.pumpWidget(const SizedBox());
      });

  for (final MapEntry(key: name, value: build) in components.entries) {
    group(name, () {
      testWidgets('renders in every style, light and dark', (tester) async {
        for (final style in SmartDateTimeStyle.values) {
          for (final brightness in Brightness.values) {
            await check(
              tester,
              testApp(
                build(),
                theme: SmartDateTimeTheme(style: style),
                brightness: brightness,
              ),
            );
          }
        }
      });

      testWidgets('fits a 320 px phone with double text size', (tester) async {
        setSize(tester, const Size(320, 568));
        for (final locale in const [Locale('en'), Locale('km')]) {
          await check(
            tester,
            testApp(
              build(),
              locale: locale,
              media: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
            ),
          );
        }
      });

      testWidgets('supports RTL, high contrast and reduced motion', (
        tester,
      ) async {
        setSize(tester, const Size(1200, 900));
        await check(
          tester,
          testApp(
            build(),
            direction: TextDirection.rtl,
            theme: const SmartDateTimeTheme(
              style: SmartDateTimeStyle.liquidGlass,
            ),
            media: (m) => m.copyWith(
              highContrast: true,
              disableAnimations: true,
              alwaysUse24HourFormat: true,
            ),
          ),
        );
      });
    });
  }
}
