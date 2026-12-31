import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Pumps a button that runs [open] and stores its result.
Future<List<Object?>> pumpOpener(
  WidgetTester tester,
  Future<Object?> Function(BuildContext context) open, {
  SmartDateTimeTheme theme = const SmartDateTimeTheme(),
  Locale locale = const Locale('en'),
}) async {
  final results = <Object?>[];
  await tester.pumpWidget(
    testApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await open(context)),
          child: const Text('open'),
        ),
      ),
      theme: theme,
      locale: locale,
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

void main() {
  DateTime jan(int d) => DateTime(2025, 1, d);

  group('modal', () {
    for (final presentation in SmartPresentation.values) {
      testWidgets('${presentation.name}: confirm returns the date', (
        tester,
      ) async {
        await atTime(tester, () async {
          final results = await pumpOpener(
            tester,
            (context) => SmartDatePicker.show(
              context: context,
              initialDate: jan(10),
              presentation: presentation,
            ),
          );
          await tester.tap(day(jan(16)));
          await tester.pumpAndSettle();
          expect(find.text('16 Jan 2025'), findsOneWidget);
          await tester.tap(find.text('Confirm'));
          await tester.pumpAndSettle();
          expect(results, [jan(16)]);
          expect(tester.takeException(), isNull);
        });
      });
    }

    testWidgets('cancel, barrier, Escape and dragging return null', (
      tester,
    ) async {
      await atTime(tester, () async {
        final results = await pumpOpener(
          tester,
          (context) => SmartDatePicker.show(
            context: context,
            initialDate: jan(10),
            presentation: SmartPresentation.bottomSheet,
          ),
        );
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        // A short drag springs back, a long one closes the sheet.
        await tester.drag(find.text('Select date'), const Offset(0, 40));
        await tester.pumpAndSettle();
        expect(find.text('Confirm'), findsOneWidget);
        await tester.drag(find.text('Select date'), const Offset(0, 400));
        await tester.pumpAndSettle();
        expect(results, [null, null, null, null]);
      });
    });

    testWidgets('cannot confirm without a selection', (tester) async {
      await atTime(tester, () async {
        await pumpOpener(
          tester,
          (context) => SmartDatePicker.show(context: context),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel('Confirm')),
          isSemantics(isButton: true, isEnabled: false),
        );
      });
    });

    testWidgets('the documented date-time example works', (tester) async {
      await atTime(tester, () async {
        final results = await pumpOpener(
          tester,
          (context) => SmartDateTimePicker.show(
            context: context,
            initialDate: DateTime(2025, 1, 10, 8, 30),
            firstDate: DateTime(1900),
            lastDate: DateTime(2100),
            style: SmartDateTimeStyle.liquidGlass,
            presentation: SmartPresentation.bottomSheet,
            locale: const Locale('km'),
            enableHaptics: true,
            enableAnimation: true,
          ),
        );
        expect(find.text('មករា 2025'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);
        await tester.tap(find.text('21').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('យល់ព្រម'));
        await tester.pumpAndSettle();
        expect(results, [DateTime(2025, 1, 21, 8, 30)]);
      });
    });

    testWidgets('inherits the theme and works in a CupertinoApp', (
      tester,
    ) async {
      await tester.pumpWidget(
        CupertinoApp(
          home: Builder(
            builder: (context) => CupertinoButton(
              onPressed: () => SmartTimezonePicker.show(context: context),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(CupertinoTextField), 'tokyo');
      await tester.pumpAndSettle();
      expect(find.text('Tokyo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every show method opens and cancels', (tester) async {
      final openers = <Future<Object?> Function(BuildContext)>[
        (c) => SmartMultiDatePicker.show(context: c),
        (c) => SmartBirthdayPicker.show(context: c),
        (c) => SmartMonthPicker.show(context: c, initialMonth: testNow),
        (c) => SmartYearPicker.show(context: c, initialYear: 2025),
        (c) => SmartDateRangePicker.show(context: c),
        (c) => SmartQuickRangePicker.show(
          context: c,
          initialRange: SmartDateRange(testNow, testNow),
        ),
        (c) => SmartBookingDatePicker.show(context: c),
        (c) => SmartTimePicker.show(context: c),
        (c) => SmartTimeSlotPicker.show(context: c, slots: const []),
        (c) => SmartDurationPicker.show(context: c),
        (c) => SmartTimezonePicker.show(context: c),
        (c) => SmartRecurrencePicker.show(context: c),
        (c) =>
            SmartDatePicker.show(context: c, mode: SmartDatePickerMode.wheel),
      ];
      await atTime(tester, () async {
        for (final open in openers) {
          final results = await pumpOpener(tester, open);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('Cancel'));
          await tester.pumpAndSettle();
          expect(results, [null]);
        }
      });
    });
  });

  group('controller and values', () {
    testWidgets('an external controller reads and writes', (tester) async {
      final controller = ValueNotifier<DateTime?>(jan(5));
      addTearDown(controller.dispose);
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(SmartDatePicker(controller: controller)),
        );
        await tester.tap(day(jan(9)));
        await tester.pumpAndSettle();
        expect(controller.value, jan(9));
        controller.value = DateTime(2025, 4, 2);
        await tester.pumpAndSettle();
        expect(find.text('April 2025'), findsOneWidget);
      });
      await tester.pumpWidget(const SizedBox());
      controller.value = null; // The unmounted picker must not listen.
    });

    testWidgets('a new value replaces the selection', (tester) async {
      await atTime(tester, () async {
        await tester.pumpWidget(testApp(SmartDatePicker(value: jan(5))));
        await tester.pumpWidget(
          testApp(SmartDatePicker(value: DateTime(2025, 2, 6))),
        );
        await tester.pumpAndSettle();
        expect(find.text('February 2025'), findsOneWidget);
      });
    });

    testWidgets('inline confirm and cancel callbacks', (tester) async {
      DateTime? confirmed;
      var cancelled = false;
      setSize(tester, const Size(420, 900));
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            SmartDatePicker(
              value: jan(5),
              onConfirm: (d) => confirmed = d,
              onCancel: () => cancelled = true,
            ),
          ),
        );
        await tester.tap(find.text('Confirm'));
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
      });
      expect((confirmed, cancelled), (jan(5), true));
    });
  });

  group('time', () {
    testWidgets('dial selects hours, then minutes', (tester) async {
      TimeOfDay? time;
      await tester.pumpWidget(
        testApp(
          SmartTimePicker(
            value: const TimeOfDay(hour: 9, minute: 0),
            minuteInterval: 5,
            onChanged: (t) => time = t,
          ),
        ),
      );
      final dial = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter}'.contains('ClockDial'),
      );
      final center = tester.getCenter(dial);
      final radius = tester.getSize(dial).width / 2 * 0.8;
      await tester.tapAt(center + Offset(radius, 0)); // 3 o'clock
      await tester.pumpAndSettle();
      expect(time, const TimeOfDay(hour: 3, minute: 0));
      await tester.tapAt(center + Offset(0, radius)); // 30 minutes
      await tester.pumpAndSettle();
      expect(time, const TimeOfDay(hour: 3, minute: 30));
      await tester.tap(find.text('PM'));
      await tester.pumpAndSettle();
      expect(time, const TimeOfDay(hour: 15, minute: 30));
    });

    testWidgets('24-hour dial has an inner ring', (tester) async {
      TimeOfDay? time;
      await tester.pumpWidget(
        testApp(
          SmartTimePicker(
            value: const TimeOfDay(hour: 9, minute: 0),
            use24HourFormat: true,
            onChanged: (t) => time = t,
          ),
        ),
      );
      final dial = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter}'.contains('ClockDial'),
      );
      final radius = tester.getSize(dial).width / 2;
      await tester.tapAt(tester.getCenter(dial) + Offset(radius * 0.54, 0));
      await tester.pumpAndSettle();
      expect(time!.hour, 15);
      expect(find.text('PM'), findsNothing);
    });

    testWidgets('digital buttons step and clamp', (tester) async {
      TimeOfDay? time;
      await tester.pumpWidget(
        testApp(
          SmartTimePicker(
            value: const TimeOfDay(hour: 9, minute: 45),
            mode: SmartTimePickerMode.digital,
            minuteInterval: 15,
            maxTime: const TimeOfDay(hour: 11, minute: 0),
            onChanged: (t) => time = t,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Minute +'));
      await tester.pumpAndSettle();
      expect(time, const TimeOfDay(hour: 10, minute: 0));
      await tester.tap(find.bySemanticsLabel('Hour +'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Hour +'));
      await tester.pumpAndSettle();
      expect(time, const TimeOfDay(hour: 11, minute: 0));
      await tester.tap(find.bySemanticsLabel('Hour −'));
      await tester.pumpAndSettle();
      expect(time!.hour, 10);
    });

    testWidgets('wheels snap, follow the keyboard and semantics', (
      tester,
    ) async {
      TimeOfDay? time;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        testApp(
          SmartTimePicker(
            value: const TimeOfDay(hour: 9, minute: 0),
            mode: SmartTimePickerMode.wheel,
            onChanged: (t) => time = t,
          ),
        ),
      );
      final wheels = find.byType(ListWheelScrollView);
      await tester.drag(wheels.first, const Offset(0, -88));
      await tester.pumpAndSettle();
      expect(time!.hour, 11);
      Focus.of(tester.element(wheels.at(1))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(time!.minute, 1);
      final minute = find.semantics.byLabel('Minute');
      expect(minute.evaluate().single.value, '01');
      tester.semantics.increase(minute);
      await tester.pumpAndSettle();
      expect(time!.minute, 2);
      handle.dispose();
    });

    testWidgets('slots and durations', (tester) async {
      SmartTimeSlot? slot;
      Duration? duration;
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              SmartTimeSlotPicker(
                slots: SmartTimeSlot.generate(
                  start: const TimeOfDay(hour: 9, minute: 0),
                  end: const TimeOfDay(hour: 11, minute: 0),
                  isAvailable: (t) => t.hour != 10,
                ),
                onChanged: (s) => slot = s,
              ),
              SmartDurationPicker(
                max: const Duration(hours: 2),
                presets: const [Duration(minutes: 45)],
                onChanged: (d) => duration = d,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('10:00 AM'));
      expect(slot, isNull);
      await tester.tap(find.text('9:30 AM'));
      expect(slot!.start, const TimeOfDay(hour: 9, minute: 30));
      await tester.ensureVisible(find.text('45:00'));
      await tester.tap(find.text('45:00'));
      await tester.pumpAndSettle();
      expect(duration, const Duration(minutes: 45));
      // Dragging past the maximum clamps the total.
      await tester.drag(
        find.byType(ListWheelScrollView).first,
        const Offset(0, -88),
      );
      await tester.pumpAndSettle();
      expect(duration, const Duration(hours: 2));
    });
  });

  testWidgets('date wheels shorten the day with the month', (tester) async {
    DateTime? date;
    await tester.pumpWidget(
      testApp(
        SmartDatePicker.wheel(value: jan(31), onChanged: (d) => date = d),
      ),
    );
    await tester.drag(
      find.byType(ListWheelScrollView).at(1),
      const Offset(0, -44),
    );
    await tester.pumpAndSettle();
    expect(date, DateTime(2025, 2, 28));
  });

  testWidgets('date-time limits apply to the time on the first day', (
    tester,
  ) async {
    DateTime? value;
    setSize(tester, const Size(1000, 800));
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartDateTimePicker(
            value: DateTime(2025, 1, 20, 8),
            firstDate: DateTime(2025, 1, 15, 14),
            onChanged: (d) => value = d,
          ),
        ),
      );
      await tester.tap(day(jan(15)));
      await tester.pumpAndSettle();
    });
    expect(value, DateTime(2025, 1, 15, 14));
  });

  testWidgets('date-time picker keeps UTC and zoned values', (tester) async {
    DateTime? value;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartDateTimePicker(
            value: DateTime.utc(2025, 1, 20, 8),
            onChanged: (d) => value = d,
          ),
        ),
      );
      await tester.tap(day(jan(22)));
      await tester.pumpAndSettle();
    });
    expect(value, DateTime.utc(2025, 1, 22, 8));
  });

  testWidgets('month and year pickers', (tester) async {
    DateTime? month;
    int? year;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              SmartMonthPicker(
                firstDate: DateTime(2025, 3),
                onChanged: (m) => month = m,
              ),
              SmartYearPicker(onChanged: (y) => year = y),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Feb'));
      expect(month, isNull);
      await tester.tap(find.bySemanticsLabel('Next year'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feb'));
      expect(month, DateTime(2026, 2));
      await tester.ensureVisible(find.text('2024'));
      await tester.tap(find.text('2024'));
      await tester.pumpAndSettle();
    });
    expect(year, 2024);
  });

  testWidgets('timezone search', (tester) async {
    String? zone;
    await tester.pumpWidget(
      testApp(
        SmartTimezonePicker(
          onChanged: (z) => zone = z,
          referenceDate: DateTime.utc(2025),
        ),
      ),
    );
    await tester.enterText(find.byType(CupertinoTextField), 'phnom');
    await tester.pumpAndSettle();
    expect(find.text('Asia · UTC+07:00'), findsOneWidget);
    await tester.tap(find.text('Phnom Penh'));
    expect(zone, 'Asia/Phnom_Penh');
    await tester.enterText(find.byType(CupertinoTextField), 'nowhere');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
  });

  testWidgets('recurrence builder', (tester) async {
    SmartRecurrenceRule? rule;
    setSize(tester, const Size(420, 1100));
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(SmartRecurrencePicker(onChanged: (r) => rule = r)),
      );
      // Wednesday is implied by the start date and cannot be the last one off.
      await tester.tap(find.bySemanticsLabel('Wednesday'));
      expect(rule, isNull);
      await tester.tap(find.bySemanticsLabel('Friday'));
      await tester.pumpAndSettle();
      expect(rule!.toRRule(), 'FREQ=WEEKLY;BYDAY=WE,FR');
      expect(find.text('Friday, 17 January 2025'), findsOneWidget);
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Repeat every +'));
      await tester.pumpAndSettle();
      expect(find.text('2 months'), findsOneWidget);
      await tester.tap(find.text('After'));
      await tester.pumpAndSettle();
      expect(rule!.count, 10);
      await tester.tap(find.text('On date'));
      await tester.pumpAndSettle();
      expect(rule!.until, DateTime(2025, 4, 15));
      await tester.tap(find.text('Never'));
      await tester.pumpAndSettle();
      expect((rule!.count, rule!.until), (null, null));
    });
  });
}
