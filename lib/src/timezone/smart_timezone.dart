import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/calendar_math.dart';

/// How a wall-clock time maps to instants in a timezone.
enum SmartLocalTimeKind {
  /// Exactly one instant.
  unique,

  /// Two instants: the clocks went back and the hour repeated.
  ambiguous,

  /// No instant: the clocks went forward and skipped it.
  nonexistent,
}

/// What to do with a wall-clock time that occurs twice.
enum SmartAmbiguousTime {
  /// The first occurrence, before the clocks went back.
  earlier,

  /// The second occurrence.
  later,

  /// Throw a [SmartTimezoneException].
  reject,
}

/// What to do with a wall-clock time that was skipped.
enum SmartNonexistentTime {
  /// Move later by the length of the gap (02:30 becomes 03:30).
  shiftForward,

  /// Move earlier by the length of the gap (02:30 becomes 01:30).
  shiftBackward,

  /// Throw a [SmartTimezoneException].
  reject,
}

/// Thrown when a local time is rejected because of a zone transition.
class SmartTimezoneException implements Exception {
  /// Creates the exception.
  const SmartTimezoneException(this.message);

  /// What went wrong.
  final String message;

  @override
  String toString() => 'SmartTimezoneException: $message';
}

/// The outcome of interpreting wall-clock fields in a timezone.
@immutable
class SmartResolvedTime {
  /// Creates a result.
  const SmartResolvedTime(this.value, this.kind);

  /// The chosen instant.
  final tz.TZDateTime value;

  /// Whether the requested time was unique, ambiguous or nonexistent.
  final SmartLocalTimeKind kind;
}

/// A timezone as it applies at one instant.
@immutable
class SmartTimezoneInfo {
  /// Creates the description.
  const SmartTimezoneInfo({
    required this.name,
    required this.offset,
    required this.abbreviation,
    required this.isDst,
  });

  /// IANA identifier, such as `Asia/Phnom_Penh`.
  final String name;

  /// Offset from UTC.
  final Duration offset;

  /// Abbreviation such as `EST`; for some zones this is a number like `+07`.
  final String abbreviation;

  /// Whether daylight saving time is in effect.
  final bool isDst;

  /// City part of [name] with spaces, such as `Phnom Penh`.
  String get city => name.split('/').last.replaceAll('_', ' ');

  /// Region part of [name], such as `Asia`.
  String get region =>
      name.contains('/') ? name.split('/').first.replaceAll('_', ' ') : '';

  /// Offset label such as `UTC+07:00`.
  String get offsetLabel => SmartTimezone.formatOffset(offset);
}

/// IANA timezone conversion.
///
/// The bundled database loads on first use; call [initialize] at start-up to
/// pay that cost at a moment you choose.
abstract final class SmartTimezone {
  static bool _initialized = false;
  static String? _localName;

