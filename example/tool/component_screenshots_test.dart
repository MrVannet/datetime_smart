// Renders every component into ../screenshots/components. From example/, run:
// flutter test tool/component_screenshots_test.dart --update-goldens
import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:example/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

/// Tuesday, 16 June 2026, 10:08:42.
final DateTime now = DateTime(2026, 6, 16, 10, 8, 42);
final DateTime today = DateTime(2026, 6, 16);

const Key frame = ValueKey('frame');

DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime(2026, 6, 16 + day, hour, minute);

final List<SmartCalendarEvent> events = [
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
];

typedef Shot = ({
  Widget child,
  SmartDateTimeStyle style,
  bool dark,
  double width,
});

Shot shot(
  Widget child, {
  SmartDateTimeStyle style = SmartDateTimeStyle.gradient,
  bool dark = false,
  double width = 420,
}) => (child: child, style: style, dark: dark, width: width);

Widget app(Widget home, SmartDateTimeStyle style, {bool dark = false}) {
  final theme = SmartDateTimeTheme(
    style: style,
    tokens: const SmartDateTimeTokens(fontFamilyFallback: ['NotoSansKhmer']),
  );
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(theme, dark ? Brightness.dark : Brightness.light),
    supportedLocales: SmartDateTimeLocalizations.supportedLocales,
    localizationsDelegates: const [
      SmartDateTimeLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: home,
  );
}

