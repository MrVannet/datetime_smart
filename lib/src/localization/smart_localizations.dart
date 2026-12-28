import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart' as intl_data;
import 'package:intl/date_symbols.dart' as intl_symbols;
import 'package:intl/intl.dart' as intl;

import '../core/calendar_math.dart';
import '../enums/smart_enums.dart';
import '../formatters/smart_date_formatter.dart';
import '../models/smart_quick_range.dart';

part 'smart_localizations_en.dart';
part 'smart_localizations_intl.dart';
part 'smart_localizations_km.dart';

/// Builds strings for one language.
typedef SmartLocalizationsFactory = SmartDateTimeLocalizations Function({
  required bool nativeDigits,
});

/// Units used by relative time.
enum SmartRelativeUnit {
  /// Minutes.
  minute,

  /// Hours.
  hour,

  /// Days.
  day,

  /// Weeks.
  week,

  /// Months.
  month,

  /// Years.
  year,
}

/// Every string and format used by the package.
///
/// English and Khmer are built in. To add a language, extend this class (or
/// [SmartDateTimeLocalizationsEn] to translate gradually) and pass it to
/// [register]. Unregistered languages known to `package:intl` get translated
/// month and weekday names with English labels.
@immutable
abstract class SmartDateTimeLocalizations {
  /// Creates localized strings.
  const SmartDateTimeLocalizations({this.nativeDigits = false});

  static final Map<String, SmartLocalizationsFactory> _registry = {
    'en': ({required nativeDigits}) => const SmartDateTimeLocalizationsEn(),
    'km': ({required nativeDigits}) =>
        SmartDateTimeLocalizationsKm(nativeDigits: nativeDigits),
  };

  /// A delegate using ASCII digits.
  static const LocalizationsDelegate<SmartDateTimeLocalizations> delegate =
      SmartDateTimeLocalizationsDelegate();

  /// Locales with complete built-in translations.
  static const List<Locale> supportedLocales = [Locale('en'), Locale('km')];

  /// Adds or replaces the strings of a language.
  ///
  /// [languageTag] is a language code such as `fr`, or a full tag such as
  /// `pt-BR`, which is preferred over the bare language code.
  static void register(String languageTag, SmartLocalizationsFactory factory) =>
      _registry[_normalize(languageTag)] = factory;

  static String _normalize(String tag) => tag.replaceAll('_', '-');

  static SmartLocalizationsFactory? _factory(String tag) {
    final normalized = _normalize(tag);
    return _registry[normalized] ?? _registry[normalized.split('-').first];
  }

  /// Whether [languageTag] has its own strings.
  static bool isRegistered(String languageTag) => _factory(languageTag) != null;

  /// Strings for a language tag; English when null or unknown.
  static SmartDateTimeLocalizations lookupTag(
    String? languageTag, {
    bool nativeDigits = false,
  }) {
    if (languageTag == null) return const SmartDateTimeLocalizationsEn();
    return _factory(languageTag)?.call(nativeDigits: nativeDigits) ??
        SmartDateTimeLocalizationsIntl.tryCreate(
          languageTag,
          nativeDigits: nativeDigits,
        ) ??
        const SmartDateTimeLocalizationsEn();
  }

  /// Strings for [context], or for [locale] when given.
  ///
  /// Falls back to the ambient locale if no delegate is installed.
  static SmartDateTimeLocalizations of(BuildContext context, {Locale? locale}) {
    final ambient = Localizations.of<SmartDateTimeLocalizations>(
      context,
      SmartDateTimeLocalizations,
    );
    final wanted =
        locale ??
        (ambient == null ? Localizations.maybeLocaleOf(context) : null);
    if (wanted == null) return ambient ?? const SmartDateTimeLocalizationsEn();
    if (ambient != null && ambient.localeName == wanted.toLanguageTag()) {
      return ambient;
    }
    return lookupTag(
      wanted.toLanguageTag(),
      nativeDigits: ambient?.nativeDigits ?? false,
    );
  }

  /// Whether numbers use [zeroDigit]'s numeral system.
  final bool nativeDigits;

  /// Language tag of these strings.
  String get localeName;

  /// First of ten consecutive digits in the language's own numerals.
  String get zeroDigit => '0';

  /// Default first weekday, 1 (Monday) to 7 (Sunday).
  int get firstDayOfWeek => DateTime.monday;

  // ---- Names -------------------------------------------------------------

  /// Full month names, January first.
  List<String> get months;

  /// Month names used without a day; same as [months] in many languages.
  List<String> get standaloneMonths => months;

