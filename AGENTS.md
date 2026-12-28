# Notes for coding agents

`datetime_smart` is a Flutter package. The example app in `example/` is a
separate package with its own analysis options.

## Commands

| Task | Command |
| --- | --- |
| Analyze | `flutter analyze` (root and `example/`) |
| Format check | `dart format --output=none --set-exit-if-changed lib test example/lib example/test example/tool example/integration_test` |
| Tests | `flutter test` (root and `example/`) |
| Without goldens | `flutter test --exclude-tags golden` |
| Integration | `cd example && flutter test integration_test -d <device>` |
| Publish check | `flutter pub publish --dry-run` |

## Rules

- Never run `flutter pub publish` without `--dry-run` unless the owner asks for it.
- Do not add invented contact details, badges, coverage numbers or links.
- Do not describe the glass style as Apple's native material.
- Follow "Decisions to keep" in `CONTRIBUTING.md`.

## Where things are

See `docs/architecture.md`. In short: widgets extend `SmartPicker`, modals go
through `showSmartPicker`, and widgets read their look only from
`SmartScopeData.of(context)`.

Tests use the helpers in `test/helpers.dart`. `atTime` fixes the clock at
15 January 2025, 10:08:42.
