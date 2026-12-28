import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../enums/smart_enums.dart';

/// Counts down to a deadline.
///
/// The remaining time is always computed from the deadline, never by adding up
/// ticks, so it stays correct when frames are dropped or the app is suspended.
/// Ticks only tell listeners to refresh.
class SmartCountdownController extends ChangeNotifier {
  /// Counts down for [duration] once [start] is called.
  SmartCountdownController({
    required Duration duration,
    this.tickInterval = const Duration(milliseconds: 100),
    this.onCompleted,
  }) : assert(!duration.isNegative),
       _total = duration,
       _remaining = duration;

  /// Counts down to the moment [target], starting immediately.
  factory SmartCountdownController.until(
    DateTime target, {
    Duration tickInterval = const Duration(milliseconds: 100),
    VoidCallback? onCompleted,
  }) {
    final left = target.difference(clock.now());
    return SmartCountdownController(
      duration: left.isNegative ? Duration.zero : left,
      tickInterval: tickInterval,
      onCompleted: onCompleted,
    ).._startUntil(target);
  }

  /// Time between refreshes while running.
  final Duration tickInterval;

  /// Called once when zero is reached.
  final VoidCallback? onCompleted;

  Duration _total;
  Duration _remaining;
  DateTime? _deadline;
  Timer? _timer;
  SmartTimerStatus _status = SmartTimerStatus.idle;

  /// Current state.
  SmartTimerStatus get status => _status;

  /// Whether time is passing.
  bool get isRunning => _status == SmartTimerStatus.running;

  /// Full length.
  Duration get total => _total;

