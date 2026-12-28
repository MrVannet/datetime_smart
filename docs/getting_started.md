# Getting started

## Install

```bash
flutter pub add datetime_smart
```

```dart
import 'package:datetime_smart/datetime_smart.dart';
```

This one import gives you all widgets, extensions and utilities.

## Two ways to use a picker

**Embedded.** Put the widget in your layout and listen to `onChanged`.

```dart
SmartDatePicker(
  value: DateTime.now(),
  onChanged: (date) {},
)
```

**Modal.** Call `show`. The user confirms or cancels, and cancelling gives null.

```dart
final time = await SmartTimePicker.show(context: context);
if (time != null) debugPrint('${time.hour}:${time.minute}');
```

## Shared parameters

All pickers accept these:

| Parameter | Purpose |
| --- | --- |
| `value`, `onChanged` | Current value and change callback |
| `controller` | A `ValueNotifier` to read and set the value from outside |
| `onConfirm`, `onCancel` | Show buttons under an embedded picker |
| `style`, `theme`, `locale` | Override the app settings for this widget |
| `enableAnimation`, `enableHaptics` | Turn motion or haptics off or on |
| `showSurface` | Draw the card behind the picker |

## Set defaults for the app

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [SmartDateTimeTheme(style: SmartDateTimeStyle.nordic)],
  ),
)
```

To override a part of the app, wrap it in `SmartScope`:

```dart
SmartScope(
  style: SmartDateTimeStyle.oled,
  child: SmartDatePicker(value: DateTime.now()),
)
```

## Next

- [Themes](themes.md)
- [Localization](localization.md)
- [Date picker](date_picker.md)