void main() {
  setUpAll(loadScreenshotFonts);

  Future<void> run(
    WidgetTester tester,
    Size size,
    Future<void> Function() body,
  ) {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final origin = tester.binding.clock.now();
    return withClock(
      Clock(() => now.add(tester.binding.clock.now().difference(origin))),
      () async {
        debugDisableShadows = false;
        await body();
        await tester.pumpWidget(const SizedBox());
        debugDisableShadows = true;
      },
    );
  }

  Future<void> save(WidgetTester tester, String name) => expectLater(
    find.byKey(frame),
    matchesGoldenFile('../../screenshots/components/$name.png'),
  );

  const date = SmartDatePicker.new;
  final shots = <String, Shot>{
    // Date pickers
    'date_minimal': shot(date(value: today), style: SmartDateTimeStyle.minimal),
    'date_material3': shot(
      date(value: today, showWeekNumbers: true),
      style: SmartDateTimeStyle.material3,
    ),
    'date_liquid_glass': shot(
      date(value: today),
      style: SmartDateTimeStyle.liquidGlass,
    ),
    'date_oled': shot(
      date(value: today),
      style: SmartDateTimeStyle.oled,
      dark: true,
    ),
    'date_cupertino': shot(
      date(value: today),
      style: SmartDateTimeStyle.cupertino,
    ),
    'date_soft': shot(date(value: today), style: SmartDateTimeStyle.soft),
    'date_monochrome': shot(
      date(value: today),
      style: SmartDateTimeStyle.monochrome,
    ),
    'date_nordic': shot(date(value: today), style: SmartDateTimeStyle.nordic),
    'date_gradient': shot(date(value: today)),
    'date_glass_dark': shot(
      date(value: today),
      style: SmartDateTimeStyle.liquidGlass,
      dark: true,
    ),
    'date_khmer': shot(date(value: today, locale: const Locale('km'))),
    'date_wheel': shot(
      SmartDatePicker.wheel(value: today),
      style: SmartDateTimeStyle.cupertino,
    ),
    'multi_date': shot(
      SmartMultiDatePicker(value: [today, at(2, 0), at(3, 0), at(8, 0)]),
    ),
    'birthday': shot(
      SmartBirthdayPicker(value: DateTime(2000, 4, 14), minimumAge: 13),
      style: SmartDateTimeStyle.soft,
    ),
    'month_picker': shot(SmartMonthPicker(value: today)),
    'year_picker': shot(const SmartYearPicker(value: 2026)),
    'recurrence': shot(const SmartRecurrencePicker()),
    // Time pickers
    'time_analog': shot(
      const SmartTimePicker(value: TimeOfDay(hour: 10, minute: 10)),
    ),
    'time_digital': shot(
      const SmartTimePicker(
        value: TimeOfDay(hour: 9, minute: 30),
        mode: SmartTimePickerMode.digital,
      ),
    ),
    'time_wheel': shot(
      const SmartTimePicker(
        value: TimeOfDay(hour: 9, minute: 30),
        mode: SmartTimePickerMode.wheel,
      ),
      style: SmartDateTimeStyle.cupertino,
    ),
    'time_glass': shot(
      const SmartTimePicker(
        value: TimeOfDay(hour: 16, minute: 20),
        use24HourFormat: true,
      ),
      style: SmartDateTimeStyle.liquidGlass,
      dark: true,
    ),
    'time_slots': shot(
      SmartTimeSlotPicker(
        slots: SmartTimeSlot.generate(
          start: const TimeOfDay(hour: 9, minute: 0),
          end: const TimeOfDay(hour: 13, minute: 0),
          isAvailable: (time) => time.hour != 10,
        ),
      ),
    ),
    'duration': shot(
      const SmartDurationPicker(
        value: Duration(minutes: 45),
        presets: [
          Duration(minutes: 15),
          Duration(minutes: 45),
          Duration(hours: 1, minutes: 30),
        ],
      ),
    ),
    // Date-time and ranges
    'date_time': shot(SmartDateTimePicker(value: now), width: 820),
    'date_range': shot(
      SmartDateRangePicker(value: SmartDateRange(at(-2, 0), at(6, 0))),
    ),
    'booking': shot(
      SmartBookingDatePicker(
        value: SmartDateRange(at(3, 0), at(6, 0)),
        priceLabel: (night) => night.isWeekend ? r'$140' : r'$95',
        constraints: SmartDateConstraints(
          firstDate: today,
          disabledDates: [at(10, 0), at(11, 0)],
        ),
      ),
    ),
    'quick_range': shot(const SmartQuickRangePicker()),
    // Calendars
    'calendar_horizontal': shot(SmartHorizontalCalendar(value: today)),
    'calendar_week': shot(SmartWeekCalendar(value: today)),
    'calendar_month': shot(SmartMonthCalendar(value: today, events: events)),
    'calendar_year': shot(
      SmartYearCalendar(highlightedDates: {today, at(2, 0)}),
    ),
    'calendar_heatmap': shot(
      SmartHeatmapCalendar(
        values: {
          for (var i = 0; i < 365; i++)
            at(-i, 0): (i * i + 3 * i) % 13 < 5 ? 0 : (i * i + 3 * i) % 13 - 4,
        },
      ),
    ),
    'agenda': shot(SmartAgendaTimeline(events: events, shrinkWrap: true)),
    // Clocks and timers
    'clock_digital': shot(const SmartClock.digital()),
    'clock_analog': shot(const SmartClock.analog()),
    'world_clock': shot(
      const SmartWorldClock(
        timezones: [
          'Asia/Phnom_Penh',
          'Asia/Tokyo',
          'Europe/London',
          'America/New_York',
        ],
      ),
    ),
    'countdown_circular': shot(
      const SmartCountdown.circular(duration: Duration(minutes: 5)),
      style: SmartDateTimeStyle.oled,
      dark: true,
    ),
    'countdown_flip': shot(SmartCountdown.flip(target: DateTime(2027))),
    'stopwatch': shot(const SmartStopwatch()),
    'pomodoro': shot(const SmartPomodoroTimer()),
    'timezone': shot(const SmartTimezonePicker(value: 'Asia/Phnom_Penh')),
    // Form fields
    'form_fields': shot(
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          SmartDateField(
            initialValue: today,
            options: const SmartFieldOptions(labelText: 'Date'),
          ),
          SmartTimeField(
            initialValue: const TimeOfDay(hour: 9, minute: 30),
            options: const SmartFieldOptions(labelText: 'Time'),
          ),
          SmartDateTimeField(
            initialValue: now,
            options: const SmartFieldOptions(labelText: 'Reminder'),
          ),
          SmartDateRangeField(
            initialValue: SmartDateRange(today, at(4, 0)),
            options: const SmartFieldOptions(labelText: 'Holiday'),
          ),
          SmartDurationField(
            initialValue: const Duration(minutes: 45),
            options: const SmartFieldOptions(labelText: 'Duration'),
          ),
        ],
      ),
      style: SmartDateTimeStyle.minimal,
    ),
  };

  for (final MapEntry(key: name, value: item) in shots.entries) {
    testWidgets(name, (tester) async {
      await run(tester, Size(item.width, 1400), () async {
        await tester.pumpWidget(
          app(
            Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: RepaintBoundary(
                  key: frame,
                  child: AppBackdrop(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(heightFactor: 1, child: item.child),
                    ),
                  ),
                ),
              ),
            ),
            item.style,
            dark: item.dark,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        if (name == 'stopwatch') {
          await tester.tap(find.bySemanticsLabel('Start').first);
          for (final ms in [12340, 9870]) {
            await tester.pump(Duration(milliseconds: ms));
            await tester.tap(find.bySemanticsLabel('Lap'));
          }
          await tester.pump(const Duration(milliseconds: 4560));
        }
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        await save(tester, name);
      });
    });
  }

  for (final presentation in [
    SmartPresentation.bottomSheet,
    SmartPresentation.dialog,
    SmartPresentation.popover,
    SmartPresentation.fullscreen,
  ]) {
    testWidgets('show_${presentation.name}', (tester) async {
      await run(tester, const Size(420, 800), () async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: frame,
            child: app(
              AppBackdrop(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: Align(
                    alignment: const Alignment(0, -0.8),
                    child: Builder(
                      builder: (context) => SmartScope(
                        child: Builder(
                          builder: (context) => SmartButton(
                            label: 'Choose a date',
                            onPressed: () => SmartDatePicker.show(
                              context: context,
                              initialDate: today,
                              presentation: presentation,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SmartDateTimeStyle.liquidGlass,
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text('Choose a date'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        await save(tester, 'show_${presentation.name}');
      });
    });
  }
}
