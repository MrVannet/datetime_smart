import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../painters/glass_highlight_painter.dart';
import 'smart_scope.dart';

/// The container behind components, drawn according to the current style.
///
/// Must be below a [SmartScope]. In the glass style it blurs its backdrop; a
/// surface nested in another one skips the second blur, which would cost a
/// render pass without being visible.
class SmartSurface extends StatelessWidget {
  /// Creates a surface.
  const SmartSurface({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.showShadow = true,
  });

  /// Content.
  final Widget child;

  /// Inner padding; 16 by default.
  final EdgeInsetsGeometry? padding;

  /// Corners; the style's radius by default.
  final BorderRadius? borderRadius;

  /// Whether to paint shadows.
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final radius = borderRadius ?? BorderRadius.circular(s.radius);
    final nested = _InsideGlass.of(context);

    Widget content = AnimatedContainer(
      duration: scope.animation.transition,
      curve: scope.animation.transitionCurve,
      padding: padding ?? EdgeInsets.all(s.tokens.spaceLg),
      decoration: BoxDecoration(
        color: s.surfaceGradient == null ? s.surface : null,
        gradient: s.surfaceGradient,
        borderRadius: radius,
        border: s.isGlass
            ? null
            : Border.all(color: s.outline, width: s.borderWidth),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );

    if (s.isGlass) {
      content = CustomPaint(
        foregroundPainter: GlassHighlightPainter(
          radius: radius.topLeft.x,
          color: s.outline,
          width: s.borderWidth,
        ),
        child: _GlassSheen(
          enabled: scope.animation.enabled && !nested,
          duration: scope.animation.transitionDuration * 4,
          color: Colors.white.withValues(alpha: s.isDark ? 0.10 : 0.35),
          child: content,
        ),
      );
      if (s.enableBlur && !nested) {
        content = BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: s.tokens.glassBlur,
            sigmaY: s.tokens.glassBlur,
          ),
          child: content,
        );
      }
      content = _InsideGlass(
        child: ClipRRect(borderRadius: radius, child: content),
      );
    }

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: _OuterShadow(
          radius: radius,
          shadows: showShadow && !nested ? s.shadows : const [],
          // Translucent surfaces must not show the shadow through themselves.
          clipInside: s.isGlass,
        ),
        child: content,
      ),
    );
  }
}

/// A floating Liquid Glass-inspired container for arbitrary content.
///
/// Works anywhere, with or without a [SmartScope]. This is drawn by Flutter
/// and does not use Apple's native material.
class SmartGlass extends StatelessWidget {
  /// Creates a glass container.
  const SmartGlass({super.key, required this.child, this.padding, this.radius});

  /// Content.
  final Widget child;

  /// Inner padding; 16 by default.
  final EdgeInsetsGeometry? padding;

  /// Corner radius; the theme's by default.
  final double? radius;

  @override
  Widget build(BuildContext context) => SmartScope(
    style: SmartDateTimeStyle.liquidGlass,
    child: SmartSurface(
      padding: padding,
      borderRadius: radius == null ? null : BorderRadius.circular(radius!),
      child: child,
    ),
  );
}

class _InsideGlass extends InheritedWidget {
  const _InsideGlass({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InsideGlass>() != null;

  @override
  bool updateShouldNotify(_InsideGlass old) => false;
}

/// One highlight that sweeps across when the surface appears. It runs once, so
/// an idle surface costs no frames.
class _GlassSheen extends StatelessWidget {
  const _GlassSheen({
    required this.enabled,
    required this.duration,
    required this.color,
    required this.child,
  });

  final bool enabled;
  final Duration duration;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (enabled)
          Positioned.fill(
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: duration,
                curve: Curves.easeInOut,
                builder: (context, t, sheet) => t >= 1
                    ? const SizedBox.shrink()
                    : ShaderMask(
                        shaderCallback: (rect) => LinearGradient(
                          begin: Alignment(-3 + 4 * t, -1),
                          end: Alignment(-1 + 4 * t, 1),
                          colors: const [
                            Color(0x00FFFFFF),
                            Color(0xFFFFFFFF),
                            Color(0x00FFFFFF),
                          ],
                        ).createShader(rect),
                        child: sheet,
                      ),
                child: ColoredBox(color: color),
              ),
            ),
          ),
      ],
    );
  }
}

class _OuterShadow extends Decoration {
  const _OuterShadow({
    required this.radius,
    required this.shadows,
    required this.clipInside,
  });

  final BorderRadius radius;
  final List<BoxShadow> shadows;
  final bool clipInside;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _OuterShadowPainter(this);

  @override
  bool operator ==(Object other) =>
      other is _OuterShadow &&
      other.radius == radius &&
      other.clipInside == clipInside &&
      _same(other.shadows, shadows);

  static bool _same(List<BoxShadow> a, List<BoxShadow> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(radius, clipInside, Object.hashAll(shadows));
}

class _OuterShadowPainter extends BoxPainter {
  _OuterShadowPainter(this.decoration);

  final _OuterShadow decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    if (decoration.shadows.isEmpty) return;
    final rect = offset & configuration.size!;
    final shape = decoration.radius.toRRect(rect);
    canvas.save();
    if (decoration.clipInside) {
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(80))
          ..addRRect(shape),
      );
    }
    for (final shadow in decoration.shadows) {
      canvas.drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }
}
