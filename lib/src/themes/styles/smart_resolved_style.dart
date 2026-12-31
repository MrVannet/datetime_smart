import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../smart_datetime_theme.dart';
import '../smart_datetime_tokens.dart';

/// Concrete colours, shapes and text styles for one [SmartDateTimeStyle].
///
/// Components read only this class, so a new style never needs widget code.
/// Custom builders can read it with `SmartScope.styleOf(context)`.
@immutable
class SmartResolvedStyle {
  const SmartResolvedStyle._({
    required this.style,
    required this.tokens,
    required this.isDark,
    required this.highContrast,
    required this.surface,
    required this.onSurface,
    required this.muted,
    required this.outline,
    required this.fill,
    required this.primary,
    required this.onPrimary,
    required this.error,
    required this.radius,
    required this.cellRadius,
    required this.shadows,
    required this.enableBlur,
    required this.baseText,
    this.surfaceGradient,
    this.selectionGradient,
    this.borderWidth = 1,
  });

  /// Resolves [style] for the brightness and settings of [context].
  factory SmartResolvedStyle.resolve(
    BuildContext context,
    SmartDateTimeTheme theme,
    SmartDateTimeStyle style,
  ) {
    final material = Theme.of(context);
    final t = theme.tokens;
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final effective = style == SmartDateTimeStyle.adaptive
        ? switch (material.platform) {
            TargetPlatform.iOS ||
            TargetPlatform.macOS => SmartDateTimeStyle.cupertino,
            _ => SmartDateTimeStyle.material3,
          }
        : style;
    final dark =
        effective == SmartDateTimeStyle.oled ||
        material.brightness == Brightness.dark;

    var primary = dark ? t.accent : t.primary;
    var surface = dark ? Color.lerp(t.dark, t.light, 0.06)! : Colors.white;
    var onSurface = dark ? t.light : t.dark;
    var radius = t.radius;
    var cellRadius = 999.0;
    var shadows = <BoxShadow>[
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: dark ? 0.4 : 0.08),
        blurRadius: 32,
        offset: const Offset(0, 12),
      ),
    ];
    Color? muted;
    Color? outline;
    Color? fill;
    Color? onPrimary;
    Gradient? surfaceGradient;
    Gradient? selectionGradient;

    switch (effective) {
      case SmartDateTimeStyle.adaptive || SmartDateTimeStyle.minimal:
        shadows = const [];
      case SmartDateTimeStyle.liquidGlass:
        // Without blur, near-opaque surfaces keep text readable.
        final opacity = contrast
            ? 0.96
            : theme.enableBlur
            ? (t.glassOpacity + (dark ? 0 : 0.1)).clamp(0.0, 1.0)
            : 0.94;
        final base = dark ? Color.lerp(t.dark, t.light, 0.08)! : Colors.white;
        surface = base.withValues(alpha: opacity);
        surfaceGradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(
              base,
              Colors.white,
              dark ? 0.14 : 0,
            )!.withValues(alpha: (opacity + 0.12).clamp(0.0, 1.0)),
            base.withValues(alpha: opacity),
            Color.lerp(base, primary, 0.12)!.withValues(alpha: opacity),
          ],
        );
        outline = Colors.white.withValues(alpha: dark ? 0.22 : 0.7);
        fill = onSurface.withValues(alpha: dark ? 0.12 : 0.07);
      case SmartDateTimeStyle.material3:
        cellRadius = 16;
        if (theme.useColorScheme) {
          final scheme = material.colorScheme;
          primary = scheme.primary;
          onPrimary = scheme.onPrimary;
          surface = scheme.surfaceContainerHigh;
          onSurface = scheme.onSurface;
          muted = scheme.onSurfaceVariant;
          outline = scheme.outlineVariant;
          fill = scheme.surfaceContainerHighest;
        }
        shadows = const [];
      case SmartDateTimeStyle.cupertino:
        surface = dark ? const Color(0xFF1C1C1E) : Colors.white;
        onSurface = dark ? Colors.white : Colors.black;
        muted = dark ? const Color(0xFFAEAEB2) : const Color(0xFF636366);
        fill = dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
        radius = t.radius * 0.6;
      case SmartDateTimeStyle.oled:
        surface = Colors.black;
        onSurface = Colors.white;
        outline = const Color(0xFF2A2A2A);
        fill = const Color(0xFF141414);
        shadows = const [];
      case SmartDateTimeStyle.soft:
        surface = dark ? const Color(0xFF1E2536) : const Color(0xFFE9EDF5);
        outline = Colors.transparent;
        shadows = [
          BoxShadow(
            color: dark ? const Color(0xFF10151F) : const Color(0xFFC3CBDC),
            blurRadius: 20,
            offset: const Offset(8, 8),
          ),
          BoxShadow(
            color: dark ? const Color(0xFF2A344B) : Colors.white,
            blurRadius: 20,
            offset: const Offset(-8, -8),
          ),
        ];
      case SmartDateTimeStyle.monochrome:
        primary = dark ? Colors.white : Colors.black;
        surface = dark ? const Color(0xFF121212) : Colors.white;
        onSurface = dark ? Colors.white : Colors.black;
        radius = t.radius * 0.5;
        cellRadius = 8;
        shadows = const [];
      case SmartDateTimeStyle.nordic:
        surface = dark ? const Color(0xFF2E3440) : const Color(0xFFECEFF4);
        onSurface = dark ? const Color(0xFFECEFF4) : const Color(0xFF2E3440);
        primary = dark ? const Color(0xFF88C0D0) : const Color(0xFF466892);
        cellRadius = 12;
      case SmartDateTimeStyle.gradient:
        final tint = dark ? 0.24 : 0.10;
        surfaceGradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(surface, primary, tint)!,
            surface,
            Color.lerp(surface, t.secondary, tint)!,
          ],
        );
        selectionGradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, Color.lerp(primary, t.secondary, 0.35)!],
        );
    }

    return SmartResolvedStyle._(
      style: effective,
      tokens: t,
      isDark: dark,
      highContrast: contrast,
      surface: surface,
      surfaceGradient: surfaceGradient,
      onSurface: onSurface,
      muted: contrast ? onSurface : muted ?? onSurface.withValues(alpha: 0.74),
      outline: contrast
          ? onSurface
          : outline ?? onSurface.withValues(alpha: 0.12),
      fill: fill ?? onSurface.withValues(alpha: 0.06),
      primary: primary,
      onPrimary: onPrimary ?? readableOn(primary),
      selectionGradient: contrast ? null : selectionGradient,
      error: material.colorScheme.error,
      radius: radius,
      cellRadius: cellRadius,
      shadows: shadows,
      borderWidth: contrast ? 2 : 1,
      enableBlur:
          effective == SmartDateTimeStyle.liquidGlass &&
          theme.enableBlur &&
          !contrast,
      baseText: (material.textTheme.bodyMedium ?? const TextStyle()).copyWith(
        color: onSurface,
        fontFamily: t.fontFamily,
        fontFamilyFallback: t.fontFamilyFallback,
        decoration: TextDecoration.none,
      ),
    );
  }

  /// Black or white, whichever contrasts more with [background].
  static Color readableOn(Color background) {
    final luminance = background.computeLuminance();
    final white = 1.05 / (luminance + 0.05);
    final black = (luminance + 0.05) / 0.05;
    return white >= black ? Colors.white : const Color(0xFF0B0F1A);
  }

  /// The concrete style; never [SmartDateTimeStyle.adaptive].
  final SmartDateTimeStyle style;

  /// Source tokens.
  final SmartDateTimeTokens tokens;

  /// Whether surfaces are dark.
  final bool isDark;

  /// Whether the platform requests high contrast.
  final bool highContrast;

  /// Surface colour; translucent for glass.
  final Color surface;

  /// Optional surface gradient, painted instead of [surface].
  final Gradient? surfaceGradient;

  /// Main text colour.
  final Color onSurface;

  /// Secondary text colour.
  final Color muted;

  /// Border colour.
  final Color outline;

  /// Fill of controls resting on the surface.
  final Color fill;

  /// Selection and action colour.
  final Color primary;

  /// Text on [primary].
  final Color onPrimary;

  /// Optional gradient for selection indicators.
  final Gradient? selectionGradient;

  /// Error colour.
  final Color error;

  /// Surface corner radius.
  final double radius;

  /// Day cell corner radius; large values give circles.
  final double cellRadius;

  /// Surface shadows.
  final List<BoxShadow> shadows;

  /// Width of borders.
  final double borderWidth;

  /// Whether surfaces blur their backdrop.
  final bool enableBlur;

  /// Base text style.
  final TextStyle baseText;

  /// Whether this is the glass style.
  bool get isGlass => style == SmartDateTimeStyle.liquidGlass;

  /// Radius of controls inside a surface.
  double get controlRadius => radius * 0.6;

  /// Tint behind range days and hovered items.
  Color get primaryTint => primary.withValues(alpha: isDark ? 0.24 : 0.14);

  /// Decoration of the selection indicator.
  BoxDecoration selection({double? radius}) => BoxDecoration(
    color: selectionGradient == null ? primary : null,
    gradient: selectionGradient,
    borderRadius: BorderRadius.circular(radius ?? cellRadius),
    border: isGlass
        ? Border.all(color: Colors.white.withValues(alpha: 0.35))
        : null,
    boxShadow: isGlass
        ? [
            BoxShadow(
              color: primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ]
        : null,
  );

  /// A text style of [size] based on the theme font.
  TextStyle text(double size, {FontWeight? weight, Color? color}) =>
      baseText.copyWith(fontSize: size, fontWeight: weight, color: color);

  /// Titles.
  TextStyle get title => text(17, weight: FontWeight.w700);

  /// Body text.
  TextStyle get body => text(15, weight: FontWeight.w500);

  /// Secondary text.
  TextStyle get caption => text(13, weight: FontWeight.w500, color: muted);
}
