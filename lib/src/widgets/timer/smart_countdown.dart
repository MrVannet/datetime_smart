import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_transitions.dart';
import '../../controllers/smart_timer_controllers.dart';
import '../../enums/smart_enums.dart';
import '../../extensions/duration_extensions.dart';
import '../../painters/clock_painters.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';
import 'smart_flip_digit.dart';

/// Shows a countdown as a ring or as flip cards.
///
/// Give either a [controller] (which you dispose), or a [duration] or [target]
/// for a countdown that the widget manages and starts itself.
class SmartCountdown extends StatefulWidget {
  /// Creates a circular countdown.
  const SmartCountdown.circular({
    super.key,
    this.controller,
    this.duration,
    this.target,
    this.onCompleted,
    this.size = 220,
    this.showControls = true,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  }) : _flip = false,
       showDays = false,
       assert(
         controller != null || duration != null || target != null,
         'Provide a controller, a duration or a target',
       );

  /// Creates a flip countdown.
  const SmartCountdown.flip({
    super.key,
    this.controller,
    this.duration,
    this.target,
    this.onCompleted,
    this.size = 44,
    this.showDays = true,
    this.showControls = false,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  }) : _flip = true,
       assert(
         controller != null || duration != null || target != null,
         'Provide a controller, a duration or a target',
       );

  final bool _flip;

  /// External controller, owned by the caller.
  final SmartCountdownController? controller;

  /// Length of an automatically started countdown.
  final Duration? duration;

  /// Moment to count down to.
  final DateTime? target;

  /// Called when an internal countdown finishes. With a [controller], use its
  /// own callback.
  final VoidCallback? onCompleted;

  /// Ring diameter, or digit size of the flip cards.
  final double size;

  /// Whether the flip countdown separates days.
  final bool showDays;

  /// Whether to show pause and reset buttons.
  final bool showControls;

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
  State<SmartCountdown> createState() => _SmartCountdownState();
}

class _SmartCountdownState extends State<SmartCountdown> {
  SmartCountdownController? _own;
  SmartCountdownController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    _createOwn();
  }

  void _createOwn() {
    if (widget.controller != null) return;
    void completed() {
      // A target in the past completes while this widget is being built, when
      // callers cannot call setState yet.
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onCompleted?.call();
        });
      } else {
        widget.onCompleted?.call();
      }
    }

    _own = widget.target != null
        ? SmartCountdownController.until(widget.target!, onCompleted: completed)
        : (SmartCountdownController(
            duration: widget.duration!,
            onCompleted: completed,
          )..start());
  }

  @override
  void didUpdateWidget(SmartCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.duration != widget.duration ||
        oldWidget.target != widget.target) {
      final old = _own;
      _own = null;
      // Its listeners detach during this rebuild.
      WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
      _createOwn();
    }
  }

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
    child: Builder(
      builder: (context) {
        final s = SmartScope.styleOf(context);
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget._flip)
              _FlipRow(
                controller: _controller,
                size: widget.size,
                showDays: widget.showDays,
              )
            else
              SmartCountdownRing(controller: _controller, size: widget.size),
            if (widget.showControls) ...[
              SizedBox(height: s.tokens.spaceLg),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => SmartTimerButtons(
                  isRunning: _controller.isRunning,
                  isFresh: _controller.status == SmartTimerStatus.idle,
                  isFinished: _controller.status == SmartTimerStatus.completed,
                  onStart: _controller.start,
                  onPause: _controller.pause,
                  onReset: _controller.reset,
                ),
              ),
            ],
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

/// Progress ring with the remaining time in its centre.
class SmartCountdownRing extends StatelessWidget {
  /// Creates a ring for [controller].
  const SmartCountdownRing({
    super.key,
    required this.controller,
    this.size = 220,
    this.caption,
  });

  /// Countdown shown.
  final SmartCountdownController controller;

  /// Diameter.
  final double size;

