import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Motion settings shared by every component.
///
/// Set them globally with `SmartDateTimeTheme.animation`. When the platform
/// asks for reduced motion, all durations become zero.
@immutable
class SmartAnimation {
  /// Creates motion settings.
  const SmartAnimation({
    this.enabled = true,
    this.pressScale = 0.96,
    this.pressDuration = const Duration(milliseconds: 150),
    this.transitionDuration = const Duration(milliseconds: 280),
    this.selectionDuration = const Duration(milliseconds: 420),
    this.transitionCurve = Curves.easeOutCubic,
    this.spring = const SpringDescription(mass: 1, stiffness: 380, damping: 26),
  });

  /// No motion at all.
  static const SmartAnimation none = SmartAnimation(enabled: false);

  /// Whether motion is on.
  final bool enabled;

  /// Scale of a pressed control.
  final double pressScale;

  /// Duration of the press effect.
  final Duration pressDuration;

  /// Duration of navigation, fades and other standard transitions.
  final Duration transitionDuration;

  /// Duration of the spring used for selection indicators.
  final Duration selectionDuration;

  /// Curve of standard transitions.
  final Curve transitionCurve;

  /// Spring used for selection and sheets.
  final SpringDescription spring;

  /// [pressDuration], or zero when disabled.
  Duration get press => enabled ? pressDuration : Duration.zero;

  /// [transitionDuration], or zero when disabled.
  Duration get transition => enabled ? transitionDuration : Duration.zero;

  /// [selectionDuration], or zero when disabled.
  Duration get selection => enabled ? selectionDuration : Duration.zero;

  /// A curve that follows [spring].
  Curve get springCurve => SmartSpringCurve(spring, selectionDuration);

  /// These settings with motion off if [context] requests reduced motion.
  SmartAnimation resolve(BuildContext context) =>
      enabled && MediaQuery.maybeDisableAnimationsOf(context) == true
      ? copyWith(enabled: false)
      : this;

  /// Returns a copy with the given fields replaced.
  SmartAnimation copyWith({
    bool? enabled,
    double? pressScale,
    Duration? pressDuration,
    Duration? transitionDuration,
    Duration? selectionDuration,
    Curve? transitionCurve,
    SpringDescription? spring,
  }) => SmartAnimation(
    enabled: enabled ?? this.enabled,
    pressScale: pressScale ?? this.pressScale,
    pressDuration: pressDuration ?? this.pressDuration,
    transitionDuration: transitionDuration ?? this.transitionDuration,
    selectionDuration: selectionDuration ?? this.selectionDuration,
    transitionCurve: transitionCurve ?? this.transitionCurve,
    spring: spring ?? this.spring,
  );

  @override
  bool operator ==(Object other) =>
      other is SmartAnimation &&
      other.enabled == enabled &&
      other.pressScale == pressScale &&
      other.pressDuration == pressDuration &&
      other.transitionDuration == transitionDuration &&
      other.selectionDuration == selectionDuration &&
      other.transitionCurve == transitionCurve &&
      other.spring.mass == spring.mass &&
      other.spring.stiffness == spring.stiffness &&
      other.spring.damping == spring.damping;

  @override
  int get hashCode => Object.hash(
    enabled,
    pressScale,
    pressDuration,
    transitionDuration,
    selectionDuration,
    transitionCurve,
    spring.mass,
    spring.stiffness,
    spring.damping,
  );
}

/// A curve that plays a spring from 0 to 1 over a fixed duration.
///
/// It may overshoot 1 before settling, so do not use it for values with a hard
/// limit such as opacity.
class SmartSpringCurve extends Curve {
  /// Creates a curve for [spring] lasting [duration].
  const SmartSpringCurve(this.spring, this.duration);

  /// The simulated spring.
  final SpringDescription spring;

  /// Real time represented by the curve.
  final Duration duration;

  @override
  double transformInternal(double t) {
    final seconds = duration.inMicroseconds / Duration.microsecondsPerSecond;
    final omega = math.sqrt(spring.stiffness / spring.mass);
    final zeta =
        spring.damping / (2 * math.sqrt(spring.stiffness * spring.mass));
    final time = t * seconds;
    final double x;
    if (zeta < 1) {
      final damped = omega * math.sqrt(1 - zeta * zeta);
      x =
          math.exp(-zeta * omega * time) *
          (math.cos(damped * time) +
              zeta * omega / damped * math.sin(damped * time));
    } else {
      // Over-damped springs are treated as critically damped.
      x = math.exp(-omega * time) * (1 + omega * time);
    }
    return 1 - x;
  }

  @override
  bool operator ==(Object other) =>
      other is SmartSpringCurve &&
      other.duration == duration &&
      other.spring.mass == spring.mass &&
      other.spring.stiffness == spring.stiffness &&
      other.spring.damping == spring.damping;

  @override
  int get hashCode =>
      Object.hash(duration, spring.mass, spring.stiffness, spring.damping);
}

/// Haptic feedback used by the components. Failures on platforms without
/// haptics are ignored.
abstract final class SmartHaptics {
  /// A light tick, for selection changes and wheels.
  static void selection({bool enabled = true}) {
    if (enabled) HapticFeedback.selectionClick().ignore();
  }

  /// A firmer tap, for confirmations.
  static void confirm({bool enabled = true}) {
    if (enabled) HapticFeedback.lightImpact().ignore();
  }
}
