# Time pickers

## SmartTimePicker

```dart
SmartTimePicker(
  value: const TimeOfDay(hour: 9, minute: 30),
  mode: SmartTimePickerMode.analog,
  minuteInterval: 5,
  minTime: const TimeOfDay(hour: 8, minute: 0),
  maxTime: const TimeOfDay(hour: 18, minute: 0),
  onChanged: (time) {},
)
```

| Mode | Input |
| --- | --- |
| `analog` | Clock dial: hour first, then minute |
| `digital` | Large digits with up and down buttons |
| `wheel` | Scrolling wheels |

A time outside the limits moves to the nearest limit. `use24HourFormat`
overrides the theme, which overrides the system setting.

## Time slots

```dart
SmartTimeSlotPicker(
  slots: SmartTimeSlot.generate(
    start: const TimeOfDay(hour: 9, minute: 0),
    end: const TimeOfDay(hour: 12, minute: 0),
    isAvailable: (time) => time.hour != 10,
  ),
  onChanged: (slot) {},
)
```

## Duration

```dart
SmartDurationPicker(
  value: const Duration(minutes: 45),
  presets: const [Duration(minutes: 15), Duration(minutes: 45)],
  onChanged: (duration) {},
)
```
