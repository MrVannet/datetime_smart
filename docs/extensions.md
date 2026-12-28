# Extensions and utilities

## DateTime

```dart
final date = DateTime(2025, 1, 31, 14, 30);

// Properties
date.isToday;
date.isWeekend;
date.isLeapYear;
date.isoWeekNumber;
date.dayOfYear;
date.quarter;

// Boundaries
date.startOfDay;
date.endOfMonth;
date.startOfWeekFrom(DateTime.sunday);

// Arithmetic
date.addDays(1);
date.addMonths(1); // 28 February, 14:30
date.subtractYears(1);

// Comparison
date.isSameWeek(DateTime(2025, 1, 27));
date.isBetween(DateTime(2025), DateTime(2026));
date.calendarDaysUntil(DateTime(2025, 3));
```

Arithmetic uses calendar days, keeps the time of day across daylight saving
changes, and moves to the last valid day when a month is too short.

## Formatting

```dart
final date = DateTime(2025, 1, 15, 14, 30);
date.format('EEEE, dd MMMM yyyy'); // Wednesday, 15 January 2025
date.format('h:mm a'); // 2:30 PM
date.timeAgo(relativeTo: DateTime(2025, 1, 18, 14, 30)); // 3 days ago
```

Fields: `y M L d E c a H h K k m s S D Q`. Put literal text in single quotes.

## Parsing

```dart
SmartDateParser.tryParse('15/01/2025', 'dd/MM/yyyy');
SmartDateParser.tryParse('31/02/2025', 'dd/MM/yyyy'); // null
```

`parse` does the same but throws a `FormatException`. Input must match exactly,
and impossible dates are rejected.

## Validation

```dart
final validator = SmartDateValidator(
  isRequired: true,
  constraints: SmartDateConstraints(firstDate: DateTime(2025)),
  rules: [(date) => date.isWeekend ? 'Weekdays only' : null],
);
```

## Business days

```dart
final calendar = SmartBusinessCalendar(
  workingWeekdays: const {1, 2, 3, 4, 5},
  holidays: [DateTime(2025, 1, 1)],
);
calendar.addBusinessDays(DateTime(2024, 12, 31), 1); // 2 January 2025
```

No public holidays are included. Supply them from a source you trust.

## Timestamps

```dart
SmartTimestamp.fromUnix(1736899200, SmartTimestampUnit.seconds);
SmartTimestamp.parseIso8601('2025-01-15T00:00:00Z');
DateTime.now().unixMilliseconds;
DateTime.now().toIso8601Utc();
```

## Recurrence

```dart
final rule = SmartRecurrenceRule(
  frequency: SmartRecurrenceFrequency.monthly,
  count: 3,
  clampToMonthEnd: true,
);
rule.occurrences(DateTime(2025, 1, 31)).toList();
rule.toRRule();
```
