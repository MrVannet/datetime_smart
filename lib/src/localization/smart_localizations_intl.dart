part of 'smart_localizations.dart';

/// English labels with month, weekday and digit data from `package:intl`.
///
/// Used automatically for languages without registered strings. Extend it to
/// translate the labels of another language.
class SmartDateTimeLocalizationsIntl extends SmartDateTimeLocalizationsEn {
  const SmartDateTimeLocalizationsIntl._(this._symbols, {super.nativeDigits});

  final intl_symbols.DateSymbols _symbols;
  static bool _ready = false;

  /// Creates strings for [languageTag], or null if intl has no data for it.
  static SmartDateTimeLocalizationsIntl? tryCreate(
    String languageTag, {
    bool nativeDigits = false,
  }) {
    if (!_ready) {
      // The data is compiled in, so this completes synchronously.
      intl_data.initializeDateFormatting().ignore();
      _ready = true;
    }
    final locale = intl.Intl.verifiedLocale(
      languageTag.replaceAll('-', '_'),
      intl.DateFormat.localeExists,
      onFailure: (_) => null,
    );
    if (locale == null) return null;
    return SmartDateTimeLocalizationsIntl._(
      intl.DateFormat(null, locale).dateSymbols,
      nativeDigits: nativeDigits,
    );
  }

  // intl lists weekdays from Sunday.
  static List<String> _mondayFirst(List<String> names) => [
    ...names.skip(1),
    names.first,
  ];

  @override
  String get localeName => _symbols.NAME.replaceAll('_', '-');

  @override
  String get zeroDigit => _symbols.ZERODIGIT ?? '0';

  @override
  int get firstDayOfWeek => _symbols.FIRSTDAYOFWEEK + 1;

  @override
  List<String> get months => _symbols.MONTHS;

  @override
  List<String> get standaloneMonths => _symbols.STANDALONEMONTHS;

  @override
  List<String> get shortMonths => _symbols.SHORTMONTHS;

  @override
  List<String> get weekdays => _mondayFirst(_symbols.WEEKDAYS);

  @override
  List<String> get shortWeekdays => _mondayFirst(_symbols.SHORTWEEKDAYS);

  @override
  List<String> get narrowWeekdays => _mondayFirst(_symbols.NARROWWEEKDAYS);

  @override
  String get am => _symbols.AMPMS.first;

  @override
  String get pm => _symbols.AMPMS.last;
}
