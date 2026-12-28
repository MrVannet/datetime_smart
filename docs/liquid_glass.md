# Liquid Glass

`SmartDateTimeStyle.liquidGlass` draws translucent surfaces with a background
blur, a light edge and a soft highlight. It is an original Flutter rendering
inspired by translucent materials. It does not use, wrap or reproduce Apple's
native Liquid Glass renderer, and looks the same on every platform.

```dart
SmartDatePicker(
  value: DateTime.now(),
  style: SmartDateTimeStyle.liquidGlass,
)
```

Glass needs something behind it. On a plain background it looks like a light
card.

## Adjust it

```dart
const theme = SmartDateTimeTheme(
  style: SmartDateTimeStyle.liquidGlass,
  tokens: SmartDateTimeTokens(glassBlur: 16, glassOpacity: 0.7),
);
```

Higher opacity makes text easier to read over busy backgrounds.

## Performance

Blur is one of the more expensive effects in Flutter. The package blurs once per
surface: glass inside glass does not blur again. For slow devices, turn it off:

```dart
const theme = SmartDateTimeTheme(enableBlur: false);
```

Surfaces then become nearly opaque, so text stays readable. The same happens
when the system asks for high contrast.

No frame rates have been measured yet. Profile your own screens on the slowest
device you support.

## Your own content on glass

```dart
const SmartScope(
  style: SmartDateTimeStyle.liquidGlass,
  child: SmartGlass(
    padding: EdgeInsets.all(20),
    child: Text('On glass'),
  ),
)
```
