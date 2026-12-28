import '../core/calendar_math.dart';
import '../localization/smart_localizations.dart';
import 'date_pattern.dart';

/// Formats dates with CLDR patterns.
///
/// Languages registered with [SmartDateTimeLocalizations] (English and Khmer
/// by default) use their own names. Other languages use the names from
/// `package:intl`, loaded on first use. Parsed patterns are cached.
///
/// Supported fields: `y M L d E c a H h K k m s S D Q`.
abstract final class SmartDateFormatter {
  /// Formats [date] with [pattern] for the language tag [locale].
  static String format(
    DateTime date,
    String pattern, {
    String? locale,
    bool nativeDigits = false,
  }) => formatWith(
    date,
    pattern,
    SmartDateTimeLocalizations.lookupTag(locale, nativeDigits: nativeDigits),
  );

  /// Formats [date] with [pattern] using the names in [strings].
  static String formatWith(
    DateTime date,
    String pattern,
    SmartDateTimeLocalizations strings,
  ) {
    final out = StringBuffer();
    for (final token in tokenizeDatePattern(pattern)) {
      out.write(token.isField ? _field(date, token, strings) : token.text);
    }
    return strings.localizeDigits(out.toString());
  }

  static String _field(
    DateTime d,
    DatePatternToken token,
    SmartDateTimeLocalizations l,
  ) {
    final width = token.width;
    String number(int value) => value.toString().padLeft(width, '0');
    switch (token.letter) {
      case 'y':
        return width == 2
            ? (d.year % 100).toString().padLeft(2, '0')
            : number(d.year);
      case 'M' || 'L':
        return switch (width) {
          1 || 2 => number(d.month),
          3 => l.shortMonths[d.month - 1],
          4 when token.letter == 'L' => l.standaloneMonths[d.month - 1],
          4 => l.months[d.month - 1],
          _ => l.shortMonths[d.month - 1].substring(0, 1),
        };
      case 'd':
        return number(d.day);
      case 'E' || 'c':
        return switch (width) {
          <= 3 => l.shortWeekdays[d.weekday - 1],
          4 => l.weekdays[d.weekday - 1],
          _ => l.narrowWeekdays[d.weekday - 1],
        };
      case 'a':
        return d.hour < 12 ? l.am : l.pm;
      case 'H':
        return number(d.hour);
      case 'h':
        return number(d.hour % 12 == 0 ? 12 : d.hour % 12);
      case 'K':
        return number(d.hour % 12);
      case 'k':
        return number(d.hour == 0 ? 24 : d.hour);
      case 'm':
        return number(d.minute);
      case 's':
        return number(d.second);
      case 'S':
        final fraction = (d.millisecond * 1000 + d.microsecond)
            .toString()
            .padLeft(6, '0');
        return width <= 6
            ? fraction.substring(0, width)
            : fraction.padRight(width, '0');
      case 'D':
        return number(SmartCalendarMath.daysBetween(DateTime(d.year), d) + 1);
      case 'Q':
        final quarter = (d.month - 1) ~/ 3 + 1;
        return width < 3 ? number(quarter) : 'Q$quarter';
    }
    throw FormatException('Unsupported date field "${token.text}"');
  }
}
