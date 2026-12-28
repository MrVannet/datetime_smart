import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2025, 1, 5, 15, 4, 9, 7, 8);

  group('formatting', () {
    test('formats the documented patterns', () {
      expect(date.format('dd/MM/yyyy'), '05/01/2025');
      expect(date.format('MM/dd/yyyy'), '01/05/2025');
      expect(date.format('yyyy-MM-dd'), '2025-01-05');
      expect(date.format('EEEE, dd MMMM yyyy'), 'Sunday, 05 January 2025');
      expect(date.format('hh:mm a'), '03:04 PM');
      expect(date.format('HH:mm:ss'), '15:04:09');
    });

    test('supports every documented field', () {
      expect(date.format('yy y'), '25 2025');
      expect(date.format('M MMM MMMMM L LLLL'), '1 Jan J 1 January');
      expect(date.format('E EEEEE c'), 'Sun S Sun');
      expect(date.format('H h K k'), '15 3 3 15');
      expect(date.format('S SSS SSSSSS SSSSSSS'), '0 007 007008 0070080');
      expect(date.format('D Q QQQ'), '5 1 Q1');
      expect(DateTime(2025).format('h K k a'), '12 0 24 AM');
    });

    test('handles quotes and rejects bad patterns', () {
      expect(date.format("'day' d 'o''clock' ''"), "day 5 o'clock '");
      expect(() => date.format("'open"), throwsFormatException);
      expect(() => date.format('x'), throwsFormatException);
    });

    test('formats Khmer with optional Khmer digits', () {
      expect(date.format('EEEE d MMMM y', locale: 'km'), 'អាទិត្យ 5 មករា 2025');
      expect(
        date.format('d MMMM y', locale: 'km', nativeDigits: true),
        '៥ មករា ២០២៥',
      );
    });

    test('uses intl names for other languages', () {
      expect(
        date.format('EEEE d MMMM y', locale: 'fr'),
        'dimanche 5 janvier 2025',
      );
      expect(date.format('d MMMM', locale: 'pt-BR'), '5 janeiro');
      expect(date.format('MMMM', locale: 'xx'), 'January');
    });
  });

  test('properties follow the injected clock', () {
    withClock(Clock.fixed(DateTime(2025, 3, 1, 12)), () {
      expect(DateTime(2025, 3, 1, 23).isToday, isTrue);
      expect(DateTime(2025, 2, 28).isYesterday, isTrue);
      expect(DateTime(2025, 3, 2).isTomorrow, isTrue);
      expect(DateTime(2025, 3, 2).isToday, isFalse);
      expect(DateTime(2025, 3, 1, 11).isPast, isTrue);
      expect(DateTime(2025, 3, 1, 13).isFuture, isTrue);
      expect(DateTime.now().toUtc().isUtc, isTrue);
    });
    expect(DateTime(2025, 3).isWeekend, isTrue);
    expect(DateTime(2025, 3, 3).isWeekday, isTrue);
    expect(DateTime(2025, 2).daysInMonth, 28);
    expect(DateTime(2024, 12, 31).dayOfYear, 366);
    expect(DateTime(2025, 5).quarter, 2);
  });

  test('leap years follow the Gregorian rules', () {
    expect(DateTime(2024).isLeapYear, isTrue);
    expect(DateTime(2023).isLeapYear, isFalse);
    expect(DateTime(1900).isLeapYear, isFalse);
    expect(DateTime(2000).isLeapYear, isTrue);
  });

  test('ISO week numbers at year boundaries', () {
    expect(DateTime(2021).isoWeekNumber, 53);
    expect(DateTime(2024, 12, 30).isoWeekNumber, 1);
    expect(DateTime(2020, 12, 31).isoWeekNumber, 53);
    expect(DateTime(2025, 1, 6).isoWeekNumber, 2);
  });

  test('boundaries', () {
    final d = DateTime(2024, 2, 14, 9, 30);
    expect(d.startOfDay, DateTime(2024, 2, 14));
    expect(d.endOfDay, DateTime(2024, 2, 14, 23, 59, 59, 999, 999));
    expect(d.startOfWeek, DateTime(2024, 2, 12));
    expect(d.endOfWeek, DateTime(2024, 2, 18, 23, 59, 59, 999, 999));
    expect(d.startOfWeekFrom(DateTime.sunday), DateTime(2024, 2, 11));
    expect(d.startOfMonth, DateTime(2024, 2));
    expect(d.endOfMonth, DateTime(2024, 2, 29, 23, 59, 59, 999, 999));
    expect(d.startOfYear, DateTime(2024));
    expect(d.endOfYear, DateTime(2024, 12, 31, 23, 59, 59, 999, 999));
    expect(DateTime.utc(2024, 12, 9).endOfMonth.isUtc, isTrue);
    expect(() => d.startOfWeekFrom(8), throwsRangeError);
  });

  group('arithmetic', () {
    test('keeps the time of day and kind', () {
      expect(date.addDays(30), DateTime(2025, 2, 4, 15, 4, 9, 7, 8));
      expect(date.subtractDays(5), DateTime(2024, 12, 31, 15, 4, 9, 7, 8));
      expect(date.addWeeks(2).subtractWeeks(2), date);
      expect(DateTime.utc(2025).addMonths(1).isUtc, isTrue);
    });

    test('clamps month-end overflow', () {
      expect(DateTime(2025, 1, 31).addMonths(1), DateTime(2025, 2, 28));
      expect(DateTime(2024, 1, 31).addMonths(1), DateTime(2024, 2, 29));
      expect(DateTime(2025, 3, 31).subtractMonths(1), DateTime(2025, 2, 28));
      expect(DateTime(2025, 10, 31).addMonths(1), DateTime(2025, 11, 30));
    });

    test('crosses year boundaries both ways', () {
      expect(DateTime(2025, 12, 15).addMonths(1), DateTime(2026, 1, 15));
      expect(DateTime(2025, 1, 15).subtractMonths(1), DateTime(2024, 12, 15));
      expect(DateTime(2025, 1, 15).addMonths(-25), DateTime(2022, 12, 15));
    });

    test('29 February clamps in common years', () {
      expect(DateTime(2024, 2, 29).addYears(1), DateTime(2025, 2, 28));
      expect(DateTime(2024, 2, 29).addYears(4), DateTime(2028, 2, 29));
      expect(DateTime(2024, 2, 29).subtractYears(1), DateTime(2023, 2, 28));
    });

    test('zoned values keep wall time across DST', () {
      final before = DateTime.utc(
        2025,
        3,
        8,
        14,
      ).inTimezone('America/New_York');
      expect(before.hour, 9);
      final after = before.addDays(1);
      expect(after.hour, 9);
      // Calendar arithmetic: only 23 hours really passed.
      expect(after.difference(before), const Duration(hours: 23));
      // Elapsed arithmetic: 24 hours later the wall clock shows 10:00.
      expect(before.add(const Duration(days: 1)).hour, 10);
    });
  });

  test('comparison', () {
    final a = DateTime(2025, 1, 5);
    expect(a.isSameDay(DateTime(2025, 1, 5, 23)), isTrue);
    expect(a.isSameWeek(DateTime(2024, 12, 30)), isTrue);
    expect(a.isSameWeek(DateTime(2025, 1, 6)), isFalse);
    expect(
      a.isSameWeek(DateTime(2025, 1, 6), firstDayOfWeek: DateTime.sunday),
      isTrue,
    );
    expect(a.isSameMonth(DateTime(2024, 1, 5)), isFalse);
    expect(a.isSameYear(DateTime(2025, 12)), isTrue);
    expect(a.isBetween(a, DateTime(2025, 2)), isTrue);
    expect(a.isBetween(a, DateTime(2025, 2), inclusive: false), isFalse);
    expect(a.calendarDaysUntil(DateTime(2025, 2, 5)), 31);
  });

  group('relative time', () {
    final now = DateTime(2025, 6, 15, 12);
    String ago(DateTime d, [String? locale]) =>
        d.timeAgo(relativeTo: now, locale: locale);

    test('past', () {
      expect(ago(DateTime(2025, 6, 15, 11, 59, 30)), 'Just now');
      expect(ago(DateTime(2025, 6, 15, 11, 59)), '1 minute ago');
      expect(ago(DateTime(2025, 6, 15, 11, 15)), '45 minutes ago');
      expect(ago(DateTime(2025, 6, 15, 9)), '3 hours ago');
      expect(ago(DateTime(2025, 6, 14, 11)), 'Yesterday');
      expect(ago(DateTime(2025, 6, 12)), '3 days ago');
      expect(ago(DateTime(2025, 6)), '2 weeks ago');
      expect(ago(DateTime(2025, 3)), '3 months ago');
      expect(ago(DateTime(2024, 6, 20)), '11 months ago');
      expect(ago(DateTime(2023, 6)), '2 years ago');
    });

    test('future', () {
      expect(ago(DateTime(2025, 6, 15, 12, 5)), 'in 5 minutes');
      expect(ago(DateTime(2025, 6, 16, 13)), 'Tomorrow');
      expect(ago(DateTime(2025, 6, 18)), 'in 3 days');
      expect(ago(DateTime(2027, 6, 18)), 'in 2 years');
    });

    test('Khmer', () {
      expect(ago(DateTime(2025, 6, 15, 11, 55), 'km'), '5 នាទីមុន');
      expect(ago(DateTime(2025, 6, 18), 'km'), '3 ថ្ងៃទៀត');
      expect(
        DateTime(
          2025,
          6,
          12,
        ).timeAgo(relativeTo: now, locale: 'km', nativeDigits: true),
        '៣ ថ្ងៃមុន',
      );
    });

    test('uses the injected clock and zone by default', () {
      withClock(Clock.fixed(now), () {
        expect(DateTime(2025, 6, 15, 11).timeAgo(), '1 hour ago');
        expect(now.toUtc().timeAgo(), 'Just now');
        expect(now.inTimezone('Asia/Tokyo').timeAgo(), 'Just now');
      });
    });
  });

  test('duration formatting', () {
    const d = Duration(hours: 26, minutes: 3, seconds: 4, milliseconds: 560);
    expect(d.toClockString(), '26:03:04');
    expect(const Duration(seconds: 65).toClockString(), '01:05');
    expect(
      const Duration(seconds: 65).toClockString(alwaysShowHours: true),
      '00:01:05',
    );
    expect(
      const Duration(milliseconds: 1230).toClockString(showCentiseconds: true),
      '00:01.23',
    );
    expect(const Duration(seconds: -5).toClockString(), '-00:05');
    expect(
      const Duration(milliseconds: 1001).ceilToSecond,
      const Duration(seconds: 2),
    );
  });
}
