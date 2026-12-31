@Tags(['golden'])
library;

import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

const Size phone = Size(390, 844);
const Size tablet = Size(1024, 768);

/// Colourful page, so that translucency is visible.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF164E63)]
              : const [Color(0xFFC7D2FE), Color(0xFFF8FAFC), Color(0xFFBAE6FD)],
        ),
      ),
      child: Stack(
        children: [
          for (final (alignment, color, size) in const [
            (Alignment(-0.9, -0.6), Color(0xFFF472B6), 180.0),
            (Alignment(0.9, 0.1), Color(0xFF38BDF8), 220.0),
            (Alignment(-0.5, 0.8), Color(0xFF818CF8), 200.0),
          ])
            Align(
              alignment: alignment,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  void golden(
    String name,
    Widget Function() build, {
    SmartDateTimeStyle style = SmartDateTimeStyle.material3,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    Size size = phone,
  }) => testWidgets(name, (tester) async {
    setSize(tester, size);
    // Tests replace blurred shadows with solid ones by default.
    debugDisableShadows = false;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          _Backdrop(child: build()),
          scroll: false,
          brightness: brightness,
          locale: locale,
          theme: SmartDateTimeTheme(
            style: style,
            tokens: const SmartDateTimeTokens(
              fontFamily: 'Roboto',
              fontFamilyFallback: ['NotoSansKhmer'],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('images/$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
    });
    debugDisableShadows = true;
  });

  Widget datePicker() => SmartDatePicker(
    value: DateTime(2025, 1, 22),
    title: 'Select date',
    onConfirm: (_) {},
    onCancel: () {},
    constraints: SmartDateConstraints(disabledWeekdays: const {7}),
  );
  Widget rangePicker() => SmartDateRangePicker(
    value: SmartDateRange(DateTime(2025, 1, 8), DateTime(2025, 1, 17)),
  );
  Widget timePicker() =>
      const SmartTimePicker(value: TimeOfDay(hour: 10, minute: 8));

  for (final style in SmartDateTimeStyle.values.skip(1)) {
    for (final brightness in Brightness.values) {
      golden(
        'date_${style.name}_${brightness.name}',
        datePicker,
        style: style,
        brightness: brightness,
      );
    }
  }

  golden(
    'date_khmer',
    () => const SmartScope(child: SmartDatePicker()),
    locale: const Locale('km'),
  );
  golden(
    'wheel_cupertino',
    () => SmartDatePicker.wheel(value: testNow),
    style: SmartDateTimeStyle.cupertino,
  );
  golden(
    'time_glass_dark',
    timePicker,
    style: SmartDateTimeStyle.liquidGlass,
    brightness: Brightness.dark,
  );
  golden(
    'time_khmer',
    timePicker,
    style: SmartDateTimeStyle.gradient,
    locale: const Locale('km'),
  );
  golden('range_mobile', rangePicker);
  golden('range_tablet', rangePicker, size: tablet);
  golden(
    'datetime_tablet_glass',
    () => SmartDateTimePicker(value: testNow),
    size: tablet,
    style: SmartDateTimeStyle.liquidGlass,
  );
  golden(
    'booking',
    () => SmartBookingDatePicker(
      value: SmartDateRange(DateTime(2025, 1, 21), DateTime(2025, 1, 24)),
      constraints: SmartDateConstraints(
        firstDate: testNow,
        disabledDates: [DateTime(2025, 1, 28), DateTime(2025, 1, 29)],
      ),
      priceLabel: (d) => d.isWeekend ? r'$140' : r'$95',
      summaryBuilder: (_, stay) => Text('\$${stay.nights * 95}'),
    ),
    style: SmartDateTimeStyle.minimal,
  );
  golden(
    'clocks_glass',
    () => const Column(
      children: [
        SmartClock.analog(),
        SizedBox(height: 16),
        SmartClock.digital(),
        SizedBox(height: 16),
        SmartCountdown.flip(duration: Duration(days: 3, hours: 4), size: 36),
      ],
    ),
    style: SmartDateTimeStyle.liquidGlass,
  );
  golden(
    'timers',
    () => const Column(
      children: [
        SmartPomodoroTimer(size: 180),
        SizedBox(height: 16),
        SmartStopwatch(),
      ],
    ),
    style: SmartDateTimeStyle.gradient,
    brightness: Brightness.dark,
  );
  golden(
    'calendars',
    () => Column(
      children: [
        SmartWeekCalendar(value: testNow),
        const SizedBox(height: 12),
        SmartHeatmapCalendar(
          endDate: testNow,
          values: {
            for (var i = 0; i < 365; i++) testNow.addDays(-i): (i * i) % 11,
          },
        ),
        const SizedBox(height: 12),
        SmartAgendaTimeline(
          shrinkWrap: true,
          events: [
            SmartCalendarEvent(
              title: 'Standup',
              start: DateTime(2025, 1, 15, 9),
              end: DateTime(2025, 1, 15, 9, 15),
            ),
            SmartCalendarEvent(
              title: 'Design review',
              description: 'Room 4',
              icon: Icons.brush,
              start: DateTime(2025, 1, 15, 14),
              end: DateTime(2025, 1, 15, 15),
              color: const Color(0xFFDB2777),
            ),
          ],
        ),
      ],
    ),
  );
  golden(
    'year_tablet',
    () => SmartYearCalendar(
      highlightedDates: {DateTime(2025, 2, 14), DateTime(2025, 12, 25)},
    ),
    size: tablet,
    style: SmartDateTimeStyle.nordic,
  );
  golden(
    'fields',
    () => Column(
      children: [
        SmartDateField(
          initialValue: testNow,
          options: const SmartFieldOptions(labelText: 'Date'),
        ),
        const SizedBox(height: 16),
        SmartTimeField(options: const SmartFieldOptions(labelText: 'Time')),
        const SizedBox(height: 16),
        SmartDateTimeField(
          autovalidateMode: AutovalidateMode.always,
          validator: (_) => 'This field is required',
        ),
        const SizedBox(height: 16),
        SmartDurationField(
          enabled: false,
          initialValue: const Duration(minutes: 90),
        ),
        const SizedBox(height: 16),
        SmartRecurrencePicker(startDate: testNow),
      ],
    ),
    style: SmartDateTimeStyle.soft,
  );
}
