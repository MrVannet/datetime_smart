import 'package:material_ui/material_ui.dart';

import '../../controllers/smart_timer_controllers.dart';
import '../../enums/smart_enums.dart';
import '../../extensions/duration_extensions.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';
import 'smart_countdown.dart';

/// A stopwatch with laps.
class SmartStopwatch extends StatefulWidget {
  /// Creates a stopwatch.
  const SmartStopwatch({
    super.key,
    this.controller,
    this.onLap,
    this.maxVisibleLaps = 5,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  });

  /// External controller, owned by the caller.
  final SmartStopwatchController? controller;

  /// Called with each recorded lap time.
  final ValueChanged<Duration>? onLap;

  /// Number of recent laps listed; older ones can be scrolled to.
  final int maxVisibleLaps;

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

  /// Turns haptics on or off; inherited when null.
  final bool? enableHaptics;

  @override
  State<SmartStopwatch> createState() => _SmartStopwatchState();
}

class _SmartStopwatchState extends State<SmartStopwatch> {
  SmartStopwatchController? _own;
  SmartStopwatchController get _controller =>
      widget.controller ?? (_own ??= SmartStopwatchController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _lap() {
    _controller.lap();
    widget.onLap?.call(_controller.laps.last);
  }

  @override
  Widget build(BuildContext context) => SmartScope(
    style: widget.style,
    locale: widget.locale,
    theme: widget.theme,
    enableAnimation: widget.enableAnimation,
    enableHaptics: widget.enableHaptics,
    child: ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final scope = SmartScopeData.of(context);
        final s = scope.style;
        final l = scope.strings;
        final elapsed = _controller.elapsed;
        final laps = _controller.laps;
        String format(Duration d) =>
            l.localizeDigits(d.toClockString(showCentiseconds: true));
        const rowHeight = 36.0;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: l.localizeDigits(elapsed.toClockString()),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  format(elapsed),
                  textDirection: TextDirection.ltr,
                  style: s
                      .text(52, weight: FontWeight.w700)
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ),
            ),
            SizedBox(height: s.tokens.spaceLg),
            SmartTimerButtons(
              isRunning: _controller.isRunning,
              isFresh: !_controller.isRunning && elapsed == Duration.zero,
              onStart: _controller.start,
              onPause: _controller.pause,
              onReset: _controller.reset,
              extraIcon: Icons.flag_rounded,
              extraLabel: l.lap,
              onExtra: _controller.isRunning ? _lap : null,
            ),
            if (laps.isNotEmpty) ...[
              SizedBox(height: s.tokens.spaceMd),
              SizedBox(
                height:
                    rowHeight *
                    laps.length.clamp(1, widget.maxVisibleLaps).toDouble(),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemExtent: rowHeight,
                  itemCount: laps.length,
                  itemBuilder: (context, index) {
                    final lap = laps.length - index;
                    return MergeSemantics(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${l.lap} ${l.number(lap)}',
                              style: s.caption,
                            ),
                          ),
                          Text(
                            format(laps[lap - 1]),
                            style: s
                                .text(15, weight: FontWeight.w600)
                                .copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        );
        if (!widget.showSurface) return content;
        return Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SmartSurface(child: content),
          ),
        );
      },
    ),
  );
}
