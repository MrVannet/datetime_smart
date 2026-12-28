# Timezones

Zones are IANA names. Conversions follow each zone's rules, including daylight
saving time.

```dart
final now = DateTime.now();
final phnomPenh = now.inTimezone('Asia/Phnom_Penh');
final info = SmartTimezone.info('America/New_York', at: now);
debugPrint('$phnomPenh ${info.offsetLabel} ${info.isDst}');
```

An unknown name throws a `SmartTimezoneException`. Check with
`SmartTimezone.exists(name)`.

## Loading

The database is bundled and loads on first use. To choose when that happens,
call `SmartTimezone.initialize()` at start-up. The complete database is used
because the smaller ones omit linked zones such as `Asia/Phnom_Penh`.

## From wall-clock time to an instant

When clocks change, some local times do not exist and others happen twice.
`resolve` tells you which case you have and lets you choose.

```dart
final result = SmartTimezone.resolve(
  DateTime(2025, 3, 9, 2, 30), // Skipped in New York.
  'America/New_York',
  nonexistent: SmartNonexistentTime.shiftForward,
  ambiguous: SmartAmbiguousTime.earlier,
);
debugPrint('${result.value} ${result.kind}');
```

## Device timezone

Flutter has no built-in way to read the device's IANA name, and this package
adds no native code. If you know the name, for example from a plugin or a user
setting, pass it to `SmartTimezone.setLocal`.

## Widgets

```dart
SmartTimezonePicker(value: 'Asia/Phnom_Penh', onChanged: (zone) {})
```

Timezone rules change. New ones arrive with updates of the `timezone` package.
