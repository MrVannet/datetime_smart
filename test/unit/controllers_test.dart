import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const second = Duration(seconds: 1);

  group('countdown', () {
    test('runs, pauses, resumes and completes once', () {
      fakeAsync((async) {
        var completed = 0;
        final c = SmartCountdownController(
          duration: second * 10,
          onCompleted: () => completed++,
        );
        expect(c.status, SmartTimerStatus.idle);
        c
          ..start()
          ..start();
        async.elapse(second * 4);
        expect(c.remaining, second * 6);
        expect(c.progress, closeTo(0.6, 1e-9));
        c.pause();
        async.elapse(second * 60);
        expect(c.remaining, second * 6);
        c.start();
        async.elapse(second * 6);
        expect(c.status, SmartTimerStatus.completed);
        expect(completed, 1);
        c.start();
        expect(c.isRunning, isFalse);
        c.reset(second * 3);
        expect((c.remaining, c.total), (second * 3, second * 3));
        c.dispose();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('uses the deadline, not the number of ticks', () {
      // Only the clock moves, as when an app is suspended.
      var now = DateTime(2025);
      withClock(Clock(() => now), () {
        fakeAsync((async) {
          final c = withClock(
            Clock(() => now),
            () => SmartCountdownController(duration: second * 60)..start(),
          );
          now = now.add(second * 45);
          withClock(Clock(() => now), () {
            expect(c.remaining, second * 15);
            now = now.add(second * 100);
            expect(c.remaining, Duration.zero);
          });
          c.dispose();
        });
      });
    });

    test('counts to a target and adds time', () {
      fakeAsync((async) {
        final c = SmartCountdownController.until(clock.now().add(second * 5));
        expect(c.isRunning, isTrue);
        c.addTime(second * 5);
        async.elapse(second * 7);
        expect(c.remaining, second * 3);
        c
          ..pause()
          ..addTime(second * -10);
        expect(c.remaining, Duration.zero);
        c.dispose();
        final past = SmartCountdownController.until(
          clock.now().subtract(second),
        );
        expect(past.status, SmartTimerStatus.completed);
        expect(past.progress, 0);
        past
          ..addTime(second)
          ..dispose();
      });
    });
  });

  test('stopwatch measures laps and pauses', () {
    fakeAsync((async) {
      final c = SmartStopwatchController()..lap();
      expect(c.laps, isEmpty);
      c
        ..start()
        ..start();
      async.elapse(second * 3);
      c.lap();
      async.elapse(second * 2);
      c
        ..lap()
        ..pause()
        ..pause();
      async.elapse(second * 9);
      expect(c.elapsed, second * 5);
      expect(c.laps, [second * 3, second * 2]);
      expect(c.currentLap, Duration.zero);
      c.start();
      async.elapse(second);
      expect(c.elapsed, second * 6);
      c.reset();
      expect(
        (c.elapsed, c.laps.length, c.isRunning),
        (Duration.zero, 0, false),
      );
      c
        ..start()
        ..dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });

  group('pomodoro', () {
    const config = SmartPomodoroConfig(
      focus: Duration(seconds: 10),
      shortBreak: Duration(seconds: 2),
      longBreak: Duration(seconds: 5),
      sessionsBeforeLongBreak: 2,
      autoStartNext: true,
    );

    test('cycles through all phases', () {
      fakeAsync((async) {
        final finished = <SmartPomodoroPhase>[];
        final c = SmartPomodoroController(
          config: config,
          onPhaseCompleted: finished.add,
        )..start();
        async.elapse(second * 10);
        expect(c.phase, SmartPomodoroPhase.shortBreak);
        async.elapse(second * 12);
        expect(c.phase, SmartPomodoroPhase.longBreak);
        expect(c.completedSessions, 2);
        async.elapse(second * 5);
        expect(c.phase, SmartPomodoroPhase.focus);
        expect(c.completedSessions, 0);
        expect(finished, [
          SmartPomodoroPhase.focus,
          SmartPomodoroPhase.shortBreak,
          SmartPomodoroPhase.focus,
          SmartPomodoroPhase.longBreak,
        ]);
        c.dispose();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('skip does not count; reset starts over', () {
      fakeAsync((async) {
        final c = SmartPomodoroController()..skip();
        expect(c.phase, SmartPomodoroPhase.shortBreak);
        expect((c.completedSessions, c.isRunning), (0, false));
        c.start();
        async.elapse(second);
        c.pause();
        expect(c.countdown.remaining, const Duration(minutes: 4, seconds: 59));
        c.resetPhase();
        expect(c.countdown.remaining, const Duration(minutes: 5));
        c.reset();
        expect(c.phase, SmartPomodoroPhase.focus);
        c.dispose();
      });
    });
  });

  test('calendar controller notifies only on change', () {
    withClock(Clock.fixed(DateTime(2025, 1, 15)), () {
      var notified = 0;
      final c = SmartCalendarController()..addListener(() => notified++);
      expect(c.displayedMonth, DateTime(2025));
      c
        ..goTo(DateTime(2025, 1, 30))
        ..view = SmartCalendarView.day;
      expect(notified, 0);
      c
        ..nextMonth()
        ..previousMonth()
        ..previousMonth();
      expect(c.displayedMonth, DateTime(2024, 12));
      c.view = SmartCalendarView.year;
      c.selection = SmartCalendarSelection.multiple([
        DateTime(2025, 2, 2),
        DateTime(2025, 2, 1),
        DateTime(2025, 2, 1, 9),
      ]);
      expect(c.selection.dates, [DateTime(2025, 2), DateTime(2025, 2, 2)]);
      c.clear();
      expect(c.selection.date, isNull);
      expect(notified, 6);
      c.dispose();
    });
    final pending = SmartCalendarSelection.range(DateTime(2025));
    expect((pending.isPending, pending.range), (true, null));
  });

  test('spring curve starts at 0, ends at 1 and overshoots', () {
    final curve = const SmartAnimation().springCurve;
    expect(curve.transform(0), 0);
    expect(curve.transform(1), 1);
    final samples = [for (var i = 1; i < 100; i++) curve.transform(i / 100)];
    expect(samples.reduce((a, b) => a > b ? a : b), greaterThan(1));
    expect(samples.last, closeTo(1, 0.02));
    expect(SmartAnimation.none.selection, Duration.zero);
    expect(const SmartAnimation(), const SmartAnimation().copyWith());
    expect(const SmartAnimation().hashCode, const SmartAnimation().hashCode);
    expect(curve, const SmartAnimation().springCurve);
    expect(curve.hashCode, const SmartAnimation().springCurve.hashCode);
  });
}
