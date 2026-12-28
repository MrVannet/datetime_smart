import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts instants, including linked zones', () {
    final date = DateTime.utc(2025, 1, 15, 12);
    expect(date.inTimezone('Asia/Phnom_Penh').hour, 19);
    expect(date.inTimezone('Asia/Tokyo').hour, 21);
    expect(date.inTimezone('America/New_York').hour, 7);
    expect(date.inTimezone('UTC').hour, 12);
    expect(date.inTimezone('Asia/Tokyo').isAtSameMomentAs(date), isTrue);
    // Same zone, different offset in summer.
    expect(
      DateTime.utc(2025, 7, 15, 12).inTimezone('America/New_York').hour,
      8,
    );
  });

  test('unknown zones fail clearly', () {
    expect(
      () => DateTime.utc(2025).inTimezone('Mars/Base'),
      throwsArgumentError,
    );
    expect(SmartTimezone.exists('Mars/Base'), isFalse);
    expect(SmartTimezone.exists('UTC'), isTrue);
    expect(SmartTimezone.exists('Asia/Phnom_Penh'), isTrue);
  });

  test('zone info reflects daylight saving time', () {
    final winter = SmartTimezone.info(
      'America/New_York',
      at: DateTime.utc(2025),
    );
    final summer = SmartTimezone.info(
      'America/New_York',
      at: DateTime.utc(2025, 7),
    );
    expect(
      (winter.offsetLabel, winter.abbreviation, winter.isDst),
      ('UTC-05:00', 'EST', false),
    );
    expect(
      (summer.offsetLabel, summer.abbreviation, summer.isDst),
      ('UTC-04:00', 'EDT', true),
    );
    expect((winter.city, winter.region), ('New York', 'America'));
    expect(SmartTimezone.info('UTC').region, isEmpty);
    expect(
      SmartTimezone.formatOffset(const Duration(hours: 5, minutes: 45)),
      'UTC+05:45',
    );
  });

  group('resolving wall time', () {
    const zone = 'America/New_York';

    test('unique', () {
      final r = SmartTimezone.resolve(DateTime(2025, 1, 15, 9), zone);
      expect(r.kind, SmartLocalTimeKind.unique);
      expect(r.value.toUtc(), DateTime.utc(2025, 1, 15, 14));
    });

    test('nonexistent: clocks go forward', () {
      final wall = DateTime.utc(2025, 3, 9, 2, 30);
      final later = SmartTimezone.resolve(wall, zone);
      expect(later.kind, SmartLocalTimeKind.nonexistent);
      expect((later.value.hour, later.value.minute), (3, 30));
      final earlier = SmartTimezone.resolve(
        wall,
        zone,
        nonexistent: SmartNonexistentTime.shiftBackward,
      );
      expect((earlier.value.hour, earlier.value.minute), (1, 30));
      expect(
        () => SmartTimezone.resolve(
          wall,
          zone,
          nonexistent: SmartNonexistentTime.reject,
        ),
        throwsA(
          isA<SmartTimezoneException>().having(
            (e) => '$e',
            'message',
            contains('does not exist'),
          ),
        ),
      );
    });

    test('ambiguous: clocks go back', () {
      final wall = DateTime.utc(2025, 11, 2, 1, 30);
      final first = SmartTimezone.resolve(wall, zone);
      final second = SmartTimezone.resolve(
        wall,
        zone,
        ambiguous: SmartAmbiguousTime.later,
      );
      expect(first.kind, SmartLocalTimeKind.ambiguous);
      expect(first.value.toUtc(), DateTime.utc(2025, 11, 2, 5, 30));
      expect(second.value.toUtc(), DateTime.utc(2025, 11, 2, 6, 30));
      expect((first.value.hour, second.value.hour), (1, 1));
      expect(
        () => SmartTimezone.resolve(
          wall,
          zone,
          ambiguous: SmartAmbiguousTime.reject,
        ),
        throwsA(isA<SmartTimezoneException>()),
      );
    });

    test('handles half-hour transitions', () {
      // Lord Howe Island moves its clocks by 30 minutes.
      final r = SmartTimezone.resolve(
        DateTime.utc(2025, 10, 5, 2, 15),
        'Australia/Lord_Howe',
      );
      expect(r.kind, SmartLocalTimeKind.nonexistent);
      expect((r.value.hour, r.value.minute), (2, 45));
    });
  });

  test('search', () {
    final at = DateTime.utc(2025);
    List<String> names(String q) => [
      for (final z in SmartTimezone.search(q, at: at)) z.name,
    ];
    expect(names('phnom penh'), ['Asia/Phnom_Penh']);
    expect(names('PHNOM_P'), ['Asia/Phnom_Penh']);
    expect(names('+05:45'), contains('Asia/Kathmandu'));
    expect(names('jst'), contains('Asia/Tokyo'));
    expect(names(''), hasLength(SmartTimezone.names.length));
    expect(names('zzz'), isEmpty);
  });

  test('local zone, now and day difference', () {
    withClock(Clock.fixed(DateTime.utc(2025, 1, 15, 20)), () {
      expect(SmartTimezone.now('Asia/Tokyo').day, 16);
    });
    expect(
      SmartTimezone.dayDifference(DateTime.utc(2025, 1, 15, 20), 'Asia/Tokyo'),
      1,
    );
    SmartTimezone.setLocal('Asia/Phnom_Penh');
    expect(SmartTimezone.localName, 'Asia/Phnom_Penh');
  });
}
