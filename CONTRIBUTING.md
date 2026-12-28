# Contributing

## Set up

```bash
flutter pub get
cd example && flutter pub get
```

Use Flutter 3.47.5, the version CI uses. Golden images differ slightly between
Flutter versions.

## Before you open a pull request

```bash
dart format lib test example/lib example/test example/tool example/integration_test
flutter analyze
flutter test
(cd example && flutter analyze && flutter test)
```

- Add a test for new behaviour. For a bug, add one to `test/regression/` that
  fails without the fix.
- Document every public member.
- Take colours, spacing and motion from `SmartScopeData`, not from constants.
- Add both the English and the Khmer text for any new string.
- If a visual change is intended, update the golden images on macOS with
  `flutter test test/golden --update-goldens` and look at each changed image.

## Decisions to keep

- Move dates with calendar arithmetic, not `Duration(days: 1)`, which is wrong
  across daylight saving changes.
- Convert between zones by IANA name, not by fixed offset.
- Do not add public holiday data. Apps supply their own.
- Read the time with `clock.now()` so tests can control it.