  /// Loads the bundled IANA database. Repeated calls do nothing.
  static void initialize() {
    if (_initialized) return;
    // The complete data set is needed: smaller ones omit linked zones such as
    // Asia/Phnom_Penh.
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// All zone names, sorted.
  static List<String> get names {
    initialize();
    return tz.timeZoneDatabase.locations.keys.toList()..sort();
  }

  /// Whether [name] is a known IANA zone.
  static bool exists(String name) {
    initialize();
    return name == 'UTC' || tz.timeZoneDatabase.locations.containsKey(name);
  }

  /// The location for [name]. Throws an [ArgumentError] if it is unknown.
  static tz.Location location(String name) {
    initialize();
    if (name == 'UTC') return tz.UTC;
    try {
      return tz.getLocation(name);
    } on tz.LocationNotFoundException {
      throw ArgumentError.value(name, 'name', 'Unknown IANA timezone');
    }
  }

  /// The device's zone name, if set with [setLocal].
  static String? get localName => _localName;

  /// Tells the package which IANA zone the device uses.
  ///
  /// Dart exposes only the local offset, not the zone name. Get the name from
  /// a platform plugin and pass it here. Local [DateTime]s are always correct
  /// without it; the name is only used for display and preselection.
  static void setLocal(String name) {
    tz.setLocalLocation(location(name));
    _localName = name;
  }

  /// Shows the instant [date] in the zone [name].
  static tz.TZDateTime convert(DateTime date, String name) =>
      tz.TZDateTime.from(date, location(name));

  /// The current time in the zone [name].
  static tz.TZDateTime now(String name) => convert(clock.now(), name);

  /// Zone details at [at] (default: now). Offsets change over the year.
  static SmartTimezoneInfo info(String name, {DateTime? at}) {
    final value = convert(at ?? clock.now(), name);
    return SmartTimezoneInfo(
      name: name,
      offset: value.timeZoneOffset,
      abbreviation: value.timeZoneName,
      isDst: value.timeZone.isDst,
    );
  }

  /// Interprets the wall-clock fields of [wallTime] in the zone [name].
  ///
  /// Whether [wallTime] itself is UTC or local is ignored. Times repeated or
  /// skipped by a daylight saving transition follow [ambiguous] and
  /// [nonexistent].
  static SmartResolvedTime resolve(
    DateTime wallTime,
    String name, {
    SmartAmbiguousTime ambiguous = SmartAmbiguousTime.earlier,
    SmartNonexistentTime nonexistent = SmartNonexistentTime.shiftForward,
  }) {
    final zone = location(name);
    final wall = DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
      wallTime.millisecond,
      wallTime.microsecond,
    );
    Duration offsetAt(DateTime utc) =>
        zone.timeZone(utc.millisecondsSinceEpoch).offset;

    // Offsets in force safely before and after any transition near this time.
    final before = offsetAt(wall.subtract(const Duration(days: 1)));
    final after = offsetAt(wall.add(const Duration(days: 1)));
    final matches = [
      for (final offset in {before, after})
        if (offsetAt(wall.subtract(offset)) == offset) wall.subtract(offset),
    ]..sort();

    tz.TZDateTime at(DateTime utc) => tz.TZDateTime.from(utc, zone);

    if (matches.length == 1) {
      return SmartResolvedTime(at(matches.single), SmartLocalTimeKind.unique);
    }
    if (matches.length == 2) {
      if (ambiguous == SmartAmbiguousTime.reject) {
        throw SmartTimezoneException('$wallTime occurs twice in $name');
      }
      return SmartResolvedTime(
        at(
          ambiguous == SmartAmbiguousTime.earlier
              ? matches.first
              : matches.last,
        ),
        SmartLocalTimeKind.ambiguous,
      );
    }
    if (nonexistent == SmartNonexistentTime.reject) {
      throw SmartTimezoneException('$wallTime does not exist in $name');
    }
    return SmartResolvedTime(
      at(
        wall.subtract(
          nonexistent == SmartNonexistentTime.shiftForward ? before : after,
        ),
      ),
      SmartLocalTimeKind.nonexistent,
    );
  }

  /// Zones whose name, city or abbreviation matches [query].
  ///
  /// Matching ignores case and treats spaces and underscores alike. An offset
  /// such as `+07:00` matches too.
  static List<SmartTimezoneInfo> search(String query, {DateTime? at}) {
    final needle = query.trim().toLowerCase().replaceAll('_', ' ');
    final moment = at ?? clock.now();
    return [
      for (final name in names)
        if (info(name, at: moment) case final zone
            when needle.isEmpty ||
                name.toLowerCase().replaceAll('_', ' ').contains(needle) ||
                zone.abbreviation.toLowerCase() == needle ||
                zone.offsetLabel.toLowerCase().contains(needle))
          zone,
    ];
  }

  /// Formats [offset] as `UTC±HH:MM`.
  static String formatOffset(Duration offset) {
    final minutes = offset.inMinutes.abs();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'UTC${offset.isNegative ? '-' : '+'}'
        '${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }

  /// Signed calendar-day difference between the zone's date and [reference]'s
  /// date: 1 when it is already tomorrow there.
  static int dayDifference(DateTime reference, String name) =>
      SmartCalendarMath.daysBetween(reference, convert(reference, name));
}
