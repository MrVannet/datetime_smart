# Range pickers

## SmartDateRangePicker

```dart
SmartDateRangePicker(
  value: SmartDateRange(DateTime(2025, 1, 6), DateTime(2025, 1, 10)),
  minDays: 2,
  maxDays: 14,
  presets: const [SmartQuickRange.thisWeek, SmartQuickRange.thisMonth],
  onChanged: (range) {},
)
```

The first tap sets the start and the second sets the end. `onChanged` reports
complete ranges only. A range cannot span a disabled day. Two months appear side
by side when there is room; set `allowTwoMonths: false` to prevent that.

## SmartDateRange

Both ends are included and the time of day is dropped.

```dart
final range = SmartDateRange(DateTime(2025, 1, 6), DateTime(2025, 1, 10));
range.dayCount; // 5
range.nights; // 4
range.contains(DateTime(2025, 1, 10, 23)); // true
range.days.toList();
```

## Bookings

```dart
SmartBookingDatePicker(
  minNights: 2,
  priceLabel: (night) => night.isWeekend ? r'$140' : r'$95',
  constraints: SmartDateConstraints(
    firstDate: DateTime.now(),
    disabledDates: [DateTime(2025, 6, 1)],
  ),
  onChanged: (stay) {},
)
```

Disabled dates are nights that cannot be booked. A stay may still end on one,
because the guest leaves that morning.

## Quick ranges

```dart
SmartQuickRangePicker(
  onChanged: (range) {},
  onPresetChanged: (preset) {},
)
```
