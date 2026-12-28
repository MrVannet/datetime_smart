import '../enums/smart_enums.dart';
import 'smart_date_parser.dart';

/// Conversions between [DateTime] and Unix or ISO 8601 timestamps.
///
/// Numeric units are always explicit: guessing seconds or milliseconds from
/// the magnitude of a number is unreliable.
abstract final class SmartTimestamp {
  /// Converts a Unix [value] in [unit] to a date.
  ///
  /// Returns a UTC value if [isUtc] is true, a local one otherwise.
  static DateTime fromUnix(
    int value,
    SmartTimestampUnit unit, {
    bool isUtc = true,
  }) => switch (unit) {
    SmartTimestampUnit.seconds => DateTime.fromMillisecondsSinceEpoch(
      value * 1000,
      isUtc: isUtc,
    ),
    SmartTimestampUnit.milliseconds => DateTime.fromMillisecondsSinceEpoch(
      value,
      isUtc: isUtc,
    ),
    SmartTimestampUnit.microseconds => DateTime.fromMicrosecondsSinceEpoch(
      value,
      isUtc: isUtc,
    ),
  };

  /// Converts [date] to a Unix timestamp in [unit], rounding down.
  static int toUnix(DateTime date, SmartTimestampUnit unit) => switch (unit) {
    SmartTimestampUnit.seconds => (date.millisecondsSinceEpoch / 1000).floor(),
    SmartTimestampUnit.milliseconds => date.millisecondsSinceEpoch,
    SmartTimestampUnit.microseconds => date.microsecondsSinceEpoch,
  };

  static final RegExp _iso = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2})(?:[.,]\d{1,9})?)?'
    r'(?:Z|[+-](\d{2}):?(\d{2}))?)?$',
  );

  /// Parses an extended ISO 8601 date or date-time.
  ///
  /// Unlike [DateTime.parse], impossible values such as `2025-02-30` or
  /// `25:00` are rejected with a [FormatException] instead of rolling over.
  /// Values with an offset or `Z` are returned in UTC, others as local.
  static DateTime parseIso8601(String input) {
    final match = _iso.firstMatch(input.trim());
    if (match == null) throw FormatException('Not an ISO 8601 date', input);
    int part(int group) => int.parse(match.group(group) ?? '0');
    if (!SmartDateParser.isValidDate(part(1), part(2), part(3)) ||
        part(4) > 23 ||
        part(5) > 59 ||
        part(6) > 59 ||
        part(7) > 23 ||
        part(8) > 59) {
      throw FormatException('Date or time out of range', input);
    }
    return DateTime.parse(input.trim());
  }

  /// Like [parseIso8601] but returns null for invalid input.
  static DateTime? tryParseIso8601(String? input) {
    if (input == null) return null;
    try {
      return parseIso8601(input);
    } on FormatException {
      return null;
    }
  }
}
