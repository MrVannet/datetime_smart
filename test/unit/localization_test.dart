import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Lao extends SmartDateTimeLocalizationsEn {
  const _Lao();
  @override
  String get localeName => 'lo';
  @override
  String get today => 'ມື້ນີ້';
}

/// Every string of a language, to prove that nothing is missing.
List<String> allStrings(SmartDateTimeLocalizations l) => [
  ...l.months,
  ...l.standaloneMonths,
  ...l.shortMonths,
  ...l.weekdays,
  ...l.shortWeekdays,
  ...l.narrowWeekdays,
  l.am,
  l.pm,
  l.today,
  l.yesterday,
  l.tomorrow,
  l.now,
  l.confirm,
  l.cancel,
  l.clear,
  l.selectDate,
  l.selectDates,
  l.selectDateRange,
  l.selectTime,
  l.selectDateTime,
  l.selectDuration,
  l.selectMonth,
  l.selectYear,
  l.selectTimezone,
  l.selectBirthday,
  l.date,
  l.time,
  l.startDate,
  l.endDate,
  l.checkIn,
  l.checkOut,
  l.previousMonth,
  l.nextMonth,
  l.previousWeek,
  l.nextWeek,
  l.previousYear,
  l.nextYear,
  l.day,
  l.month,
  l.year,
  l.hour,
  l.minute,
  l.second,
  l.selected,
  l.unavailable,
  l.search,
  l.noResults,
  l.noEvents,
  l.allDay,
  l.start,
  l.pause,
  l.resume,
  l.reset,
  l.lap,
  l.skip,
  l.completed,
  l.less,
  l.more,
  l.localTime,
  l.daylightSaving,
  l.repeatEvery,
  l.repeatOn,
  l.ends,
  l.never,
  l.onDate,
  l.after,
  l.nextDates,
  l.errorRequired,
  l.errorInvalidDate,
  l.errorUnavailable,
  l.justNow,
  l.errorTooEarly('1'),
  l.errorTooLate('1'),
  l.errorRangeTooShort(2),
  l.errorRangeTooLong(2),
  l.nights(2),
  l.days(1),
  l.selectedCount(2),
  l.events(2),
  l.age(2),
  l.occurrences(2),
  l.results(2),
  for (final r in SmartQuickRange.values) l.quickRange(r),
  for (final f in SmartRecurrenceFrequency.values) l.frequencyUnit(f, 1),
  for (final f in SmartRecurrenceFrequency.values) l.frequencyUnit(f, 2),
  for (final p in SmartPomodoroPhase.values) l.pomodoroPhase(p),
  for (final u in SmartRelativeUnit.values) ...[
    l.relativeUnit(u, 1, isFuture: false),
    l.relativeUnit(u, 2, isFuture: true),
  ],
];

void main() {
  const en = SmartDateTimeLocalizationsEn();
  const km = SmartDateTimeLocalizationsKm();

  test('both languages are complete', () {
    for (final l in [en, km]) {
      final strings = allStrings(l);
      expect(strings.every((s) => s.trim().isNotEmpty), isTrue);
      expect(l.months, hasLength(12));
      expect(l.weekdays, hasLength(7));
    }
  });

  test('Khmer strings contain no Latin letters', () {
    final latin = RegExp('[A-Za-z]');
    expect(allStrings(km).where(latin.hasMatch), isEmpty);
  });

  test('Khmer digits are optional and reversible', () {
    const native = SmartDateTimeLocalizationsKm(nativeDigits: true);
    expect(km.number(2025), '2025');
    expect(native.number(7, width: 2), '០៧');
    expect(native.normalizeDigits('០១២៣៤៥៦៧៨៩'), '0123456789');
    expect(en.normalizeDigits('12'), '12');
    expect(
      native.formatFullDate(DateTime(2025, 1, 5)),
      'ថ្ងៃអាទិត្យ ទី៥ ខែមករា ឆ្នាំ២០២៥',
    );
  });

  test('times and relative days', () {
    final t = DateTime(2025, 1, 5, 15, 4);
    expect(en.formatTime(t), '3:04 PM');
    expect(en.formatTime(t, use24Hour: true), '15:04');
    expect(km.formatTime(t), '3:04 ល្ងាច');
    expect(en.relativeDay(t, t), 'Today');
    expect(en.relativeDay(t.addDays(1), t), 'Tomorrow');
    expect(en.relativeDay(t.addDays(-1), t), 'Yesterday');
    expect(en.relativeDay(t.addDays(5), t), '10 Jan 2025');
  });

  test('custom languages can be registered', () {
    expect(SmartDateTimeLocalizations.isRegistered('lo'), isFalse);
    SmartDateTimeLocalizations.register(
      'lo',
      ({required nativeDigits}) => const _Lao(),
    );
    expect(SmartDateTimeLocalizations.lookupTag('lo-LA').today, 'ມື້ນີ້');
    expect(SmartDateTimeLocalizations.isRegistered('lo_LA'), isTrue);
  });

  test('other languages get intl names and digits', () {
    final ar = SmartDateTimeLocalizations.lookupTag('ar', nativeDigits: true);
    expect(ar.months.first, 'يناير');
    final fr = SmartDateTimeLocalizations.lookupTag('fr');
    expect(fr.weekdays.first, 'lundi');
    expect(fr.shortWeekdays, hasLength(7));
    expect(fr.narrowWeekdays, hasLength(7));
    expect(fr.shortMonths, hasLength(12));
    expect(fr.standaloneMonths, hasLength(12));
    expect(fr.localeName, 'fr');
    expect((fr.am, fr.pm), ('AM', 'PM'));
    // en-US is registered as "en"; intl's Hebrew week starts on Sunday.
    expect(
      SmartDateTimeLocalizations.lookupTag('he').firstDayOfWeek,
      DateTime.sunday,
    );
  });

  test('delegate', () async {
    const delegate = SmartDateTimeLocalizationsDelegate(nativeDigits: true);
    expect(delegate.isSupported(const Locale('zz')), isTrue);
    final loaded = await delegate.load(const Locale('km'));
    expect(loaded.number(1), '១');
    expect(
      delegate.shouldReload(const SmartDateTimeLocalizationsDelegate()),
      isTrue,
    );
  });
}
