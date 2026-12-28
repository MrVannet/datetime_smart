# Date-time picker

```dart
final value = await SmartDateTimePicker.show(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(1900),
  lastDate: DateTime(2100),
  minuteInterval: 5,
);
```

Date and time appear side by side when there is room, and as two tabs when
there is not.

- `firstDate` and `lastDate` include the time. If the first date is today at
  14:00, earlier times today cannot be chosen.
- The result keeps the kind of the initial value: UTC stays UTC, and a
  timezone-aware value stays in its zone.

To embed it:

```dart
SmartDateTimePicker(
  value: DateTime.now(),
  timeMode: SmartTimePickerMode.digital,
  onChanged: (value) {},
)
```

## Form field

```dart
SmartDateTimeField(
  options: const SmartFieldOptions(
    labelText: 'Reminder',
    presentation: SmartPresentation.popover,
  ),
  onSaved: (value) {},
)
```

`SmartFieldOptions` also sets the hint, helper text, icons, `readOnly`,
`showClearButton` and a full `InputDecoration`. The other fields are
`SmartDateField`, `SmartTimeField`, `SmartDateRangeField` and
`SmartDurationField`.