  /// Time left, never negative.
  Duration get remaining {
    final deadline = _deadline;
    if (deadline == null) return _remaining;
    final left = deadline.difference(clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Fraction left, from 1 to 0.
  double get progress => _total == Duration.zero
      ? 0
      : (remaining.inMicroseconds / _total.inMicroseconds).clamp(0.0, 1.0);

  /// Starts or resumes. Does nothing while running or after completion.
  void start() {
    if (isRunning || _status == SmartTimerStatus.completed) return;
    _startUntil(clock.now().add(_remaining));
  }

  void _startUntil(DateTime deadline) {
    _deadline = deadline;
    _status = SmartTimerStatus.running;
    _timer?.cancel();
    _timer = Timer.periodic(tickInterval, (_) => _tick());
    _tick();
  }

  void _tick() {
    if (remaining > Duration.zero) {
      notifyListeners();
      return;
    }
    _stop(Duration.zero, SmartTimerStatus.completed);
    onCompleted?.call();
  }

  void _stop(Duration remaining, SmartTimerStatus status) {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
    _remaining = remaining;
    _status = status;
    notifyListeners();
  }

  /// Pauses, keeping the remaining time.
  void pause() {
    if (isRunning) _stop(remaining, SmartTimerStatus.paused);
  }

  /// Returns to the start, optionally with a new [duration].
  void reset([Duration? duration]) {
    _total = duration ?? _total;
    _stop(_total, SmartTimerStatus.idle);
  }

  /// Extends or shortens the countdown by [amount].
  void addTime(Duration amount) {
    if (_status == SmartTimerStatus.completed) return;
    final left = remaining + amount;
    _total += amount;
    if (_total < Duration.zero) _total = Duration.zero;
    if (isRunning) {
      _deadline = clock.now().add(left);
      _tick();
    } else {
      _remaining = left.isNegative ? Duration.zero : left;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Measures elapsed time and laps.
///
/// Based on wall-clock timestamps, so time spent suspended counts too.
class SmartStopwatchController extends ChangeNotifier {
  /// Creates a stopped stopwatch.
  SmartStopwatchController({
    this.tickInterval = const Duration(milliseconds: 33),
  });

  /// Time between refreshes while running.
  final Duration tickInterval;

  Duration _accumulated = Duration.zero;
  DateTime? _startedAt;
  Timer? _timer;
  final List<Duration> _laps = [];

  /// Whether time is passing.
  bool get isRunning => _startedAt != null;

  /// Total elapsed time.
  Duration get elapsed => _startedAt == null
      ? _accumulated
      : _accumulated + clock.now().difference(_startedAt!);

  /// Completed lap times, oldest first.
  List<Duration> get laps => List.unmodifiable(_laps);

  /// Time since the last lap.
  Duration get currentLap =>
      elapsed - _laps.fold(Duration.zero, (sum, lap) => sum + lap);

  /// Starts or resumes.
  void start() {
    if (isRunning) return;
    _startedAt = clock.now();
    _timer = Timer.periodic(tickInterval, (_) => notifyListeners());
    notifyListeners();
  }

  /// Pauses, keeping the elapsed time.
  void pause() {
    if (!isRunning) return;
    _accumulated = elapsed;
    _startedAt = null;
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  /// Records a lap. Does nothing while stopped.
  void lap() {
    if (!isRunning) return;
    _laps.add(currentLap);
    notifyListeners();
  }

  /// Stops and clears everything.
  void reset() {
    _timer?.cancel();
    _timer = null;
    _startedAt = null;
    _accumulated = Duration.zero;
    _laps.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Lengths of the phases of a pomodoro session.
@immutable
class SmartPomodoroConfig {
  /// Creates a configuration; the defaults are the classic 25/5/15 minutes.
  const SmartPomodoroConfig({
    this.focus = const Duration(minutes: 25),
    this.shortBreak = const Duration(minutes: 5),
    this.longBreak = const Duration(minutes: 15),
    this.sessionsBeforeLongBreak = 4,
    this.autoStartNext = false,
  }) : assert(sessionsBeforeLongBreak >= 1);

  /// Work length.
  final Duration focus;

  /// Length of a normal break.
  final Duration shortBreak;

  /// Length of the break after a full set.
  final Duration longBreak;

  /// Focus sessions in a set.
  final int sessionsBeforeLongBreak;

  /// Whether each phase starts by itself.
  final bool autoStartNext;

  /// Length of [phase].
  Duration durationOf(SmartPomodoroPhase phase) => switch (phase) {
    SmartPomodoroPhase.focus => focus,
    SmartPomodoroPhase.shortBreak => shortBreak,
    SmartPomodoroPhase.longBreak => longBreak,
  };
}

/// Alternates focus sessions and breaks.
class SmartPomodoroController extends ChangeNotifier {
  /// Creates a controller at the start of the first focus session.
  SmartPomodoroController({
    this.config = const SmartPomodoroConfig(),
    this.onPhaseCompleted,
  }) {
    countdown = SmartCountdownController(
      duration: config.focus,
      onCompleted: _completed,
    )..addListener(notifyListeners);
  }

  /// Phase lengths.
  final SmartPomodoroConfig config;

  /// Called with each phase that runs to its end.
  final ValueChanged<SmartPomodoroPhase>? onPhaseCompleted;

  /// Countdown of the current phase, owned by this controller.
  late final SmartCountdownController countdown;

  SmartPomodoroPhase _phase = SmartPomodoroPhase.focus;
  int _completedSessions = 0;

  /// Current phase.
  SmartPomodoroPhase get phase => _phase;

  /// Focus sessions finished in the current set.
  int get completedSessions => _completedSessions;

  /// Whether time is passing.
  bool get isRunning => countdown.isRunning;

  /// Starts or resumes the current phase.
  void start() => countdown.start();

  /// Pauses the current phase.
  void pause() => countdown.pause();

  /// Restarts the current phase from its beginning, paused.
  void resetPhase() => countdown.reset();

  /// Goes back to the first focus session.
  void reset() {
    _phase = SmartPomodoroPhase.focus;
    _completedSessions = 0;
    countdown.reset(config.focus);
  }

  /// Moves on without finishing. A skipped focus session is not counted.
  void skip() => _advance(finished: false);

  void _completed() {
    final finished = _phase;
    _advance(finished: true);
    onPhaseCompleted?.call(finished);
  }

  void _advance({required bool finished}) {
    if (_phase == SmartPomodoroPhase.focus) {
      if (finished) _completedSessions++;
      _phase = finished && _completedSessions >= config.sessionsBeforeLongBreak
          ? SmartPomodoroPhase.longBreak
          : SmartPomodoroPhase.shortBreak;
    } else {
      if (_phase == SmartPomodoroPhase.longBreak) _completedSessions = 0;
      _phase = SmartPomodoroPhase.focus;
    }
    countdown.reset(config.durationOf(_phase));
    if (config.autoStartNext) countdown.start();
  }

  @override
  void dispose() {
    countdown
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
