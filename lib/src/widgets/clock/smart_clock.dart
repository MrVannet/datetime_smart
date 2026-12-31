import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../enums/smart_enums.dart';
import '../../localization/smart_localizations.dart';
import '../../painters/clock_painters.dart';
import '../../themes/smart_datetime_theme.dart';
import '../../timezone/smart_timezone.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';

/// Rebuilds whenever the wall clock reaches a new second (or minute).
///
/// Each tick is scheduled for the next boundary, so it does not drift, and
/// nothing runs while the widget is offstage.
class SmartTimeBuilder extends StatefulWidget {
  /// Creates a builder.
  const SmartTimeBuilder({
    super.key,
    required this.builder,
    this.everySecond = true,
  });

  /// Builds with the current time.
  final Widget Function(BuildContext context, DateTime now) builder;

  /// Refreshes each second instead of each minute.
  final bool everySecond;

  @override
  State<SmartTimeBuilder> createState() => _SmartTimeBuilderState();
}

class _SmartTimeBuilderState extends State<SmartTimeBuilder> {
  Timer? _timer;

  void _schedule() {
    _timer?.cancel();
    final period = widget.everySecond
        ? Duration.microsecondsPerSecond
        : Duration.microsecondsPerMinute;
    final passed = clock.now().microsecondsSinceEpoch % period;
    _timer = Timer(Duration(microseconds: period - passed), () {
      setState(() {});
      _schedule();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TickerMode.valuesOf(context).enabled) {
      _schedule();
    } else {
      _timer?.cancel();
    }
  }

  @override
  void didUpdateWidget(SmartTimeBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.everySecond != widget.everySecond) _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, clock.now());
}

/// A live digital or analog clock, optionally in another timezone.
class SmartClock extends StatelessWidget {
  /// Creates a digital clock.
  const SmartClock.digital({
    super.key,
    this.timezone,
    this.showSeconds = true,
    this.showDate = true,
    this.use24HourFormat,
    this.fontSize = 48,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
  }) : _analog = false,
       size = 0,
       showNumerals = false;

  /// Creates an analog clock with a diameter of [size].
  const SmartClock.analog({
    super.key,
    this.timezone,
    this.showSeconds = true,
    this.size = 220,
    this.showNumerals = true,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
  }) : _analog = true,
       showDate = false,
       use24HourFormat = null,
       fontSize = 0;

  final bool _analog;

  /// IANA zone; the device's zone when null.
  final String? timezone;

  /// Whether to show seconds.
  final bool showSeconds;

  /// Whether the digital clock shows the date.
  final bool showDate;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Digit size of the digital clock.
  final double fontSize;

  /// Diameter of the analog clock.
  final double size;

  /// Whether the analog clock shows 1 to 12.
  final bool showNumerals;

  /// Whether to draw the style's container.
  final bool showSurface;

  /// Design style; inherited when null.
  final SmartDateTimeStyle? style;

  /// Language; inherited when null.
  final Locale? locale;

  /// Theme override; inherited when null.
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off; inherited when null.
  final bool? enableAnimation;

  @override
  Widget build(BuildContext context) => SmartScope(
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    child: Builder(
      builder: (context) {
        final scope = SmartScopeData.of(context);
        final content = SmartTimeBuilder(
          everySecond: showSeconds,
          builder: (context, now) {
            final time = timezone == null
                ? now
                : SmartTimezone.convert(now, timezone!);
            return _analog
                ? _buildAnalog(scope, time)
                : _buildDigital(scope, time);
          },
        );
        if (!showSurface) return content;
        return Center(
          widthFactor: 1,
          heightFactor: 1,
          child: SmartSurface(
            borderRadius: _analog ? BorderRadius.circular(size) : null,
            child: content,
          ),
        );
      },
    ),
  );

