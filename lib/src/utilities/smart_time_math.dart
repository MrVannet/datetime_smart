import 'package:material_ui/material_ui.dart' show TimeOfDay;

/// Time-of-day helpers shared by the time pickers.
abstract final class SmartTimeMath {
  /// Minutes since midnight.
  static int toMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  /// Time of day for [minutes] since midnight; wraps around.
  static TimeOfDay fromMinutes(int minutes) {
    final wrapped = minutes % (24 * 60);
    return TimeOfDay(hour: wrapped ~/ 60, minute: wrapped % 60);
  }

  /// Rounds [time] to the nearest multiple of [interval] minutes, staying
  /// within the same hour.
  static TimeOfDay snap(TimeOfDay time, int interval) {
    if (interval <= 1) return time;
    final last = (59 ~/ interval) * interval;
    final minute = ((time.minute / interval).round() * interval).clamp(0, last);
    return time.replacing(minute: minute);
  }

  /// Moves [time] into the range from [min] to [max].
  static TimeOfDay clamp(TimeOfDay time, TimeOfDay? min, TimeOfDay? max) {
    if (min != null && toMinutes(time) < toMinutes(min)) return min;
    if (max != null && toMinutes(time) > toMinutes(max)) return max;
    return time;
  }

  /// A date carrying [time], for formatting.
  static DateTime toDateTime(TimeOfDay time) =>
      DateTime(2000, 1, 1, time.hour, time.minute);
}
