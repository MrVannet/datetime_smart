# DateTime Smart

**Smarter time. Beautiful design.**

Date, time and calendar widgets for Flutter, with ten visual styles, English
and Khmer, IANA timezones and calendar-safe date utilities.

![Home screen of the example app](screenshots/home.png)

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

## Gallery

Every image is rendered from the real widgets.

### Styles

The same `SmartDatePicker` in each style.
`adaptive` picks Cupertino or Material 3 for the platform.

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/date_liquid_glass.png" width="250" alt="Liquid Glass"><br>Liquid Glass | <img src="screenshots/components/date_glass_dark.png" width="250" alt="Liquid Glass, dark"><br>Liquid Glass, dark | <img src="screenshots/components/date_material3.png" width="250" alt="Material 3"><br>Material 3 |
| <img src="screenshots/components/date_cupertino.png" width="250" alt="Cupertino"><br>Cupertino | <img src="screenshots/components/date_minimal.png" width="250" alt="Minimal"><br>Minimal | <img src="screenshots/components/date_gradient.png" width="250" alt="Gradient"><br>Gradient |
| <img src="screenshots/components/date_oled.png" width="250" alt="OLED"><br>OLED | <img src="screenshots/components/date_soft.png" width="250" alt="Soft"><br>Soft | <img src="screenshots/components/date_nordic.png" width="250" alt="Nordic"><br>Nordic |
| <img src="screenshots/components/date_monochrome.png" width="250" alt="Monochrome"><br>Monochrome | <img src="screenshots/components/date_khmer.png" width="250" alt="Khmer"><br>Khmer |  |

### Date pickers

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/date_wheel.png" width="250" alt="SmartDatePicker.wheel"><br>`SmartDatePicker.wheel` | <img src="screenshots/components/multi_date.png" width="250" alt="SmartMultiDatePicker"><br>`SmartMultiDatePicker` | <img src="screenshots/components/birthday.png" width="250" alt="SmartBirthdayPicker"><br>`SmartBirthdayPicker` |
| <img src="screenshots/components/month_picker.png" width="250" alt="SmartMonthPicker"><br>`SmartMonthPicker` | <img src="screenshots/components/year_picker.png" width="250" alt="SmartYearPicker"><br>`SmartYearPicker` | <img src="screenshots/components/recurrence.png" width="250" alt="SmartRecurrencePicker"><br>`SmartRecurrencePicker` |

### Time pickers

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/time_analog.png" width="250" alt="SmartTimePicker, analog"><br>`SmartTimePicker`, analog | <img src="screenshots/components/time_digital.png" width="250" alt="SmartTimePicker, digital"><br>`SmartTimePicker`, digital | <img src="screenshots/components/time_wheel.png" width="250" alt="SmartTimePicker, wheel"><br>`SmartTimePicker`, wheel |
| <img src="screenshots/components/time_glass.png" width="250" alt="SmartTimePicker, 24-hour glass"><br>`SmartTimePicker`, 24-hour glass | <img src="screenshots/components/time_slots.png" width="250" alt="SmartTimeSlotPicker"><br>`SmartTimeSlotPicker` | <img src="screenshots/components/duration.png" width="250" alt="SmartDurationPicker"><br>`SmartDurationPicker` |

### Date and time

<img src="screenshots/components/date_time.png" width="760" alt="SmartDateTimePicker">

`SmartDateTimePicker` shows both parts side by side when there is room, and as
tabs on a phone.

### Ranges

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/date_range.png" width="250" alt="SmartDateRangePicker"><br>`SmartDateRangePicker` | <img src="screenshots/components/booking.png" width="250" alt="SmartBookingDatePicker"><br>`SmartBookingDatePicker` | <img src="screenshots/components/quick_range.png" width="250" alt="SmartQuickRangePicker"><br>`SmartQuickRangePicker` |

### Calendars

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/calendar_month.png" width="250" alt="SmartMonthCalendar"><br>`SmartMonthCalendar` | <img src="screenshots/components/calendar_year.png" width="250" alt="SmartYearCalendar"><br>`SmartYearCalendar` | <img src="screenshots/components/agenda.png" width="250" alt="SmartAgendaTimeline"><br>`SmartAgendaTimeline` |
| <img src="screenshots/components/calendar_week.png" width="250" alt="SmartWeekCalendar"><br>`SmartWeekCalendar` | <img src="screenshots/components/calendar_horizontal.png" width="250" alt="SmartHorizontalCalendar"><br>`SmartHorizontalCalendar` | <img src="screenshots/components/calendar_heatmap.png" width="250" alt="SmartHeatmapCalendar"><br>`SmartHeatmapCalendar` |

### Clocks and timers

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/clock_analog.png" width="250" alt="SmartClock.analog"><br>`SmartClock.analog` | <img src="screenshots/components/clock_digital.png" width="250" alt="SmartClock.digital"><br>`SmartClock.digital` | <img src="screenshots/components/world_clock.png" width="250" alt="SmartWorldClock"><br>`SmartWorldClock` |
| <img src="screenshots/components/countdown_circular.png" width="250" alt="SmartCountdown.circular"><br>`SmartCountdown.circular` | <img src="screenshots/components/countdown_flip.png" width="250" alt="SmartCountdown.flip"><br>`SmartCountdown.flip` | <img src="screenshots/components/stopwatch.png" width="250" alt="SmartStopwatch"><br>`SmartStopwatch` |
| <img src="screenshots/components/pomodoro.png" width="250" alt="SmartPomodoroTimer"><br>`SmartPomodoroTimer` | <img src="screenshots/components/timezone.png" width="250" alt="SmartTimezonePicker"><br>`SmartTimezonePicker` |  |

### Form fields and popups

| | | |
| :---: | :---: | :---: |
| <img src="screenshots/components/form_fields.png" width="250" alt="Form fields"><br>Form fields | <img src="screenshots/components/show_bottomSheet.png" width="250" alt="Bottom sheet"><br>Bottom sheet | <img src="screenshots/components/show_dialog.png" width="250" alt="Dialog"><br>Dialog |
| <img src="screenshots/components/show_popover.png" width="250" alt="Popover"><br>Popover | <img src="screenshots/components/show_fullscreen.png" width="250" alt="Full screen"><br>Full screen |  |

## Install

```bash
flutter pub add datetime_smart material_ui
```

Requires Flutter 3.47 or later. Colors and themes come from
[`material_ui`](https://pub.dev/packages/material_ui), the Material library of Flutter
since version 3.50. If your app still imports `package:flutter/material.dart`, migrate
it with `dart fix --apply --code=migrate_design_widgets`.

## Quick start

```dart
import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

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

`GlobalMaterialLocalizations` comes from `material_ui`.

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
