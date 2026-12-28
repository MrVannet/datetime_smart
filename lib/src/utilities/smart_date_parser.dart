import '../core/calendar_math.dart';
import '../formatters/date_pattern.dart';
import '../localization/smart_localizations.dart';

/// Strict date parsing with CLDR patterns.
abstract final class SmartDateParser {
  /// Whether [year]-[month]-[day] is a real calendar date.
  static bool isValidDate(int year, int month, int day) =>
      month >= 1 &&
      month <= 12 &&
      day >= 1 &&
      day <= SmartCalendarMath.daysInMonth(year, month);

  /// Parses [input] with [pattern] and rejects anything that does not match
  /// exactly, including impossible dates such as 31/02/2025.
  ///
  /// Two-digit fields such as `dd` need exactly two digits; single-letter
  /// fields accept one or more. `yy` maps to 1970–2069. Digits may be ASCII or
  /// the native digits of [locale]. Throws a [FormatException] on failure.
  ///
  /// Supported fields: `y M L d E c a H h K k m s S`.
  static DateTime parse(
    String input,
    String pattern, {
    String? locale,
    bool isUtc = false,
  }) {
    final l = SmartDateTimeLocalizations.lookupTag(locale);
    final text = l.normalizeDigits(input);
    Never fail(String message) => throw FormatException(message, input);

    var position = 0;
    int? year;
    int? month;
    int? day;
    int? weekday;
    int? hour24;
    int? hour12;
    bool? isPm;
    var minute = 0;
    var second = 0;
    var micros = 0;

    int digits(int width, {int max = 9}) {
      final start = position;
      final limit = width >= 2 ? width : max;
      while (position < text.length &&
          position - start < limit &&
          _isDigit(text.codeUnitAt(position))) {
        position++;
      }
      final length = position - start;
      if (length == 0 || (width >= 2 && length != width)) {
        fail('Expected ${width >= 2 ? '$width digits' : 'a number'}');
      }
      return int.parse(text.substring(start, position));
    }

    int name(List<String> names) {
      var best = -1;
      final rest = text.substring(position).toLowerCase();
      for (var i = 0; i < names.length; i++) {
        if (rest.startsWith(names[i].toLowerCase()) &&
            (best < 0 || names[i].length > names[best].length)) {
          best = i;
        }
      }
      if (best < 0) fail('Unknown name');
      position += names[best].length;
      return best;
    }

    for (final token in tokenizeDatePattern(pattern)) {
      if (!token.isField) {
        if (!text.startsWith(token.text, position)) {
          fail('Expected "${token.text}"');
        }
        position += token.text.length;
        continue;
      }
      final width = token.width;
      switch (token.letter) {
        case 'y':
          final value = digits(width, max: 4);
          year = width == 2 ? value + (value < 70 ? 2000 : 1900) : value;
        case 'M' || 'L':
          month = switch (width) {
            1 || 2 => digits(width, max: 2),
            3 => name(l.shortMonths) + 1,
            _ => name(token.letter == 'L' ? l.standaloneMonths : l.months) + 1,
          };
        case 'd':
          day = digits(width, max: 2);
        case 'E' || 'c':
          weekday = name(width == 4 ? l.weekdays : l.shortWeekdays) + 1;
        case 'a':
          isPm = name([l.am, l.pm]) == 1;
        case 'H':
          hour24 = digits(width, max: 2);
        case 'k':
          final value = digits(width, max: 2);
          if (value < 1 || value > 24) fail('Hour out of range');
          hour24 = value % 24;
        case 'h':
          final value = digits(width, max: 2);
          if (value < 1 || value > 12) fail('Hour out of range');
          hour12 = value % 12;
        case 'K':
          hour12 = digits(width, max: 2);
          if (hour12 > 11) fail('Hour out of range');
        case 'm':
          minute = digits(width, max: 2);
        case 's':
          second = digits(width, max: 2);
        case 'S':
          final start = position;
          digits(width, max: 6);
          micros = int.parse(
            text.substring(start, position).padRight(6, '0').substring(0, 6),
          );
        default:
          fail('Unsupported field "${token.text}"');
      }
    }
    if (position != text.length) fail('Unexpected trailing text');

    if (hour12 != null && isPm == null) fail('Missing AM/PM');
    final hour = hour24 ?? (hour12 ?? 0) + (isPm ?? false ? 12 : 0);
    if (hour > 23 || minute > 59 || second > 59) fail('Time out of range');
    final y = year ?? 1970;
    final m = month ?? 1;
    final d = day ?? 1;
    if (!isValidDate(y, m, d)) fail('No such calendar date');

    final result = isUtc
        ? DateTime.utc(y, m, d, hour, minute, second, 0, micros)
        : DateTime(y, m, d, hour, minute, second, 0, micros);
    if (weekday != null && result.weekday != weekday) {
      fail('Weekday does not match the date');
    }
    return result;
  }

  /// Like [parse], but returns null for null or invalid [input].
  static DateTime? tryParse(
    String? input,
    String pattern, {
    String? locale,
    bool isUtc = false,
  }) {
    if (input == null) return null;
    try {
      return parse(input, pattern, locale: locale, isUtc: isUtc);
    } on FormatException {
      return null;
    }
  }

  static bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;
}
