import 'package:flutter/widgets.dart';

import '../widgets/common/smart_scope.dart';
import 'smart_animation.dart';

/// Direction of a [SmartSharedAxisSwitcher].
enum SmartSharedAxis {
  /// Slides sideways; follows the text direction.
  horizontal,

  /// Slides vertically.
  vertical,

  /// Scales in and out.
  scaled,
}

/// Fades between children while moving them along a shared axis.
///
/// Give each child a distinct [Widget.key].
class SmartSharedAxisSwitcher extends StatelessWidget {
  /// Creates a switcher.
  const SmartSharedAxisSwitcher({
    super.key,
    required this.child,
    this.axis = SmartSharedAxis.horizontal,
    this.reverse = false,
    this.animation,
  });

  /// Current child.
  final Widget child;

  /// Axis of movement.
  final SmartSharedAxis axis;

  /// Moves the other way, for backwards navigation.
  final bool reverse;

  /// Motion settings; inherited when null.
  final SmartAnimation? animation;

  @override
  Widget build(BuildContext context) {
    final motion = (animation ?? SmartScope.animationOf(context)).resolve(
      context,
    );
    if (!motion.enabled) return child;
    return AnimatedSwitcher(
      duration: motion.transition,
      switchInCurve: motion.transitionCurve,
      switchOutCurve: motion.transitionCurve.flipped,
      transitionBuilder: (child, progress) {
        final incoming = child.key == this.child.key;
        final faded = FadeTransition(opacity: progress, child: child);
        if (axis == SmartSharedAxis.scaled) {
          return ScaleTransition(
            scale: Tween<double>(
              begin: incoming != reverse ? 0.92 : 1.06,
              end: 1,
            ).animate(progress),
            child: faded,
          );
        }
        final from = incoming != reverse ? 0.12 : -0.12;
        return SlideTransition(
          position: Tween<Offset>(
            begin: axis == SmartSharedAxis.horizontal
                ? Offset(from, 0)
                : Offset(0, from),
            end: Offset.zero,
          ).animate(progress),
          textDirection: Directionality.of(context),
          child: faded,
        );
      },
      child: child,
    );
  }
}

/// Plays a one-off fade, slide and scale when first shown.
class SmartEntrance extends StatelessWidget {
  /// Creates an entrance effect.
  const SmartEntrance({
    super.key,
    required this.child,
    this.offset = const Offset(0, 16),
    this.scale = 0.98,
    this.delay = Duration.zero,
    this.animation,
  });

  /// The content.
  final Widget child;

  /// Starting offset in logical pixels.
  final Offset offset;

  /// Starting scale.
  final double scale;

  /// Wait before starting, for staggered lists.
  final Duration delay;

  /// Motion settings; inherited when null.
  final SmartAnimation? animation;

  @override
  Widget build(BuildContext context) {
    final motion = (animation ?? SmartScope.animationOf(context)).resolve(
      context,
    );
    if (!motion.enabled) return child;
    final total = delay + motion.selectionDuration;
    final start = delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, t, child) {
        final local = ((t - start) / (1 - start)).clamp(0.0, 1.0);
        final sprung = motion.springCurve.transform(local);
        return Opacity(
          opacity: Curves.easeOut.transform(local),
          child: Transform.translate(
            offset: offset * (1 - sprung),
            child: Transform.scale(
              scale: scale + (1 - scale) * sprung,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Text whose characters roll individually when they change.
class SmartAnimatedDigits extends StatelessWidget {
  /// Creates animated text.
  const SmartAnimatedDigits(
    this.text, {
    super.key,
    this.style,
    this.semanticsLabel,
  });

  /// Text to show, usually digits and separators.
  final String text;

  /// Text style.
  final TextStyle? style;

  /// Screen reader text; defaults to [text].
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final motion = SmartScope.animationOf(context).resolve(context);
    final textStyle = DefaultTextStyle.of(context).style
        .merge(style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final Widget content;
    if (!motion.enabled) {
      content = Text(text, style: textStyle, textDirection: TextDirection.ltr);
    } else {
      final characters = text.characters.toList();
      content = Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          for (final (i, character) in characters.indexed)
            ClipRect(
              // Index from the end keeps columns stable as text grows.
              key: ValueKey(characters.length - i),
              child: AnimatedSwitcher(
                duration: motion.transition,
                switchInCurve: motion.transitionCurve,
                switchOutCurve: motion.transitionCurve.flipped,
                transitionBuilder: (child, progress) => SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(
                      0,
                      child.key == ValueKey(character) ? 0.6 : -0.6,
                    ),
                    end: Offset.zero,
                  ).animate(progress),
                  child: FadeTransition(opacity: progress, child: child),
                ),
                child: Text(
                  character,
                  key: ValueKey(character),
                  style: textStyle,
                ),
              ),
            ),
        ],
      );
    }
    return Semantics(
      label: semanticsLabel ?? text,
      excludeSemantics: true,
      child: FittedBox(fit: BoxFit.scaleDown, child: content),
    );
  }
}
