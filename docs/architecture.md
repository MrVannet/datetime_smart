# Architecture

```text
lib/
  datetime_smart.dart     Public API
  src/
    core/                 Calendar arithmetic
    constants/ enums/ models/
    extensions/ formatters/ utilities/
    timezone/ localization/
    controllers/          Calendar and timer state
    themes/               Theme, tokens, resolved styles
    animations/ painters/
    widgets/              One folder per component group
```

Lower layers do not depend on widgets, so dates can be tested without a UI.

## Main pieces

**`SmartPicker<T>`** is the base of all pickers. It owns the value, the optional
controller, the surface and the confirm and cancel buttons. A picker only
implements `buildPicker`.

**`SmartCalendar`** is the month grid behind every calendar picker. Selection
rules live in `SmartCalendarController`, so single, multiple and range selection
share one implementation.

**`showSmartPicker`** opens every modal. You can use it for your own pickers.

**`SmartScope`** combines widget parameters, the nearest scope and the theme into
`SmartScopeData`: style, strings, motion and haptics. Widgets read nothing else,
which is why each style works for each component.

**`SmartPickerField<T>`** is a `FormField` that shows a value and opens a picker.

## Choices

- **Own formatter and parser.** Both use the same tokenizer, so what is formatted
  can be parsed back, and parsing can be strict.
- **UTC for day counts.** Days between dates are counted in UTC, because local
  days can have 23 or 25 hours.
- **Deadline-based timers.** Remaining time is calculated from a target time, so a
  delayed frame causes no drift.
- **Page widths are rounded to 1/8 pixel.** A month pager can have thousands of
  pages, and Flutter requires their total width to be an exact multiple.

## Dependencies

| Package | Why |
| --- | --- |
| `clock` | Controllable time in tests |
| `material_ui`, `cupertino_ui` | Material and Cupertino widgets, themes and strings |
| `intl` | Month and weekday names of other languages |
| `timezone` | IANA database |
