# Animations

```dart
const theme = SmartDateTimeTheme(
  animation: SmartAnimation(
    transitionDuration: Duration(milliseconds: 220),
    selectionDuration: Duration(milliseconds: 500),
    transitionCurve: Curves.easeOutCubic,
    pressScale: 0.94,
    spring: SpringDescription(mass: 1, stiffness: 300, damping: 18),
  ),
);
```

| Setting | Affects |
| --- | --- |
| `pressScale`, `pressDuration` | Buttons and days while pressed |
| `transitionDuration`, `transitionCurve` | Month changes, fades, modals |
| `selectionDuration`, `spring` | Selection indicators |

Lower `damping` gives more bounce.

## Turn motion off

- For everything: `SmartDateTimeTheme(animation: SmartAnimation.none)`.
- For one widget: `enableAnimation: false`.
- The system's reduced motion setting is always respected.

Clocks and timers still update without motion. They change in steps. They also
stop ticking while hidden, for example under another route.

## Reusable pieces

```dart
const SmartEntrance(
  delay: Duration(milliseconds: 80),
  child: Text('Fades and slides in'),
)
```

```dart
const SmartAnimatedDigits('1024')
```

```dart
const SmartSharedAxisSwitcher(
  axis: SmartSharedAxis.horizontal,
  child: Text('January', key: ValueKey(1)),
)
```
