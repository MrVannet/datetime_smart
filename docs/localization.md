# Localization

English and Khmer are complete. Widgets follow the app's locale.

```dart
MaterialApp(
  locale: const Locale('km'),
  supportedLocales: const [Locale('en'), Locale('km')],
  localizationsDelegates: const [
    SmartDateTimeLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
)
```

For one widget:

```dart
SmartDatePicker(value: DateTime.now(), locale: const Locale('km'))
```

## Khmer digits

Digits are 0–9 by default. For ០–៩:

```dart
const delegate = SmartDateTimeLocalizationsDelegate(nativeDigits: true);
```

```dart
DateTime(2025, 1, 15).format('dd MMMM yyyy', locale: 'km', nativeDigits: true);
```

## Khmer font

The package does not bundle fonts. If a platform has no Khmer font, add one to
your app and name it as a fallback:

```dart
const tokens = SmartDateTimeTokens(fontFamilyFallback: ['NotoSansKhmer']);
```

## Another language

Languages known to `package:intl` get month and weekday names, with English
labels. To translate the labels too, extend `SmartDateTimeLocalizationsEn`,
override what you need, and register it before `runApp`:

```dart
import 'package:datetime_smart/datetime_smart.dart';

class FrenchStrings extends SmartDateTimeLocalizationsEn {
  const FrenchStrings();

  @override
  String get localeName => 'fr';

  @override
  String get confirm => 'Confirmer';

  @override
  String get cancel => 'Annuler';
}

void registerFrench() => SmartDateTimeLocalizations.register(
  'fr',
  ({required nativeDigits}) => const FrenchStrings(),
);
```

Extending the English class also keeps its month names until you override them.
