import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// One test per bug found during development.
void main() {
  testWidgets('long page views lay out at fractional widths', (tester) async {
    await atTime(tester, () async {
      for (var i = 0; i < 40; i++) {
        final width = 300 + i * 100 / 7;
        await tester.pumpWidget(
          testApp(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    SmartDatePicker(key: ValueKey(i), value: testNow),
                    SmartWeekCalendar(key: ValueKey(-i - 1), value: testNow),
                    SmartHorizontalCalendar(
                      key: ValueKey('$i'),
                      value: testNow,
                      itemWidth: 50 + i / 7,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    });
  });

  testWidgets('two quick taps move two months', (tester) async {
    await atTime(tester, () async {
      final controller = SmartCalendarController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(testApp(SmartCalendar(controller: controller)));
      final next = find.bySemanticsLabel('Next month');
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(controller.displayedMonth, DateTime(2025, 3));
    });
  });

  testWidgets('a field opens from the keyboard', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(testApp(SmartDateField()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(SmartCalendar), findsOneWidget);
    });
  });

  testWidgets('reset restores the initial value of a controller', (
    tester,
  ) async {
    final form = GlobalKey<FormState>();
    final controller = ValueNotifier<DateTime?>(DateTime(2025, 1, 3));
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      testApp(
        Form(
          key: form,
          child: SmartDateField(controller: controller),
        ),
      ),
    );
    controller.value = DateTime(2025, 2, 2);
    await tester.pump();
    form.currentState!.reset();
    await tester.pump();
    expect(controller.value, DateTime(2025, 1, 3));
  });

  testWidgets('switching styles animates icon buttons without errors', (
    tester,
  ) async {
    await atTime(tester, () async {
      for (final style in SmartDateTimeStyle.values) {
        await tester.pumpWidget(
          testApp(SmartDatePicker(value: testNow, style: style)),
        );
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.takeException(), isNull, reason: style.name);
      }
      await tester.pumpAndSettle();
    });
  });

  testWidgets('a past target may rebuild its parent on completion', (
    tester,
  ) async {
    var completed = 0;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                Text('$completed'),
                SmartCountdown.circular(
                  target: DateTime(2024),
                  onCompleted: () => setState(() => completed++),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(completed, 1);
    });
  });
}
