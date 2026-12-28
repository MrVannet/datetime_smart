# Testing

```bash
flutter test                         # unit, widget, regression, golden
flutter test --exclude-tags golden   # without images
flutter test --coverage
cd example && flutter test           # every screen, four window sizes
cd example && flutter test integration_test -d <device>
```

| Folder | Contents |
| --- | --- |
| `test/unit` | Dates, parsing, timezones, strings, controllers |
| `test/widget` | Interaction, plus every component in every style |
| `test/regression` | One test per fixed bug |
| `test/golden` | Reference images |
| `example/test` | Layout of the example app |
| `example/integration_test` | User journeys on a device |

## Goldens

The images were rendered on macOS with Flutter 3.47.5. Other systems and versions
draw text slightly differently, so CI compares them on macOS only. The comparison
ignores faint differences on the edges of text; the limits are in
`test/golden/tolerant_comparator.dart`. After an intended change:

```bash
flutter test test/golden --update-goldens
```

Look at every changed image before you commit it.

## Screenshots

The images in `screenshots/` are rendered from the real widgets:

```bash
cd example
flutter test tool/screenshots_test.dart --update-goldens            # example app
flutter test tool/component_screenshots_test.dart --update-goldens  # README gallery
```

## Test an app that uses this package

Widgets read the time from `package:clock`, so you can fix it:

```dart
import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';

void main() {
  withClock(Clock.fixed(DateTime(2025, 1, 15)), () {
    assert(DateTime(2025, 1, 15).isToday);
  });
}
```

Clocks animate forever, so use `pump(duration)` instead of `pumpAndSettle` when
one is on screen.
