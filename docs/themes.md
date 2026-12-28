# Themes

`SmartDateTimeTheme` is a `ThemeExtension`. Different light and dark themes
animate like any other Material theme.

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [
      SmartDateTimeTheme(
        style: SmartDateTimeStyle.gradient,
        tokens: SmartDateTimeTokens(
          primary: Color(0xFFBE185D),
          secondary: Color(0xFFFB7185),
          radius: 18,
          fontFamily: 'Inter',
        ),
        firstDayOfWeek: DateTime.sunday,
        use24HourFormat: true,
      ),
    ],
  ),
)
```

## Styles

| Style | Look |
| --- | --- |
| `adaptive` | Cupertino on iOS and macOS, Material 3 elsewhere |
| `minimal` | Flat, thin outlines |
| `liquidGlass` | Translucent and blurred, see [Liquid Glass](liquid_glass.md) |
| `material3` | Material 3 Expressive-inspired shapes |
| `cupertino` | iOS-inspired grouped surfaces |
| `oled` | Pure black, always dark |
| `soft` | Raised, neumorphic-like |
| `monochrome` | Greyscale |
| `nordic` | Cool blue-grey |
| `gradient` | Gradient surfaces and selection |

`material3` uses your `ColorScheme`, including dynamic colour. Set
`useColorScheme: false` to use the tokens.

## Tokens

| Token | Default |
| --- | --- |
| `primary` | `#4F46E5` |
| `secondary` | `#38BDF8` |
| `dark` | `#0F172A` |
| `light` | `#F8FAFC` |
| `accent` | `#818CF8` |
| `radius` | 24 |
| `spaceXs` to `spaceXxl` | 4, 8, 12, 16, 24, 32 |
| `glassBlur`, `glassOpacity` | 24, 0.55 |

## Precedence

A widget's own `style`, `theme` or `locale` wins, then the nearest `SmartScope`,
then the `ThemeData` extension, then the defaults.

## Your own widgets in the same look

```dart
SmartScope(
  child: Builder(
    builder: (context) {
      final style = SmartScopeData.of(context).style;
      return SmartSurface(
        child: Text('Next meeting', style: style.title),
      );
    },
  ),
)
```
