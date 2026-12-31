import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('digital clock ticks on the second', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(testApp(const SmartClock.digital()));
      expect(find.bySemanticsLabel(RegExp('10:08 AM')), findsOneWidget);
      expect(find.text('Wednesday, 15 January 2025'), findsOneWidget);
      await tester.pump(const Duration(seconds: 18));
      await tester.pump(const Duration(seconds: 1));
      expect(find.bySemanticsLabel(RegExp('10:09 AM')), findsOneWidget);
    });
  });

  testWidgets('world clock names the day in each zone', (tester) async {
    await atTime(tester, now: DateTime.utc(2025, 1, 15, 20), () async {
      await tester.pumpWidget(
        testApp(
          const SmartWorldClock(
            timezones: ['Asia/Tokyo', 'UTC'],
            labels: {'UTC': 'Reference'},
          ),
        ),
      );
      expect(find.textContaining('UTC+09:00'), findsOneWidget);
      expect(find.text('Reference'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('5:00 AM')), findsOneWidget);
    });
  });

  testWidgets('countdown completes and can be reset', (tester) async {
    var completed = 0;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartCountdown.circular(
            duration: const Duration(seconds: 3),
            onCompleted: () => completed++,
          ),
        ),
      );
      expect(find.bySemanticsLabel('00:03'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pump(const Duration(seconds: 5));
      expect(completed, 0);
      await tester.tap(find.bySemanticsLabel('Resume'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(completed, 1);
      expect(find.text('Completed'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Reset'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('00:03'), findsOneWidget);
    });
  });

  testWidgets('a target in the past completes after the build', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          StatefulBuilder(
            builder: (context, setState) => SmartCountdown.flip(
              target: DateTime(2020),
              // Would throw if called during the build.
              onCompleted: () => setState(() {}),
            ),
          ),
        ),
      );
      await tester.pump();
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('flip countdown describes itself and flips', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(const SmartCountdown.flip(duration: Duration(minutes: 1))),
      );
      expect(
        find.bySemanticsLabel('0 Day, 0 Hour, 1 Minute, 0 Second'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      // A new duration replaces the internal controller.
      await tester.pumpWidget(
        testApp(const SmartCountdown.flip(duration: Duration(hours: 2))),
      );
      await tester.pump();
      expect(find.bySemanticsLabel(RegExp('2 Hour')), findsOneWidget);
    });
  });

  testWidgets('stopwatch records laps', (tester) async {
    final laps = <Duration>[];
    await atTime(tester, () async {
      await tester.pumpWidget(testApp(SmartStopwatch(onLap: laps.add)));
      await tester.tap(find.bySemanticsLabel('Start'));
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.bySemanticsLabel('Lap'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.bySemanticsLabel('Pause'));
      await tester.pumpAndSettle();
      expect(laps, [const Duration(seconds: 2)]);
      expect(find.text('Lap 1'), findsOneWidget);
      expect(find.text('00:03.00'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Lap 1'), findsNothing);
    });
  });

  testWidgets('pomodoro moves to the break', (tester) async {
    SmartPomodoroPhase? done;
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartPomodoroTimer(
            config: const SmartPomodoroConfig(focus: Duration(seconds: 2)),
            onPhaseCompleted: (p) => done = p,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Start'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(done, SmartPomodoroPhase.focus);
      expect(find.text('Short break'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Focus'), findsOneWidget);
    });
  });

  testWidgets('hidden clocks stop ticking', (tester) async {
    await atTime(tester, () async {
      var builds = 0;
      Widget app({required bool visible}) => testApp(
        TickerMode(
          enabled: visible,
          child: SmartTimeBuilder(
            builder: (_, _) {
              builds++;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(app(visible: true));
      await tester.pump(const Duration(seconds: 2));
      expect(builds, greaterThan(1));
      await tester.pumpWidget(app(visible: false));
      final before = builds;
      await tester.pump(const Duration(seconds: 5));
      expect(builds, before);
    });
  });

  testWidgets('agenda marks the current time between events', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartAgendaTimeline(
            shrinkWrap: true,
            events: [
              SmartCalendarEvent(
                title: 'Later',
                start: DateTime(2025, 1, 15, 14),
              ),
              SmartCalendarEvent(
                title: 'Earlier',
                start: DateTime(2025, 1, 15, 8),
              ),
              SmartCalendarEvent(
                title: 'Other',
                start: DateTime(2025, 1, 16, 8),
              ),
            ],
          ),
        ),
      );
    });
    double y(Finder f) => tester.getCenter(f).dy;
    final now = find.bySemanticsLabel('Now, 10:08 AM');
    expect(y(now), greaterThan(y(find.text('Earlier'))));
    expect(y(now), lessThan(y(find.text('Later'))));
    expect(find.textContaining('Tomorrow'), findsOneWidget);
  });
}