  /// Text below the time.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final l = scope.strings;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                // Repaints on ticks without rebuilding any widget.
                painter: ProgressRingPainter(
                  progress: () => controller.progress,
                  repaint: controller,
                  track: s.fill,
                  color: s.primary,
                  endColor: s.selectionGradient?.colors.last,
                  strokeWidth: size * 0.055,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size * 0.12),
            child: _WhenChanged<(Duration, SmartTimerStatus)>(
              listenable: controller,
              select: () =>
                  (controller.remaining.ceilToSecond, controller.status),
              builder: (context, state) {
                final text = l.localizeDigits(state.$1.toClockString());
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      child: SmartAnimatedDigits(
                        text,
                        style: s.text(size * 0.19, weight: FontWeight.w700),
                      ),
                    ),
                    if (state.$2 == SmartTimerStatus.completed)
                      Semantics(
                        liveRegion: true,
                        child: Text(l.completed, style: s.caption),
                      )
                    else if (caption != null)
                      Text(
                        caption!,
                        textAlign: TextAlign.center,
                        style: s.caption,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FlipRow extends StatelessWidget {
  const _FlipRow({
    required this.controller,
    required this.size,
    required this.showDays,
  });

  final SmartCountdownController controller;
  final double size;
  final bool showDays;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    final l = SmartScope.stringsOf(context);
    return _WhenChanged<Duration>(
      listenable: controller,
      select: () => controller.remaining.ceilToSecond,
      builder: (context, left) {
        final parts = [
          if (showDays) (left.inDays, l.day),
          (showDays ? left.inHours.remainder(24) : left.inHours, l.hour),
          (left.inMinutes.remainder(60), l.minute),
          (left.inSeconds.remainder(60), l.second),
        ];
        return Semantics(
          label: parts.map((p) => '${l.number(p.$1)} ${p.$2}').join(', '),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (value, label)) in parts.indexed) ...[
                  if (i > 0) SizedBox(width: size * 0.3),
                  Column(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        textDirection: TextDirection.ltr,
                        children: [
                          for (final digit
                              in l.number(value, width: 2).split(''))
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              child: SmartFlipCard(text: digit, fontSize: size),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(label, style: s.text(12, color: s.muted)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Rebuilds only when the selected part of a controller changes: timers tick
/// many times per second, but their text changes once.
class _WhenChanged<S> extends StatefulWidget {
  const _WhenChanged({
    required this.listenable,
    required this.select,
    required this.builder,
  });

  final Listenable listenable;
  final S Function() select;
  final Widget Function(BuildContext context, S state) builder;

  @override
  State<_WhenChanged<S>> createState() => _WhenChangedState<S>();
}

class _WhenChangedState<S> extends State<_WhenChanged<S>> {
  late S _state = widget.select();

  @override
  void initState() {
    super.initState();
    widget.listenable.addListener(_update);
  }

  @override
  void didUpdateWidget(_WhenChanged<S> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_update);
      widget.listenable.addListener(_update);
    }
    _state = widget.select();
  }

  void _update() {
    final next = widget.select();
    if (next != _state) setState(() => _state = next);
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _state);
}

/// Start, pause and reset buttons shared by the timers.
class SmartTimerButtons extends StatelessWidget {
  /// Creates the buttons.
  const SmartTimerButtons({
    super.key,
    required this.isRunning,
    required this.isFresh,
    this.isFinished = false,
    required this.onStart,
    required this.onPause,
    required this.onReset,
    this.extraIcon,
    this.extraLabel,
    this.onExtra,
  });

  /// Whether time is passing.
  final bool isRunning;

  /// Whether nothing has been measured yet.
  final bool isFresh;

  /// Whether the timer has ended and must be reset first.
  final bool isFinished;

  /// Starts or resumes.
  final VoidCallback onStart;

  /// Pauses.
  final VoidCallback onPause;

  /// Resets.
  final VoidCallback onReset;

  /// Icon of an optional third button.
  final IconData? extraIcon;

  /// Label of the third button.
  final String? extraLabel;

  /// Action of the third button.
  final VoidCallback? onExtra;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final l = scope.strings;
    final gap = SizedBox(width: scope.style.tokens.spaceLg);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartIconButton(
          icon: Icons.replay_rounded,
          label: l.reset,
          onPressed: isFresh ? null : onReset,
        ),
        gap,
        SmartIconButton(
          icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          label: isRunning
              ? l.pause
              : isFresh
              ? l.start
              : l.resume,
          filled: true,
          size: 64,
          onPressed: isFinished
              ? null
              : isRunning
              ? onPause
              : onStart,
        ),
        gap,
        if (extraIcon != null)
          SmartIconButton(
            icon: extraIcon!,
            label: extraLabel ?? '',
            onPressed: onExtra,
          )
        else
          // Keeps the main button centred.
          const SizedBox(width: 48),
      ],
    );
  }
}
