# Date pickers

## SmartDatePicker

```dart
SmartDatePicker(
  value: DateTime.now(),
  showWeekNumbers: true,
  constraints: SmartDateConstraints(
    firstDate: DateTime(2025),
    lastDate: DateTime(2026, 12, 31),
    disabledDates: [DateTime(2025, 12, 25)],
    disabledWeekdays: const {DateTime.sunday},
    selectableDayPredicate: (day) => day.day != 13,
  ),
  onChanged: (date) {},
)
```

A day must pass every rule to be selectable. Tap the month title to choose a
month or year.

Use `SmartDatePicker.wheel` for Cupertino-style wheels:

```dart
SmartDatePicker.wheel(value: DateTime.now(), onChanged: (date) {})
```

## Modal

```dart
final date = await SmartDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
  presentation: SmartPresentation.bottomSheet,
);
```

| Presentation | Result |
| --- | --- |
| `adaptive` | Bottom sheet on compact widths, dialog otherwise |
| `bottomSheet`, `dialog`, `fullscreen` | As named |
| `popover` | Panel anchored to `context`; pass the button's context |
| `inline` | Form fields only: expands below the field |

## Custom days

`dayBuilder` replaces the content of a day. The selection, gestures and screen
reader labels stay.

```dart
SmartDatePicker(
  value: DateTime.now(),
  dayBuilder: (context, day) => Text(
    '${day.date.day}',
    style: TextStyle(fontWeight: day.isToday ? FontWeight.w900 : null),
  ),
)
```

## Related pickers

```dart
SmartMultiDatePicker(maxSelection: 5, onChanged: (dates) {})
```

```dart
SmartBirthdayPicker(value: DateTime(2000, 4, 14), minimumAge: 13)
```

```dart
SmartMonthPicker(value: DateTime.now(), onChanged: (month) {})
```

```dart
SmartYearPicker(value: 2025, onChanged: (year) {})
```

## Repeating dates

`SmartRecurrencePicker` builds a `SmartRecurrenceRule`.

```dart
SmartRecurrencePicker(
  onChanged: (rule) {
    debugPrint(rule.toRRule());
    debugPrint('${rule.occurrences(DateTime.now()).take(5).toList()}');
  },
)
```

A rule without a count or an end date never ends, so use `take`.
