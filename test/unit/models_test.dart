import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;

void main() {
  group('business days', () {
    final calendar = SmartBusinessCalendar(
      holidays: [DateTime(2025, 1, 8)],
      isHoliday: (d) => d.month == 12 && d.day == 25,
    );

    test('skips weekends and holidays', () {
      final friday = DateTime(2025, 1, 3, 9);
      expect(calendar.addBusinessDays(friday, 1), DateTime(2025, 1, 6, 9));
      expect(calendar.addBusinessDays(friday, 4), DateTime(2025, 1, 10, 9));
      expect(
        calendar.subtractBusinessDays(DateTime(2025, 1, 10), 4),
        DateTime(2025, 1, 3),
      );
      expect(calendar.addBusinessDays(friday, 0), friday);
      expect(
        calendar.nextWorkingDay(DateTime(2025, 1, 7)),
        DateTime(2025, 1, 9),
      );
      expect(
        calendar.previousWorkingDay(DateTime(2025, 1, 6)),
        DateTime(2025, 1, 3),
      );
      expect(calendar.isWorkingDay(DateTime(2025, 12, 25)), isFalse);
    });

    test('counts inclusively in both directions', () {
      final a = DateTime(2025, 1, 3);
      final b = DateTime(2025, 1, 10);
      expect(calendar.workingDaysBetween(a, b), 5);
      expect(calendar.workingDaysBetween(b, a), -5);
    });

    test('supports other working weeks', () {
      final gulf = SmartBusinessCalendar(
        workingWeekdays: const {7, 1, 2, 3, 4},
      );
      expect(gulf.isWeekend(DateTime(2025, 1, 3)), isTrue);
      expect(gulf.isWorkingDay(DateTime(2025, 1, 5)), isTrue);
    });

    test('rejects impossible calendars', () {
      expect(
        () => SmartBusinessCalendar(workingWeekdays: const {}),
        throwsArgumentError,
      );
      expect(
        () => SmartBusinessCalendar(workingWeekdays: const {8}),
        throwsArgumentError,
      );
      expect(
        () =>
            SmartBusinessCalendar(isHoliday: (_) => true)
                .nextWorkingDay(DateTime(2025)),
        throwsStateError,
      );
    });
  });

  test('date range', () {
    final range = SmartDateRange(DateTime(2025, 1, 5, 9), DateTime(2025, 1, 3));
    expect(range.start, DateTime(2025, 1, 3));
    expect(range.dayCount, 3);
    expect(range.nights, 2);
    expect(range.days, hasLength(3));
    expect(range.contains(DateTime(2025, 1, 5, 23)), isTrue);
    expect(range.contains(DateTime(2025, 1, 6)), isFalse);
    final same = SmartDateRange(DateTime(2025, 1, 3), DateTime(2025, 1, 5));
    expect(range, same);
    expect(range.hashCode, same.hashCode);
    expect('$range', contains('2025-01-03'));
  });

  group('quick ranges', () {
    final now = DateTime(2025, 1, 15, 10);
    final expected = {
      SmartQuickRange.today: (DateTime(2025, 1, 15), DateTime(2025, 1, 15)),
      SmartQuickRange.yesterday: (DateTime(2025, 1, 14), DateTime(2025, 1, 14)),
      SmartQuickRange.last7Days: (DateTime(2025, 1, 9), DateTime(2025, 1, 15)),
      SmartQuickRange.last30Days: (
        DateTime(2024, 12, 17),
        DateTime(2025, 1, 15),
      ),
      SmartQuickRange.thisWeek: (DateTime(2025, 1, 13), DateTime(2025, 1, 19)),
      SmartQuickRange.lastWeek: (DateTime(2025, 1, 6), DateTime(2025, 1, 12)),
      SmartQuickRange.thisMonth: (DateTime(2025), DateTime(2025, 1, 31)),
      SmartQuickRange.lastMonth: (DateTime(2024, 12), DateTime(2024, 12, 31)),
      SmartQuickRange.thisYear: (DateTime(2025), DateTime(2025, 12, 31)),
      SmartQuickRange.lastYear: (DateTime(2024), DateTime(2024, 12, 31)),
    };
    for (final MapEntry(key: preset, value: (start, end)) in expected.entries) {
      test(preset.name, () {
        expect(preset.resolve(now: now), SmartDateRange(start, end));
      });
    }
    test('custom has no range; the clock is the default', () {
      expect(SmartQuickRange.custom.resolve(), isNull);
      withClock(Clock.fixed(now), () {
        expect(SmartQuickRange.today.resolve()!.start, DateTime(2025, 1, 15));
      });
    });
  });

  group('recurrence', () {
    final start = DateTime(2025, 1, 31);
    List<DateTime> take(SmartRecurrenceRule rule, int n, [DateTime? from]) =>
        rule.occurrences(from ?? start).take(n).toList();

    test('daily with interval and count', () {
      final rule = SmartRecurrenceRule(
        frequency: SmartRecurrenceFrequency.daily,
        interval: 2,
        count: 3,
      );
      expect(take(rule, 10), [
        start,
        DateTime(2025, 2, 2),
        DateTime(2025, 2, 4),
      ]);
      expect(rule.toRRule(), 'FREQ=DAILY;INTERVAL=2;COUNT=3');
    });

    test('weekly on chosen weekdays starts at the start date', () {
      final rule = SmartRecurrenceRule(weekdays: const {1, 5});
      expect(take(rule, 3, DateTime(2025, 1, 15)), [
        DateTime(2025, 1, 17),
        DateTime(2025, 1, 20),
        DateTime(2025, 1, 24),
      ]);
      expect(rule.toRRule(), 'FREQ=WEEKLY;BYDAY=MO,FR');
      expect(take(SmartRecurrenceRule(), 2), [start, DateTime(2025, 2, 7)]);
    });

    test('monthly skips or clamps missing days', () {
      final skip = SmartRecurrenceRule(
        frequency: SmartRecurrenceFrequency.monthly,
      );
      expect(take(skip, 3), [
        start,
        DateTime(2025, 3, 31),
        DateTime(2025, 5, 31),
      ]);
      expect(take(skip.copyWith(clampToMonthEnd: true), 3), [
        start,
        DateTime(2025, 2, 28),
        DateTime(2025, 3, 31),
      ]);
    });

    test('yearly on 29 February', () {
      final rule = SmartRecurrenceRule(
        frequency: SmartRecurrenceFrequency.yearly,
      );
      expect(take(rule, 2, DateTime(2024, 2, 29)), [
        DateTime(2024, 2, 29),
        DateTime(2028, 2, 29),
      ]);
    });

    test('until is inclusive', () {
      final rule = SmartRecurrenceRule(
        frequency: SmartRecurrenceFrequency.daily,
        until: DateTime(2025, 2, 2),
      );
      expect(rule.occurrences(start), hasLength(3));
      expect(rule.toRRule(), 'FREQ=DAILY;UNTIL=20250202');
    });

    test('copyWith switches between endings', () {
      final counted = SmartRecurrenceRule(count: 5);
      final dated = counted.copyWith(until: DateTime(2026));
      expect(dated.count, isNull);
      expect(dated.copyWith(count: 2).until, isNull);
      expect(dated.copyWith(neverEnds: true), SmartRecurrenceRule());
      expect(
        dated.copyWith(neverEnds: true).hashCode,
        SmartRecurrenceRule().hashCode,
      );
      expect('$counted', contains('COUNT=5'));
    });

    test('rejects invalid rules', () {
      expect(() => SmartRecurrenceRule(interval: 0), throwsArgumentError);
      expect(() => SmartRecurrenceRule(count: 0), throwsArgumentError);
      expect(
        () => SmartRecurrenceRule(weekdays: const {0}),
        throwsArgumentError,
      );
      expect(
        () => SmartRecurrenceRule(count: 1, until: DateTime(2025)),
        throwsArgumentError,
      );
    });
  });

  test('time slots', () {
    final slots = SmartTimeSlot.generate(
      start: const TimeOfDay(hour: 9, minute: 0),
      end: const TimeOfDay(hour: 11, minute: 0),
      interval: const Duration(minutes: 30),
      duration: const Duration(hours: 1),
      isAvailable: (t) => t.minute == 0,
    );
    expect(slots, hasLength(3));
    expect(slots[1].isAvailable, isFalse);
    expect(slots.last.end, const TimeOfDay(hour: 11, minute: 0));
    expect(
      slots.first,
      const SmartTimeSlot(
        start: TimeOfDay(hour: 9, minute: 0),
        duration: Duration(hours: 1),
      ),
    );
    expect(slots.toSet(), hasLength(3));
    expect(
      () => SmartTimeSlot.generate(
        start: const TimeOfDay(hour: 9, minute: 0),
        end: const TimeOfDay(hour: 10, minute: 0),
        interval: Duration.zero,
      ),
      throwsArgumentError,
    );
  });

  test('birthday ages', () {
    final on = DateTime(2025, 6, 15);
    int age(DateTime b) => SmartBirthdayPicker.ageOf(b, on: on);
    expect(age(DateTime(2000, 6, 15)), 25);
    expect(age(DateTime(2000, 6, 16)), 24);
    expect(
      SmartBirthdayPicker.ageOf(
        DateTime(2004, 2, 29),
        on: DateTime(2025, 2, 28),
      ),
      20,
    );
  });
}