  /// Abbreviated month names.
  List<String> get shortMonths;

  /// Full weekday names, Monday first.
  List<String> get weekdays;

  /// Abbreviated weekday names, Monday first.
  List<String> get shortWeekdays;

  /// One-letter weekday names, Monday first.
  List<String> get narrowWeekdays;

  /// Before noon.
  String get am;

  /// After noon.
  String get pm;

  // ---- Patterns ----------------------------------------------------------

  /// Medium date pattern.
  String get datePattern => 'd MMM y';

  /// Long date pattern, also read by screen readers.
  String get fullDatePattern => 'EEEE, d MMMM y';

  /// Month heading pattern.
  String get monthYearPattern => 'LLLL y';

  /// 12-hour time pattern.
  String get time12Pattern => 'h:mm a';

  /// 24-hour time pattern.
  String get time24Pattern => 'HH:mm';

  // ---- Labels ------------------------------------------------------------

  /// The current day.
  String get today;

  /// The previous day.
  String get yesterday;

  /// The next day.
  String get tomorrow;

  /// The present moment.
  String get now;

  /// Accepts a selection.
  String get confirm;

  /// Dismisses without a selection.
  String get cancel;

  /// Removes a value.
  String get clear;

  /// Date picker title.
  String get selectDate;

  /// Multi-date picker title.
  String get selectDates;

  /// Range picker title.
  String get selectDateRange;

  /// Time picker title.
  String get selectTime;

  /// Date-time picker title.
  String get selectDateTime;

  /// Duration picker title.
  String get selectDuration;

  /// Month picker title.
  String get selectMonth;

  /// Year picker title.
  String get selectYear;

  /// Timezone picker title.
  String get selectTimezone;

  /// Birthday picker title.
  String get selectBirthday;

  /// Date tab.
  String get date;

  /// Time tab.
  String get time;

  /// Range start.
  String get startDate;

  /// Range end.
  String get endDate;

  /// Booking start.
  String get checkIn;

  /// Booking end.
  String get checkOut;

  /// Tooltip.
  String get previousMonth;

  /// Tooltip.
  String get nextMonth;

  /// Tooltip.
  String get previousWeek;

  /// Tooltip.
  String get nextWeek;

  /// Tooltip.
  String get previousYear;

  /// Tooltip.
  String get nextYear;

  /// Unit label.
  String get day;

  /// Unit label.
  String get month;

  /// Unit label.
  String get year;

  /// Unit label.
  String get hour;

  /// Unit label.
  String get minute;

  /// Unit label.
  String get second;

  /// Semantics state of a chosen item.
  String get selected;

  /// Semantics state and label of a disabled item.
  String get unavailable;

  /// Search hint.
  String get search;

  /// Empty search result.
  String get noResults;

  /// Empty agenda.
  String get noEvents;

  /// Event without a time.
  String get allDay;

  /// Starts a timer.
  String get start;

  /// Pauses a timer.
  String get pause;

  /// Resumes a timer.
  String get resume;

  /// Resets a timer.
  String get reset;

  /// Records a lap.
  String get lap;

  /// Skips a pomodoro phase.
  String get skip;

  /// A finished timer.
  String get completed;

  /// World clock column: the zone of the device.
  String get localTime;

  /// Daylight saving time marker.
  String get daylightSaving;

  /// Label of the timezone search result count.
  String results(int count);

  /// Heatmap legend start.
  String get less;

  /// Heatmap legend end.
  String get more;

  /// Recurrence section.
  String get repeatEvery;

  /// Recurrence section.
  String get repeatOn;

  /// Recurrence section.
  String get ends;

  /// Recurrence end option.
  String get never;

  /// Recurrence end option: on a date.
  String get onDate;

  /// Recurrence end option: after a count.
  String get after;

  /// Recurrence preview heading.
  String get nextDates;

  // ---- Errors ------------------------------------------------------------

  /// A missing value.
  String get errorRequired;

  /// Unparseable text.
  String get errorInvalidDate;

  /// A disabled date.
  String get errorUnavailable;

  /// Before the minimum, already formatted.
  String errorTooEarly(String minimum);

  /// After the maximum, already formatted.
  String errorTooLate(String maximum);

  /// Range shorter than [days].
  String errorRangeTooShort(int days);

  /// Range longer than [days].
  String errorRangeTooLong(int days);

  // ---- Phrases -----------------------------------------------------------

  /// Less than a minute away.
  String get justNow;

  /// A past or future distance, such as "3 days ago".
  String relativeUnit(
    SmartRelativeUnit unit,
    int count, {
    required bool isFuture,
  });

