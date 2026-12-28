import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('strict parsing', () {
    test('accepts exact matches', () {
      expect(
        SmartDateParser.parse('31/01/2025', 'dd/MM/yyyy'),
        DateTime(2025, 1, 31),
      );
      expect(
        SmartDateParser.parse('5 January 2025, 3:07 PM', 'd MMMM y, h:mm a'),
        DateTime(2025, 1, 5, 15, 7),
      );
      expect(SmartDateParser.parse('12:00 AM', 'hh:mm a'), DateTime(1970));
      expect(
        SmartDateParser.parse('2025-01-05 24:00:01.5', 'yyyy-MM-dd kk:mm:ss.S'),
        DateTime(2025, 1, 5, 0, 0, 1, 500),
      );
      expect(
        SmartDateParser.parse('01/01/70', 'dd/MM/yy', isUtc: true),
        DateTime.utc(1970),
      );
      expect(SmartDateParser.parse('0:30 pm', 'K:mm a').hour, 12);
    });

    test('parses Khmer names and digits', () {
      expect(
        SmartDateParser.parse('៥ មករា ២០២៥', 'd MMMM y', locale: 'km'),
        DateTime(2025, 1, 5),
      );
    });

    test('round-trips formatted values', () {
      const pattern = 'EEEE, d MMMM y HH:mm:ss';
      final date = DateTime(2024, 2, 29, 23, 59, 58);
      for (final locale in ['en', 'km', 'fr', 'de']) {
        expect(
          SmartDateParser.parse(
            date.format(pattern, locale: locale),
            pattern,
            locale: locale,
          ),
          date,
          reason: locale,
        );
      }
    });

    for (final (input, pattern) in [
      ('31/02/2025', 'dd/MM/yyyy'),
      ('29/02/2025', 'dd/MM/yyyy'),
      ('00/01/2025', 'dd/MM/yyyy'),
      ('01/13/2025', 'dd/MM/yyyy'),
      ('1/1/2025', 'dd/MM/yyyy'),
      ('01/01/2025x', 'dd/MM/yyyy'),
      ('01-01-2025', 'dd/MM/yyyy'),
      ('', 'dd/MM/yyyy'),
      ('25:00', 'HH:mm'),
      ('12:60', 'HH:mm'),
      ('13:00 AM', 'hh:mm a'),
      ('10:00', 'hh:mm'),
      ('25:00', 'kk:mm'),
      ('12:00 AM', 'KK:mm a'),
      ('Monday 5 January 2025', 'EEEE d MMMM y'),
      ('5 Foo 2025', 'd MMM y'),
      ('x', 'x'),
    ]) {
      test('rejects "$input" for $pattern', () {
        expect(
          () => SmartDateParser.parse(input, pattern),
          throwsFormatException,
        );
        expect(SmartDateParser.tryParse(input, pattern), isNull);
      });
    }

    test('tryParse accepts null', () {
      expect(SmartDateParser.tryParse(null, 'y'), isNull);
    });
  });

  group('timestamps', () {
    test('units are explicit', () {
      final expected = DateTime.utc(2025, 1, 1, 0, 0, 1);
      final seconds = expected.millisecondsSinceEpoch ~/ 1000;
      expect(
        SmartTimestamp.fromUnix(seconds, SmartTimestampUnit.seconds),
        expected,
      );
      expect(
        SmartTimestamp.fromUnix(
          seconds * 1000,
          SmartTimestampUnit.milliseconds,
        ),
        expected,
      );
      expect(
        SmartTimestamp.fromUnix(
          seconds * 1000000,
          SmartTimestampUnit.microseconds,
          isUtc: false,
        ).toUtc(),
        expected,
      );
      expect(expected.unixSeconds, seconds);
      expect(expected.unixMilliseconds, seconds * 1000);
      expect(expected.unixMicroseconds, seconds * 1000000);
      expect(DateTime.utc(1969, 12, 31, 23, 59, 59, 500).unixSeconds, -1);
    });

    test('ISO 8601 is strict', () {
      expect(
        SmartTimestamp.parseIso8601('2025-01-31T10:00:00+07:00'),
        DateTime.utc(2025, 1, 31, 3),
      );
      expect(SmartTimestamp.parseIso8601('2025-01-31'), DateTime(2025, 1, 31));
      expect(DateTime.utc(2025).toIso8601Utc(), '2025-01-01T00:00:00.000Z');
      for (final bad in [
        '2025-02-30',
        '2025-13-01',
        '2025-01-01T24:00',
        '2025-01-01T10:60',
        '2025-01-01T10:00:60',
        'yesterday',
        null,
      ]) {
        expect(SmartTimestamp.tryParseIso8601(bad), isNull, reason: '$bad');
      }
    });
  });

  group('constraints and validation', () {
    final constraints = SmartDateConstraints(
      firstDate: DateTime(2025, 1, 10),
      lastDate: DateTime(2025, 1, 31),
      disabledDates: [DateTime(2025, 1, 15, 8)],
      disabledWeekdays: const {DateTime.sunday},
      selectableDayPredicate: (d) => d.day != 20,
    );

    test('all rules apply', () {
      expect(constraints.isSelectable(DateTime(2025, 1, 10)), isTrue);
      expect(constraints.isSelectable(DateTime(2025, 1, 31, 23)), isTrue);
      expect(constraints.isSelectable(DateTime(2025, 1, 9)), isFalse);
      expect(constraints.isSelectable(DateTime(2025, 1, 15)), isFalse);
      expect(constraints.isSelectable(DateTime(2025, 1, 19)), isFalse);
      expect(constraints.isSelectable(DateTime(2025, 1, 20)), isFalse);
      expect(
        constraints.isRangeSelectable(
          DateTime(2025, 1, 13),
          DateTime(2025, 1, 16),
        ),
        isFalse,
      );
      expect(constraints.clamp(DateTime(2024)), DateTime(2025, 1, 10));
      expect(constraints.clamp(DateTime(2026)), DateTime(2025, 1, 31));
      expect(
        () => SmartDateConstraints(
          firstDate: DateTime(2025),
          lastDate: DateTime(2024),
        ),
        throwsArgumentError,
      );
    });

    test('messages are localized', () {
      final v = SmartDateValidator(
        constraints: constraints,
        isRequired: true,
        minDays: 2,
        maxDays: 5,
        rules: [(d) => d.day == 11 ? 'No 11th' : null],
      );
      expect(v.validate(null), 'This field is required');
      expect(v.validate(DateTime(2025)), 'Choose 10 Jan 2025 or later');
      expect(v.validate(DateTime(2025, 2)), 'Choose 31 Jan 2025 or earlier');
      expect(v.validate(DateTime(2025, 1, 15)), 'This date is not available');
      expect(v.validate(DateTime(2025, 1, 11)), 'No 11th');
      expect(v.validate(DateTime(2025, 1, 14)), isNull);
      expect(
        v.validate(null, const SmartDateTimeLocalizationsKm()),
        'សូមបំពេញព័ត៌មាននេះ',
      );
      SmartDateRange range(int a, int b) =>
          SmartDateRange(DateTime(2025, 1, a), DateTime(2025, 1, b));
      expect(v.validateRange(null), 'This field is required');
      expect(v.validateRange(range(10, 10)), 'Select at least 2 days');
      expect(v.validateRange(range(10, 16)), 'Select at most 5 days');
      expect(v.validateRange(range(11, 13)), 'No 11th');
      expect(v.validateRange(range(13, 14)), isNull);
      expect(v.checkRange(range(13, 15)), SmartDateError.unavailable);
      expect(
        v.message(SmartDateError.invalid, const SmartDateTimeLocalizationsEn()),
        'Enter a valid date',
      );
      expect(const SmartDateValidator().validate(null), isNull);
      expect(const SmartDateValidator().validateRange(null), isNull);
    });
  });
}
