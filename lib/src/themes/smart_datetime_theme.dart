import 'package:material_ui/material_ui.dart';

import '../animations/smart_animation.dart';
import '../enums/smart_enums.dart';
import 'smart_datetime_tokens.dart';

/// App-wide defaults for DateTime Smart, installed as a [ThemeExtension]:
///
/// ```dart
/// ThemeData(
///   extensions: const [
///     SmartDateTimeTheme(style: SmartDateTimeStyle.liquidGlass),
///   ],
/// )
/// ```
///
/// Brightness comes from the surrounding [ThemeData], so light, dark and
/// system modes follow the app.
@immutable
class SmartDateTimeTheme extends ThemeExtension<SmartDateTimeTheme> {
  /// Creates a theme.
  const SmartDateTimeTheme({
    this.style = SmartDateTimeStyle.adaptive,
    this.tokens = const SmartDateTimeTokens(),
    this.animation = const SmartAnimation(),
    this.enableHaptics = true,
    this.enableBlur = true,
    this.useColorScheme = true,
    this.firstDayOfWeek,
    this.use24HourFormat,
  }) : assert(
         firstDayOfWeek == null || (firstDayOfWeek >= 1 && firstDayOfWeek <= 7),
       );

  /// Default design style.
  final SmartDateTimeStyle style;

  /// Colours, radius, spacing and typography.
  final SmartDateTimeTokens tokens;

  /// Motion settings.
  final SmartAnimation animation;

  /// Whether interactions give haptic feedback.
  final bool enableHaptics;

  /// Whether glass surfaces blur what is behind them.
  ///
  /// Turn this off on low-end devices; surfaces become nearly opaque instead.
  final bool enableBlur;

  /// Whether the Material 3 style takes its colours from the ambient
  /// [ColorScheme], including dynamic colour. When false it uses [tokens].
  final bool useColorScheme;

  /// First weekday, 1 (Monday) to 7 (Sunday); the locale's default when null.
  final int? firstDayOfWeek;

  /// Forces the 24-hour or 12-hour clock; the system setting when null.
  final bool? use24HourFormat;

  /// The theme for [context], or the defaults if none is installed.
  static SmartDateTimeTheme of(BuildContext context) =>
      Theme.of(context).extension<SmartDateTimeTheme>() ??
      const SmartDateTimeTheme();

  @override
  SmartDateTimeTheme copyWith({
    SmartDateTimeStyle? style,
    SmartDateTimeTokens? tokens,
    SmartAnimation? animation,
    bool? enableHaptics,
    bool? enableBlur,
    bool? useColorScheme,
    int? firstDayOfWeek,
    bool? use24HourFormat,
  }) => SmartDateTimeTheme(
    style: style ?? this.style,
    tokens: tokens ?? this.tokens,
    animation: animation ?? this.animation,
    enableHaptics: enableHaptics ?? this.enableHaptics,
    enableBlur: enableBlur ?? this.enableBlur,
    useColorScheme: useColorScheme ?? this.useColorScheme,
    firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
    use24HourFormat: use24HourFormat ?? this.use24HourFormat,
  );

  @override
  SmartDateTimeTheme lerp(SmartDateTimeTheme? other, double t) {
    if (other == null) return this;
    final nearest = t < 0.5 ? this : other;
    return SmartDateTimeTheme(
      style: nearest.style,
      tokens: SmartDateTimeTokens.lerp(tokens, other.tokens, t),
      animation: nearest.animation,
      enableHaptics: nearest.enableHaptics,
      enableBlur: nearest.enableBlur,
      useColorScheme: nearest.useColorScheme,
      firstDayOfWeek: nearest.firstDayOfWeek,
      use24HourFormat: nearest.use24HourFormat,
    );
  }
}
