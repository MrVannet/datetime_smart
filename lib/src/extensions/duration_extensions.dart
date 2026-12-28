/// Formatting helpers for [Duration].
extension SmartDurationFormatting on Duration {
  /// `HH:MM:SS`, or `MM:SS` when under an hour and [alwaysShowHours] is false.
  ///
  /// Hours are not wrapped at 24. Negative durations get a leading minus.
  String toClockString({
    bool alwaysShowHours = false,
    bool showCentiseconds = false,
  }) {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = abs();
    final hours = d.inHours > 0 || alwaysShowHours ? '${two(d.inHours)}:' : '';
    final centis = showCentiseconds
        ? '.${two(d.inMilliseconds.remainder(1000) ~/ 10)}'
        : '';
    return '${isNegative ? '-' : ''}$hours${two(d.inMinutes.remainder(60))}:'
        '${two(d.inSeconds.remainder(60))}$centis';
  }

  /// Rounds up to whole seconds, so a countdown shows 1 until it reaches 0.
  Duration get ceilToSecond => Duration(
    seconds: (inMicroseconds / Duration.microsecondsPerSecond).ceil(),
  );
}
