# DateTime Smart

**Smarter time. Beautiful design.**

Date, time and calendar widgets for Flutter, with ten visual styles, English
and Khmer, IANA timezones and calendar-safe date utilities.

![Home screen of the example app](https://raw.githubusercontent.com/MrVannet/datetime_smart/main/screenshots/home.png)

| Time picker | Range picker | Khmer | OLED |
| --- | --- | --- | --- |
| ![Time picker](https://raw.githubusercontent.com/MrVannet/datetime_smart/main/screenshots/phone_time_picker.png) | ![Range picker](https://raw.githubusercontent.com/MrVannet/datetime_smart/main/screenshots/phone_range.png) | ![Khmer calendars](https://raw.githubusercontent.com/MrVannet/datetime_smart/main/screenshots/phone_khmer.png) | ![OLED countdowns](https://raw.githubusercontent.com/MrVannet/datetime_smart/main/screenshots/phone_countdown.png) |

## Features

- **Pickers**: date, time, date-time, range, booking, multi-date, birthday,
  month, year, duration, time slot, timezone and recurrence.
- **Calendars**: month, week, year, horizontal strip, heatmap and agenda.
- **Clocks and timers**: digital, analog and world clocks, circular and flip
  countdowns, stopwatch, Pomodoro.
- **Form fields** with validation, saving, reset and keyboard support.
- **Ten styles**: adaptive, minimal, Liquid Glass, Material 3, Cupertino, OLED,
  soft, monochrome, nordic and gradient. All follow light and dark mode,
  except OLED, which is always dark.
- **Presentation**: bottom sheet, dialog, popover, full screen or inline.
- **Utilities**: formatting, strict parsing, month-safe arithmetic, business
  days, Unix and ISO 8601 timestamps, recurrence rules.
- **Accessibility**: screen reader labels, keyboard navigation, large text,
  high contrast, reduced motion, right-to-left layout.

## Install

```bash
flutter pub add datetime_smart
```

Requires Flutter 3.47 or later.

## Quick start

```dart
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/material.dart';

void main() => runApp(
  MaterialApp(
    theme: ThemeData(
      extensions: const [
        SmartDateTimeTheme(style: SmartDateTimeStyle.liquidGlass),
      ],
    ),
    home: Scaffold(
      body: Center(
        child: SmartDatePicker(
          value: DateTime.now(),
          onChanged: (date) => debugPrint('$date'),
        ),
      ),
    ),
  ),
);
```

No setup is required. Without a theme the pickers use the `adaptive` style:
Cupertino on iOS and macOS, Material 3 elsewhere.

## Usage

### Ask for a value

Every picker has a `show` method. It returns null if the user cancels.

```dart
final date = await SmartDateTimePicker.show(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(1900),
  lastDate: DateTime(2100),
  style: SmartDateTimeStyle.liquidGlass,
  presentation: SmartPresentation.bottomSheet,
);
```

### Embed a picker

```dart
SmartDateRangePicker(
  presets: const [SmartQuickRange.thisWeek, SmartQuickRange.thisMonth],
  minDays: 2,
  constraints: SmartDateConstraints(
    firstDate: DateTime.now(),
    disabledWeekdays: const {DateTime.sunday},
  ),
  onChanged: (range) => debugPrint('${range.dayCount} days'),
)
```

### Use a form field

```dart
SmartDateField(
  options: const SmartFieldOptions(labelText: 'Due date'),
  validator: SmartDateField.validatorOf(
    context,
    const SmartDateValidator(isRequired: true),
  ),
  onSaved: (date) {},
)
```

### Work with dates

```dart
final date = DateTime(2025, 1, 31);

date.addMonths(1); // 28 February 2025
date.endOfMonth;
date.isoWeekNumber;
date.format('EEEE, dd MMMM yyyy', locale: 'km');
date.timeAgo();
date.inTimezone('Asia/Phnom_Penh');

SmartDateParser.tryParse('31/02/2025', 'dd/MM/yyyy'); // null
SmartBusinessCalendar().addBusinessDays(date, 5);
```

## Components

| Group | Widgets |
| --- | --- |
| Date | `SmartDatePicker`, `SmartDatePicker.wheel`, `SmartMultiDatePicker`, `SmartBirthdayPicker`, `SmartMonthPicker`, `SmartYearPicker` |
| Time | `SmartTimePicker` (analog, digital, wheel), `SmartTimeSlotPicker`, `SmartDurationPicker` |
| Date and time | `SmartDateTimePicker` |
| Range | `SmartDateRangePicker`, `SmartBookingDatePicker`, `SmartQuickRangePicker` |
| Calendar | `SmartMonthCalendar`, `SmartWeekCalendar`, `SmartHorizontalCalendar`, `SmartYearCalendar`, `SmartHeatmapCalendar`, `SmartAgendaTimeline` |
| Clock | `SmartClock.digital`, `SmartClock.analog`, `SmartWorldClock` |
| Timer | `SmartCountdown.circular`, `SmartCountdown.flip`, `SmartStopwatch`, `SmartPomodoroTimer` |
| Other | `SmartTimezonePicker`, `SmartRecurrencePicker` |
| Form | `SmartDateField`, `SmartTimeField`, `SmartDateTimeField`, `SmartDateRangeField`, `SmartDurationField` |

## Theme, glass and motion

```dart
const theme = SmartDateTimeTheme(
  style: SmartDateTimeStyle.liquidGlass,
  tokens: SmartDateTimeTokens(
    primary: Color(0xFF0F766E),
    radius: 20,
    glassBlur: 18,
  ),
  animation: SmartAnimation(
    transitionDuration: Duration(milliseconds: 200),
  ),
  enableHaptics: false,
);
```

Add it to `ThemeData.extensions`, or pass it to one widget with `theme:`.
Liquid Glass is an original Flutter rendering of translucent materials. It does
not use Apple's native material.

## Localization

English and Khmer are built in. Add the delegate next to Flutter's own:

```dart
MaterialApp(
  supportedLocales: SmartDateTimeLocalizations.supportedLocales,
  localizationsDelegates: const [
    SmartDateTimeLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
)
```

`GlobalMaterialLocalizations` comes from `flutter_localizations`.

## Platforms

The package is plain Dart and Flutter, with no native code. It targets Android,
iOS, web, macOS, Windows and Linux. What has been built and tested so far is
listed in [docs/validation_report.md](https://github.com/MrVannet/datetime_smart/blob/main/docs/validation_report.md).

## Documentation

| Topic | Guide |
| --- | --- |
| Start | [Getting started](https://github.com/MrVannet/datetime_smart/blob/main/docs/getting_started.md) |
| Pickers | [Date](https://github.com/MrVannet/datetime_smart/blob/main/docs/date_picker.md), [time](https://github.com/MrVannet/datetime_smart/blob/main/docs/time_picker.md), [date-time](https://github.com/MrVannet/datetime_smart/blob/main/docs/datetime_picker.md), [range](https://github.com/MrVannet/datetime_smart/blob/main/docs/range_picker.md) |
| Calendars and clocks | [Calendar](https://github.com/MrVannet/datetime_smart/blob/main/docs/calendar.md) |
| Look and feel | [Themes](https://github.com/MrVannet/datetime_smart/blob/main/docs/themes.md), [Liquid Glass](https://github.com/MrVannet/datetime_smart/blob/main/docs/liquid_glass.md), [animations](https://github.com/MrVannet/datetime_smart/blob/main/docs/animations.md) |
| Data | [Extensions](https://github.com/MrVannet/datetime_smart/blob/main/docs/extensions.md), [timezone](https://github.com/MrVannet/datetime_smart/blob/main/docs/timezone.md), [localization](https://github.com/MrVannet/datetime_smart/blob/main/docs/localization.md) |
| Project | [Architecture](https://github.com/MrVannet/datetime_smart/blob/main/docs/architecture.md), [accessibility](https://github.com/MrVannet/datetime_smart/blob/main/docs/accessibility.md), [testing](https://github.com/MrVannet/datetime_smart/blob/main/docs/testing.md), [publishing](https://github.com/MrVannet/datetime_smart/blob/main/docs/publishing.md) |

Every public class and member has API documentation.

## Troubleshooting

**Khmer text shows boxes.** The device or browser has no Khmer font. Bundle one,
such as Noto Sans Khmer, and set
`SmartDateTimeTokens(fontFamilyFallback: ['NotoSansKhmer'])`. The package does
not bundle fonts.

**Glass looks solid.** Blur is off when `enableBlur` is false or high contrast is
on. Glass also needs something behind it to blur.

**A popover opens in the wrong place.** Pass the `BuildContext` of the button that
opens it, for example with a `Builder`.

**A month grid has no width.** Pickers need a bounded width. Inside a `Row`, wrap
them in `Expanded` or a `SizedBox`.

## Contributing

See [CONTRIBUTING.md](https://github.com/MrVannet/datetime_smart/blob/main/CONTRIBUTING.md).

## License

MIT. See [LICENSE](https://github.com/MrVannet/datetime_smart/blob/main/LICENSE).

Author: Vannet