  Widget _buildAnalog(SmartScopeData scope, DateTime time) {
    final s = scope.style;
    final l = scope.strings;
    return Semantics(
      label: l.formatTime(time, use24Hour: scope.use24HourFormat),
      child: SizedBox.square(
        dimension: size,
        child: RepaintBoundary(
          child: _AnimatedHands(
            time: time,
            builder: (time) => CustomPaint(
              painter: AnalogClockPainter(
                time: time,
                face: s.isGlass ? s.fill : Color.alphaBlend(s.fill, s.surface),
                ink: s.onSurface,
                muted: s.muted,
                accent: s.primary,
                numerals: showNumerals ? _numerals(l) : const [],
                numeralStyle: s.text(14, weight: FontWeight.w600),
                showSeconds: showSeconds,
                smoothSeconds: true,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static List<String> _numerals(SmartDateTimeLocalizations l) => [
    for (var i = 1; i <= 12; i++) l.number(i),
  ];

  Widget _buildDigital(SmartScopeData scope, DateTime time) {
    final s = scope.style;
    final l = scope.strings;
    final use24Hour = use24HourFormat ?? scope.use24HourFormat;
    final digits = l.format(
      time,
      '${use24Hour ? 'HH' : 'h'}:mm${showSeconds ? ':ss' : ''}',
    );
    return Semantics(
      label: [
        l.formatTime(time, use24Hour: use24Hour),
        if (showDate) l.formatFullDate(time),
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SmartAnimatedDigits(
                  digits,
                  style: s
                      .text(fontSize, weight: FontWeight.w700)
                      .copyWith(height: 1.15),
                ),
                if (!use24Hour)
                  Padding(
                    padding: EdgeInsets.only(
                      left: s.tokens.spaceSm,
                      bottom: fontSize * 0.14,
                    ),
                    child: Text(
                      time.hour < 12 ? l.am : l.pm,
                      style: s.text(
                        fontSize * 0.34,
                        weight: FontWeight.w700,
                        color: s.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (showDate)
            Text(
              l.formatFullDate(time),
              textAlign: TextAlign.center,
              style: s.caption,
            ),
        ],
      ),
    );
  }
}

/// Eases the hands to each new second with a short, spring-like tick.
class _AnimatedHands extends StatelessWidget {
  const _AnimatedHands({required this.time, required this.builder});

  final DateTime time;
  final Widget Function(DateTime time) builder;

  @override
  Widget build(BuildContext context) {
    final motion = SmartScope.animationOf(context);
    final whole = time.subtract(
      Duration(milliseconds: time.millisecond, microseconds: time.microsecond),
    );
    if (!motion.enabled) return builder(whole);
    return TweenAnimationBuilder<double>(
      key: ValueKey(whole),
      tween: Tween(begin: 0, end: 1),
      duration: motion.transition,
      builder: (context, t, _) => builder(
        whole.subtract(
          Duration(
            milliseconds: ((1 - motion.springCurve.transform(t)) * 1000)
                .round(),
          ),
        ),
      ),
    );
  }
}

/// Current times in several zones.
class SmartWorldClock extends StatelessWidget {
  /// Creates a world clock for the IANA zones [timezones].
  const SmartWorldClock({
    super.key,
    required this.timezones,
    this.labels = const {},
    this.use24HourFormat,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
  });

  /// Zones, in order.
  final List<String> timezones;

  /// Replaces the city name of a zone.
  final Map<String, String> labels;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Whether to draw the style's container.
  final bool showSurface;

  /// Design style; inherited when null.
  final SmartDateTimeStyle? style;

  /// Language; inherited when null.
  final Locale? locale;

  /// Theme override; inherited when null.
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off; inherited when null.
  final bool? enableAnimation;

  @override
  Widget build(BuildContext context) => SmartScope(
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    child: Builder(
      builder: (context) {
        final scope = SmartScopeData.of(context);
        final content = SmartTimeBuilder(
          everySecond: false,
          builder: (context, now) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, zone) in timezones.indexed) ...[
                if (i > 0) Divider(height: 1, color: scope.style.outline),
                _row(scope, zone, now),
              ],
            ],
          ),
        );
        return showSurface ? SmartSurface(child: content) : content;
      },
    ),
  );

  Widget _row(SmartScopeData scope, String zone, DateTime now) {
    final s = scope.style;
    final l = scope.strings;
    final info = SmartTimezone.info(zone, at: now);
    final time = SmartTimezone.convert(now, zone);
    final isDay = time.hour >= 6 && time.hour < 18;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: s.tokens.spaceMd),
        child: Row(
          children: [
            Icon(
              isDay ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20,
              color: s.primary,
            ),
            SizedBox(width: s.tokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels[zone] ?? info.city,
                    style: s.text(15, weight: FontWeight.w600),
                  ),
                  Text(
                    '${l.relativeDay(time, now)} · '
                    '${l.localizeDigits(info.offsetLabel)}'
                    '${info.isDst ? ' · DST' : ''}',
                    style: s.text(12, color: s.muted),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: SmartAnimatedDigits(
                l.formatTime(
                  time,
                  use24Hour: use24HourFormat ?? scope.use24HourFormat,
                ),
                style: s.text(20, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
