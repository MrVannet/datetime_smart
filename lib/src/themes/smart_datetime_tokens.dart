import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Raw design values from which every style is derived.
@immutable
class SmartDateTimeTokens {
  /// Creates tokens; omitted values use the package defaults.
  const SmartDateTimeTokens({
    this.primary = const Color(0xFF4F46E5),
    this.secondary = const Color(0xFF38BDF8),
    this.dark = const Color(0xFF0F172A),
    this.light = const Color(0xFFF8FAFC),
    this.accent = const Color(0xFF818CF8),
    this.radius = 24,
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 12,
    this.spaceLg = 16,
    this.spaceXl = 24,
    this.spaceXxl = 32,
    this.fontFamily,
    this.fontFamilyFallback,
    this.glassBlur = 24,
    this.glassOpacity = 0.55,
  });

  /// Main colour in light mode.
  final Color primary;

  /// Second gradient colour.
  final Color secondary;

  /// Dark surface, and text on light surfaces.
  final Color dark;

  /// Light surface, and text on dark surfaces.
  final Color light;

  /// Main colour in dark mode.
  final Color accent;

  /// Corner radius of surfaces. Smaller parts scale from it.
  final double radius;

  /// 4 by default.
  final double spaceXs;

  /// 8 by default.
  final double spaceSm;

  /// 12 by default.
  final double spaceMd;

  /// 16 by default.
  final double spaceLg;

  /// 24 by default.
  final double spaceXl;

  /// 32 by default.
  final double spaceXxl;

  /// Font family; inherited when null.
  final String? fontFamily;

  /// Fallback families, for example a Khmer font.
  final List<String>? fontFamilyFallback;

  /// Blur sigma of glass surfaces.
  final double glassBlur;

  /// Base opacity of glass surfaces, from 0 to 1.
  final double glassOpacity;

  /// Returns a copy with the given fields replaced.
  SmartDateTimeTokens copyWith({
    Color? primary,
    Color? secondary,
    Color? dark,
    Color? light,
    Color? accent,
    double? radius,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? spaceXxl,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    double? glassBlur,
    double? glassOpacity,
  }) => SmartDateTimeTokens(
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    dark: dark ?? this.dark,
    light: light ?? this.light,
    accent: accent ?? this.accent,
    radius: radius ?? this.radius,
    spaceXs: spaceXs ?? this.spaceXs,
    spaceSm: spaceSm ?? this.spaceSm,
    spaceMd: spaceMd ?? this.spaceMd,
    spaceLg: spaceLg ?? this.spaceLg,
    spaceXl: spaceXl ?? this.spaceXl,
    spaceXxl: spaceXxl ?? this.spaceXxl,
    fontFamily: fontFamily ?? this.fontFamily,
    fontFamilyFallback: fontFamilyFallback ?? this.fontFamilyFallback,
    glassBlur: glassBlur ?? this.glassBlur,
    glassOpacity: glassOpacity ?? this.glassOpacity,
  );

  /// Interpolates between two sets of tokens.
  static SmartDateTimeTokens lerp(
    SmartDateTimeTokens a,
    SmartDateTimeTokens b,
    double t,
  ) {
    double number(double x, double y) => lerpDouble(x, y, t)!;
    Color color(Color x, Color y) => Color.lerp(x, y, t)!;
    return SmartDateTimeTokens(
      primary: color(a.primary, b.primary),
      secondary: color(a.secondary, b.secondary),
      dark: color(a.dark, b.dark),
      light: color(a.light, b.light),
      accent: color(a.accent, b.accent),
      radius: number(a.radius, b.radius),
      spaceXs: number(a.spaceXs, b.spaceXs),
      spaceSm: number(a.spaceSm, b.spaceSm),
      spaceMd: number(a.spaceMd, b.spaceMd),
      spaceLg: number(a.spaceLg, b.spaceLg),
      spaceXl: number(a.spaceXl, b.spaceXl),
      spaceXxl: number(a.spaceXxl, b.spaceXxl),
      fontFamily: t < 0.5 ? a.fontFamily : b.fontFamily,
      fontFamilyFallback: t < 0.5 ? a.fontFamilyFallback : b.fontFamilyFallback,
      glassBlur: number(a.glassBlur, b.glassBlur),
      glassOpacity: number(a.glassOpacity, b.glassOpacity),
    );
  }
}