  /// A number of nights.
  String nights(int count);

  /// A number of days.
  String days(int count);

  /// A number of selected dates.
  String selectedCount(int count);

  /// A number of events.
  String events(int count);

  /// An age in years.
  String age(int years);

  /// A number of occurrences.
  String occurrences(int count);

  /// Name of a preset range.
  String quickRange(SmartQuickRange range);

  /// Name of a recurrence unit for [interval].
  String frequencyUnit(SmartRecurrenceFrequency frequency, int interval);

  /// Name of a pomodoro phase.
  String pomodoroPhase(SmartPomodoroPhase phase);

  // ---- Helpers -----------------------------------------------------------

  /// Replaces ASCII digits when [nativeDigits] is set.
  String localizeDigits(String text) {
    final zero = zeroDigit.codeUnitAt(0);
    if (!nativeDigits || zero == 0x30) return text;
    return String.fromCharCodes(
      text.codeUnits.map(
        (unit) => unit >= 0x30 && unit <= 0x39 ? unit - 0x30 + zero : unit,
      ),
    );
  }

  /// Replaces native digits with ASCII digits.
  String normalizeDigits(String text) {
    final zero = zeroDigit.codeUnitAt(0);
    if (zero == 0x30) return text;
    return String.fromCharCodes(
      text.codeUnits.map(
        (unit) => unit >= zero && unit <= zero + 9 ? unit - zero + 0x30 : unit,
      ),
    );
  }

  /// Formats an integer, padded to [width] digits.
  String number(int value, {int width = 1}) =>
      localizeDigits(value.toString().padLeft(width, '0'));

  /// Formats [date] with a CLDR [pattern].
  String format(DateTime date, String pattern) =>
      SmartDateFormatter.formatWith(date, pattern, this);

  /// Formats a medium date.
  String formatDate(DateTime date) => format(date, datePattern);

  /// Formats a long date.
  String formatFullDate(DateTime date) => format(date, fullDatePattern);

  /// Formats a time of day.
  String formatTime(DateTime time, {bool use24Hour = false}) =>
      format(time, use24Hour ? time24Pattern : time12Pattern);

  /// Today, tomorrow or yesterday if applicable, otherwise a medium date.
  String relativeDay(DateTime date, DateTime today) =>
      switch (SmartCalendarMath.daysBetween(today, date)) {
        0 => this.today,
        1 => tomorrow,
        -1 => yesterday,
        _ => formatDate(date),
      };

  /// Describes [date] relative to [now].
  ///
  /// Under 24 hours apart, elapsed time is used. Beyond that, calendar days
  /// are, so "yesterday" always means the previous date.
  String relativeTime(DateTime date, DateTime now) {
    final difference = now.difference(date);
    final isFuture = difference.isNegative;
    final elapsed = difference.abs();
    String unit(SmartRelativeUnit unit, int count) =>
        relativeUnit(unit, count, isFuture: isFuture);

    if (elapsed.inMinutes < 1) return justNow;
    if (elapsed.inHours < 1) {
      return unit(SmartRelativeUnit.minute, elapsed.inMinutes);
    }
    if (elapsed.inHours < 24) {
      return unit(SmartRelativeUnit.hour, elapsed.inHours);
    }
    final days = SmartCalendarMath.daysBetween(date, now).abs();
    if (days <= 1) return isFuture ? tomorrow : yesterday;
    if (days < 7) return unit(SmartRelativeUnit.day, days);
    if (days < 30) return unit(SmartRelativeUnit.week, days ~/ 7);
    if (days < 365) {
      return unit(SmartRelativeUnit.month, (days ~/ 30).clamp(1, 11));
    }
    return unit(SmartRelativeUnit.year, days ~/ 365);
  }
}

/// Loads [SmartDateTimeLocalizations] for an app.
class SmartDateTimeLocalizationsDelegate
    extends LocalizationsDelegate<SmartDateTimeLocalizations> {
  /// Creates a delegate.
  ///
  /// With [nativeDigits], languages with their own numerals use them: Khmer
  /// shows ០១២៣ instead of 0123.
  const SmartDateTimeLocalizationsDelegate({this.nativeDigits = false});

  /// Whether to use native numerals.
  final bool nativeDigits;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<SmartDateTimeLocalizations> load(Locale locale) => SynchronousFuture(
    SmartDateTimeLocalizations.lookupTag(
      locale.toLanguageTag(),
      nativeDigits: nativeDigits,
    ),
  );

  @override
  bool shouldReload(SmartDateTimeLocalizationsDelegate old) =>
      old.nativeDigits != nativeDigits;
}
