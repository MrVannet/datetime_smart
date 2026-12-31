import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  DateTime jan(int d) => DateTime(2025, 1, d);

  testWidgets('selects a date', (tester) async {
    DateTime? picked;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(SmartDatePicker(value: jan(10), onChanged: (d) => picked = d)),
      );
      expect(find.text('January 2025'), findsOneWidget);
      await tester.tap(day(jan(20)));
      await tester.pumpAndSettle();
    });
    expect(picked, jan(20));
    expect(
      tester.getSemantics(day(jan(20))),
      isSemantics(isButton: true, isSelected: true, isEnabled: true),
    );
    expect(tester.getSemantics(day(jan(10))), isSemantics(isSelected: false));
  });

  testWidgets('disabled dates cannot be selected', (tester) async {
    var calls = 0;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartDatePicker(
            value: jan(10),
            onChanged: (_) => calls++,
            constraints: SmartDateConstraints(
              firstDate: jan(5),
              lastDate: jan(25),
              disabledDates: [jan(15)],
            ),
          ),
        ),
      );
      for (final d in [3, 15, 28]) {
        await tester.tap(day(jan(d)));
      }
      await tester.pumpAndSettle();
    });
    expect(calls, 0);
    expect(tester.getSemantics(day(jan(15))), isSemantics(isEnabled: false));
    // Struck through, so not marked by colour alone.
    final text = tester.widget<Text>(find.text('15'));
    expect(text.style!.decoration, TextDecoration.lineThrough);
  });

  testWidgets('navigates by button, swipe and month/year zoom', (tester) async {
    final months = <DateTime>[];
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(SmartCalendar(onMonthChanged: months.add)),
      );
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('March 2025'), findsOneWidget);
      expect(months, [DateTime(2025, 2), DateTime(2025, 3)]);

      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('February 2025'), findsOneWidget);

      await tester.tap(find.text('February 2025'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2025'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aug'));
      await tester.pumpAndSettle();
      expect(find.text('August 2027'), findsOneWidget);
    });
  });

  testWidgets('navigation stops at the limits', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartCalendar(
            constraints: SmartDateConstraints(
              firstDate: jan(1),
              lastDate: jan(31),
            ),
          ),
        ),
      );
    });
    for (final label in ['Previous month', 'Next month']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(isEnabled: false),
      );
    }
  });

  testWidgets('keyboard moves and selects', (tester) async {
    DateTime? picked;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(SmartDatePicker(value: jan(15), onChanged: (d) => picked = d)),
      );
      Focus.of(tester.element(find.byType(PageView))).requestFocus();
      await tester.pump();
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.enter);
      expect(picked, jan(23));
      await press(LogicalKeyboardKey.home);
      await press(LogicalKeyboardKey.space);
      expect(picked, jan(20));
      await press(LogicalKeyboardKey.end);
      await press(LogicalKeyboardKey.arrowLeft);
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.enter);
      expect(picked, jan(18));
      await press(LogicalKeyboardKey.pageDown);
      expect(find.text('February 2025'), findsOneWidget);
      await press(LogicalKeyboardKey.enter);
      expect(picked, DateTime(2025, 2, 18));
      await press(LogicalKeyboardKey.pageUp);
      expect(find.text('January 2025'), findsOneWidget);
    });
  });

  testWidgets('arrow keys follow RTL', (tester) async {
    DateTime? picked;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartDatePicker(value: jan(15), onChanged: (d) => picked = d),
          direction: TextDirection.rtl,
        ),
      );
      Focus.of(tester.element(find.byType(PageView))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    });
    expect(picked, jan(16));
  });

  testWidgets('multiple selection toggles and respects the maximum', (
    tester,
  ) async {
    var dates = <DateTime>[];
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartMultiDatePicker(maxSelection: 2, onChanged: (d) => dates = d),
        ),
      );
      for (final d in [20, 10, 12]) {
        await tester.tap(day(jan(d)));
        await tester.pump();
      }
      expect(dates, [jan(10), jan(20)]);
      expect(find.text('2 selected / 2'), findsOneWidget);
      await tester.tap(day(jan(10)));
      await tester.pumpAndSettle();
      expect(dates, [jan(20)]);
      await tester.ensureVisible(find.text('Clear'));
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(dates, isEmpty);
    });
  });

  group('range', () {
    testWidgets('selects, restarts and reports only complete ranges', (
      tester,
    ) async {
      final ranges = <SmartDateRange>[];
      setSize(tester, const Size(420, 900));
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(SmartDateRangePicker(onChanged: ranges.add)),
        );
        await tester.tap(day(jan(10)));
        await tester.pumpAndSettle();
        expect(ranges, isEmpty);
        await tester.tap(day(jan(14)));
        await tester.pumpAndSettle();
        expect(ranges, [SmartDateRange(jan(10), jan(14))]);
        // An earlier tap starts again.
        await tester.tap(day(jan(20)));
        await tester.tap(day(jan(18)));
        await tester.tap(day(jan(19)));
        await tester.pumpAndSettle();
      });
      expect(ranges.last, SmartDateRange(jan(18), jan(19)));
    });

    testWidgets('does not span disabled days or exceed the maximum', (
      tester,
    ) async {
      final ranges = <SmartDateRange>[];
      setSize(tester, const Size(420, 900));
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            SmartDateRangePicker(
              onChanged: ranges.add,
              maxDays: 4,
              constraints: SmartDateConstraints(disabledDates: [jan(12)]),
            ),
          ),
        );
        await tester.tap(day(jan(10)));
        await tester.tap(day(jan(13)));
        await tester.tap(day(jan(17)));
        await tester.tap(day(jan(18)));
        await tester.pumpAndSettle();
      });
      expect(ranges, [SmartDateRange(jan(17), jan(18))]);
    });

    testWidgets('shows two months when wide', (tester) async {
      setSize(tester, const Size(1000, 900));
      await atTime(tester, () async {
        await tester.pumpWidget(testApp(const SmartDateRangePicker()));
      });
      expect(find.text('February 2025'), findsOneWidget);
    });

    testWidgets('presets', (tester) async {
      SmartDateRange? range;
      final presets = <SmartQuickRange>[];
      setSize(tester, const Size(420, 1200));
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            SmartQuickRangePicker(
              onChanged: (r) => range = r,
              onPresetChanged: presets.add,
            ),
          ),
        );
        await tester.tap(find.text('Last 7 days'));
        await tester.pumpAndSettle();
        expect(range, SmartDateRange(jan(9), jan(15)));
        await tester.tap(find.text('Custom range'));
        await tester.pumpAndSettle();
        await tester.tap(day(jan(1)));
        await tester.tap(day(jan(2)));
        await tester.pumpAndSettle();
      });
      expect(range, SmartDateRange(jan(1), jan(2)));
      expect(presets, [SmartQuickRange.last7Days, SmartQuickRange.custom]);
    });

    testWidgets('a stay may end on an unavailable night', (tester) async {
      final stays = <SmartDateRange>[];
      setSize(tester, const Size(420, 900));
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            SmartBookingDatePicker(
              onChanged: stays.add,
              minNights: 2,
              constraints: SmartDateConstraints(disabledDates: [jan(12)]),
            ),
          ),
        );
        // The 12th cannot be a check-in …
        await tester.tap(day(jan(12)));
        await tester.pump();
        await tester.tap(day(jan(10)));
        await tester.pump();
        // … one night is too short, so this restarts on the 11th …
        await tester.tap(day(jan(11)));
        await tester.pump();
        await tester.tap(day(jan(10)));
        await tester.pump();
        // … but the 12th is a valid check-out.
        await tester.tap(day(jan(12)));
        await tester.pumpAndSettle();
      });
      expect(stays, [SmartDateRange(jan(10), jan(12))]);
      expect(find.text('2 nights'), findsOneWidget);
    });
  });

  testWidgets('strips select and page', (tester) async {
    DateTime? picked;
    DateTime? week;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              SmartWeekCalendar(
                value: jan(15),
                onChanged: (d) => picked = d,
                onWeekChanged: (d) => week = d,
              ),
            ],
          ),
        ),
      );
      await tester.tap(day(jan(17)));
      expect(picked, jan(17));
      await tester.tap(find.bySemanticsLabel('Next week'));
      await tester.pumpAndSettle();
      expect(week, jan(20));

      await tester.pumpWidget(
        testApp(
          SmartHorizontalCalendar(
            value: DateTime(2025, 6, 10),
            onChanged: (d) => picked = d,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('June 2025'), findsOneWidget);
      await tester.tap(day(DateTime(2025, 6, 11)));
      expect(picked, DateTime(2025, 6, 11));
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(picked, jan(15));
      expect(find.text('January 2025'), findsOneWidget);
    });
  });

  testWidgets('month calendar lists events of the selected day', (
    tester,
  ) async {
    SmartCalendarEvent? tapped;
    setSize(tester, const Size(420, 900));
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartMonthCalendar(
            value: jan(15),
            onEventTap: (e) => tapped = e,
            events: [
              SmartCalendarEvent(title: 'Trip', start: jan(20), end: jan(22)),
            ],
          ),
        ),
      );
      expect(find.text('No events'), findsOneWidget);
      await tester.tap(day(jan(21)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trip'));
    });
    expect(tapped!.title, 'Trip');
    // Ends at midnight on the 22nd, so that day is free.
    expect(tester.getSemantics(day(jan(22))).label, isNot(contains('event')));
    expect(tester.getSemantics(day(jan(20))).label, contains('1 event'));
  });

  testWidgets('year calendar and heatmap report taps', (tester) async {
    DateTime? month;
    (DateTime, num)? cell;
    setSize(tester, const Size(500, 1400));
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              SmartYearCalendar(onMonthTap: (m) => month = m),
              SmartHeatmapCalendar(
                startDate: jan(6),
                endDate: jan(19),
                values: {jan(7): 5},
                onDayTap: (d, v) => cell = (d, v),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Next year'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mar').first);
      expect(month, DateTime(2026, 3));

      final grid = find.descendant(
        of: find.byType(SmartHeatmapCalendar),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.size.width == 36,
        ),
      );
      await tester.tapAt(tester.getTopLeft(grid) + const Offset(8, 28));
      await tester.pump();
    });
    expect(cell, (jan(7), 5));
    expect(find.text('7 Jan 2025: 5'), findsOneWidget);
  });

  testWidgets('first day of the week and text direction', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          const SmartCalendar(),
          theme: const SmartDateTimeTheme(firstDayOfWeek: DateTime.sunday),
        ),
      );
    });
    expect(
      tester.getCenter(find.text('Sun')).dx,
      lessThan(tester.getCenter(find.text('Mon')).dx),
    );
  });

  testWidgets('external controller drives the calendar', (tester) async {
    await atTime(tester, () async {
      final controller = SmartCalendarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(testApp(SmartCalendar(controller: controller)));
      controller.goTo(DateTime(2030, 7));
      await tester.pumpAndSettle();
      expect(find.text('July 2030'), findsOneWidget);
    });
  });
}
