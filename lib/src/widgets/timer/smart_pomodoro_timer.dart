import 'package:material_ui/material_ui.dart';

import '../../controllers/smart_timer_controllers.dart';
import '../../enums/smart_enums.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';
import 'smart_countdown.dart';

/// A pomodoro timer alternating focus sessions and breaks.
class SmartPomodoroTimer extends StatefulWidget {
  /// Creates a pomodoro timer.
  const SmartPomodoroTimer({
    super.key,
    this.controller,
    this.config = const SmartPomodoroConfig(),
    this.onPhaseCompleted,
    this.size = 220,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  });

  /// External controller, owned by the caller. [config] and
  /// [onPhaseCompleted] are then ignored.
  final SmartPomodoroController? controller;

  /// Phase lengths, read once when the widget is created.
  final SmartPomodoroConfig config;

  /// Called with each phase that runs to its end.
  final ValueChanged<SmartPomodoroPhase>? onPhaseCompleted;

  /// Ring diameter.
  final double size;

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
  State<SmartPomodoroTimer> createState() => _SmartPomodoroTimerState();
}

class _SmartPomodoroTimerState extends State<SmartPomodoroTimer> {
  SmartPomodoroController? _own;
  SmartPomodoroController get _controller =>
      widget.controller ??
      (_own ??= SmartPomodoroController(
        config: widget.config,
        onPhaseCompleted: (phase) => widget.onPhaseCompleted?.call(phase),
      ));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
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
        final done = _controller.completedSessions;
        final total = _controller.config.sessionsBeforeLongBreak;
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(l.pomodoroPhase(_controller.phase), style: s.title),
            ),
            SizedBox(height: s.tokens.spaceMd),
            SmartCountdownRing(
              controller: _controller.countdown,
              size: widget.size,
            ),
            SizedBox(height: s.tokens.spaceMd),
            Semantics(
              label: '${l.completed}: ${l.number(done)} / ${l.number(total)}',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < total; i++)
                    AnimatedContainer(
                      duration: scope.animation.transition,
                      width: i < done ? 24 : 10,
                      height: 10,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i < done ? s.primary : s.fill,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: s.primary),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: s.tokens.spaceLg),
            SmartTimerButtons(
              isRunning: _controller.isRunning,
              isFresh:
                  _controller.countdown.status == SmartTimerStatus.idle &&
                  _controller.phase == SmartPomodoroPhase.focus &&
                  done == 0,
              onStart: _controller.start,
              onPause: _controller.pause,
              onReset: _controller.reset,
              extraIcon: Icons.skip_next_rounded,
              extraLabel: l.skip,
              onExtra: _controller.skip,
            ),
          ],
        );
        return widget.showSurface
            ? Center(
                widthFactor: 1,
                heightFactor: 1,
                child: SmartSurface(child: content),
              )
            : content;
      },
    ),
  );
}
