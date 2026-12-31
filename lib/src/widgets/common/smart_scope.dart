import 'package:material_ui/material_ui.dart';

import '../../animations/smart_animation.dart';
import '../../enums/smart_enums.dart';
import '../../localization/smart_localizations.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../themes/styles/smart_resolved_style.dart';

/// Resolves style, strings, motion and haptics once and shares them with the
/// components below.
///
/// Every component creates one, so using it directly is optional. It is handy
/// for giving a group of components the same style, or in custom builders.
class SmartScope extends StatelessWidget {
  /// Creates a scope. Null values are inherited from an outer scope or from
  /// [SmartDateTimeTheme].
  const SmartScope({
    super.key,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
    required this.child,
  });

  /// Design style.
  final SmartDateTimeStyle? style;

  /// Language of the strings.
  final Locale? locale;

  /// Replaces the ambient [SmartDateTimeTheme].
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off.
  final bool? enableAnimation;

  /// Turns haptics on or off.
  final bool? enableHaptics;

  /// Content.
  final Widget child;

  /// The resolved style for [context].
  static SmartResolvedStyle styleOf(BuildContext context) =>
      SmartScopeData.of(context).style;

  /// The strings for [context].
  static SmartDateTimeLocalizations stringsOf(BuildContext context) =>
      SmartScopeData.of(context).strings;

  /// The motion settings for [context]; also valid outside a scope.
  static SmartAnimation animationOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_InheritedScope>()
          ?.data
          .animation ??
      SmartDateTimeTheme.of(context).animation.resolve(context);

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<_InheritedScope>()
        ?.data;
    final effectiveTheme =
        theme ?? outer?.theme ?? SmartDateTimeTheme.of(context);
    final requestedStyle =
        style ??
        (theme == null ? outer?.requestedStyle : null) ??
        effectiveTheme.style;
    final baseMotion = theme == null ? outer?.animation : null;
    final motion = (baseMotion ?? effectiveTheme.animation)
        .copyWith(enabled: enableAnimation)
        .resolve(context);
    final data = SmartScopeData(
      theme: effectiveTheme,
      requestedStyle: requestedStyle,
      style: SmartResolvedStyle.resolve(
        context,
        effectiveTheme,
        requestedStyle,
      ),
      strings: locale == null && outer != null
          ? outer.strings
          : SmartDateTimeLocalizations.of(context, locale: locale),
      animation: motion,
      enableHaptics:
          enableHaptics ??
          (theme == null ? outer?.enableHaptics : null) ??
          effectiveTheme.enableHaptics,
      use24HourFormat:
          effectiveTheme.use24HourFormat ??
          MediaQuery.maybeAlwaysUse24HourFormatOf(context) ??
          false,
    );
    return _InheritedScope(
      data: data,
      child: DefaultTextStyle(
        style: data.style.body,
        child: IconTheme.merge(
          data: IconThemeData(color: data.style.onSurface, size: 22),
          child: child,
        ),
      ),
    );
  }
}

/// Values provided by a [SmartScope].
@immutable
class SmartScopeData {
  /// Creates scope data.
  const SmartScopeData({
    required this.theme,
    required this.requestedStyle,
    required this.style,
    required this.strings,
    required this.animation,
    required this.enableHaptics,
    required this.use24HourFormat,
  });

  /// The scope around [context].
  static SmartScopeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_InheritedScope>();
    if (scope == null) {
      throw FlutterError('No SmartScope found above ${context.widget}.');
    }
    return scope.data;
  }

  /// Source theme.
  final SmartDateTimeTheme theme;

  /// Style before resolving [SmartDateTimeStyle.adaptive].
  final SmartDateTimeStyle requestedStyle;

  /// Resolved style.
  final SmartResolvedStyle style;

  /// Localized strings.
  final SmartDateTimeLocalizations strings;

  /// Motion, already adjusted for reduced motion.
  final SmartAnimation animation;

  /// Whether haptics are on.
  final bool enableHaptics;

  /// Whether times use the 24-hour clock.
  final bool use24HourFormat;

  /// First weekday, 1 to 7.
  int get firstDayOfWeek => theme.firstDayOfWeek ?? strings.firstDayOfWeek;

  /// Plays selection haptics if enabled.
  void selectionHaptic() => SmartHaptics.selection(enabled: enableHaptics);
}

// An InheritedTheme so that routes opened from inside a scope can capture it.
class _InheritedScope extends InheritedTheme {
  const _InheritedScope({required this.data, required super.child});

  final SmartScopeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _InheritedScope(data: data, child: child);

  @override
  bool updateShouldNotify(_InheritedScope old) => true;
}
