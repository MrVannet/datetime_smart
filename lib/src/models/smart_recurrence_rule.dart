import 'package:flutter/foundation.dart';

import '../core/calendar_math.dart';
import '../enums/smart_enums.dart';
import '../formatters/smart_date_formatter.dart';

/// A repeating date pattern, modelled on a subset of RFC 5545.
@immutable
class SmartRecurrenceRule {
  /// Creates a rule.
  ///
  /// Set at most one of [count] and [until]. With neither, the rule never
  /// ends.
  SmartRecurrenceRule({
    this.frequency = SmartRecurrenceFrequency.weekly,
    this.interval = 1,
    Set<int> weekdays = const {},
    this.count,
    this.until,
    this.clampToMonthEnd = false,
  }) : weekdays = Set.unmodifiable(weekdays) {
    if (interval < 1) {
      throw ArgumentError.value(interval, 'interval', 'must be positive');
    }
    if (count != null && count! < 1) {
      throw ArgumentError.value(count, 'count', 'must be positive');
    }
    if (count != null && until != null) {
      throw ArgumentError('Set either count or until, not both');
    }
    if (weekdays.any((d) => d < 1 || d > 7)) {
      throw ArgumentError.value(weekdays, 'weekdays', 'must be from 1 to 7');
    }
  }

  /// Unit of repetition.
  final SmartRecurrenceFrequency frequency;

  /// Number of units between repetitions.
  final int interval;

  /// For weekly rules, the weekdays to repeat on. Empty means the weekday of
  /// the start date.
  final Set<int> weekdays;

  /// Total number of occurrences.
  final int? count;

  /// Last day on which an occurrence may fall.
  final DateTime? until;

  /// What to do when a monthly or yearly date does not exist, such as day 31
  /// in April.
  ///
  /// False (the RFC 5545 behaviour) skips it; true uses the month's last day.
  final bool clampToMonthEnd;

  /// Lazily generates occurrences beginning at [start].
  ///
  /// The sequence may be infinite: use `take` or `takeWhile`.
  Iterable<DateTime> occurrences(DateTime start) sync* {
    var emitted = 0;
    for (final date in _candidates(start)) {
      if (until != null && SmartCalendarMath.daysBetween(until!, date) > 0) {
        return;
      }
      yield date;
      if (count != null && ++emitted >= count!) return;
    }
  }

  Iterable<DateTime> _candidates(DateTime start) sync* {
    switch (frequency) {
      case SmartRecurrenceFrequency.daily:
        for (var i = 0; ; i += interval) {
          yield SmartCalendarMath.addDays(start, i);
        }
      case SmartRecurrenceFrequency.weekly:
        final days = (weekdays.isEmpty ? {start.weekday} : weekdays).toList()
          ..sort();
        final monday = SmartCalendarMath.addDays(start, 1 - start.weekday);
        for (var week = 0; ; week += interval) {
          for (final day in days) {
            final date = SmartCalendarMath.addDays(monday, week * 7 + day - 1);
            if (SmartCalendarMath.daysBetween(start, date) >= 0) yield date;
          }
        }
      case SmartRecurrenceFrequency.monthly:
        yield* _monthly(start, interval);
      case SmartRecurrenceFrequency.yearly:
        yield* _monthly(start, interval * 12);
    }
  }

  Iterable<DateTime> _monthly(DateTime start, int step) sync* {
    for (var i = 0; ; i += step) {
      // Always offset from the start, so a clamped month does not shift the
      // following ones.
      final date = SmartCalendarMath.addMonths(start, i);
      if (clampToMonthEnd || date.day == start.day) yield date;
    }
  }

  /// This rule as an RFC 5545 `RRULE` value, without the `RRULE:` prefix.
  ///
  /// [clampToMonthEnd] has no RFC 5545 equivalent and is not included.
  String toRRule() {
    const names = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    final days = weekdays.toList()..sort();
    return [
      'FREQ=${frequency.name.toUpperCase()}',
      if (interval > 1) 'INTERVAL=$interval',
      if (frequency == SmartRecurrenceFrequency.weekly && days.isNotEmpty)
        'BYDAY=${days.map((d) => names[d - 1]).join(',')}',
      if (count != null) 'COUNT=$count',
      if (until != null)
        'UNTIL=${SmartDateFormatter.format(until!, 'yyyyMMdd')}',
    ].join(';');
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Passing [count] clears [until] and the reverse; [neverEnds] clears both.
  SmartRecurrenceRule copyWith({
    SmartRecurrenceFrequency? frequency,
    int? interval,
    Set<int>? weekdays,
    int? count,
    DateTime? until,
    bool neverEnds = false,
    bool? clampToMonthEnd,
  }) => SmartRecurrenceRule(
    frequency: frequency ?? this.frequency,
    interval: interval ?? this.interval,
    weekdays: weekdays ?? this.weekdays,
    count: neverEnds || until != null ? null : count ?? this.count,
    until: neverEnds || count != null ? null : until ?? this.until,
    clampToMonthEnd: clampToMonthEnd ?? this.clampToMonthEnd,
  );

  @override
  bool operator ==(Object other) =>
      other is SmartRecurrenceRule &&
      other.frequency == frequency &&
      other.interval == interval &&
      setEquals(other.weekdays, weekdays) &&
      other.count == count &&
      other.until == until &&
      other.clampToMonthEnd == clampToMonthEnd;

  @override
  int get hashCode => Object.hash(
    frequency,
    interval,
    Object.hashAllUnordered(weekdays),
    count,
    until,
    clampToMonthEnd,
  );

  @override
  String toString() => 'SmartRecurrenceRule(${toRRule()})';
}
