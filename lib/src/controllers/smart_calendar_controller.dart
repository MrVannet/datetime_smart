import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

import '../core/calendar_math.dart';
import '../enums/smart_enums.dart';
import '../models/smart_date_range.dart';

/// Dates selected in a calendar.
@immutable
class SmartCalendarSelection {
  SmartCalendarSelection._(Iterable<DateTime> dates, this.start, this.end)
    : dates = List.unmodifiable(dates),
      _keys = {for (final d in dates) _key(d)};

  /// Nothing selected.
  factory SmartCalendarSelection.none() =>
      SmartCalendarSelection._(const [], null, null);

  /// One date, or nothing when null.
  factory SmartCalendarSelection.single(DateTime? date) =>
      SmartCalendarSelection.multiple([?date]);

  /// Several dates; duplicates are dropped and the rest sorted.
  factory SmartCalendarSelection.multiple(Iterable<DateTime> dates) {
    final unique = {
      for (final d in dates) _key(d): SmartCalendarMath.dateOnly(d),
    };
    return SmartCalendarSelection._(unique.values.toList()..sort(), null, null);
  }

  /// A range; [end] is null while the user is still choosing it.
  factory SmartCalendarSelection.range(DateTime? start, [DateTime? end]) =>
      SmartCalendarSelection._(
        const [],
        start == null ? null : SmartCalendarMath.dateOnly(start),
        end == null ? null : SmartCalendarMath.dateOnly(end),
      );

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  /// Individually selected dates, sorted.
  final List<DateTime> dates;

  /// Range start.
  final DateTime? start;

  /// Range end.
  final DateTime? end;

  final Set<int> _keys;

  /// The first selected date.
  DateTime? get date => dates.firstOrNull ?? start;

  /// The completed range, if any.
  SmartDateRange? get range =>
      start == null || end == null ? null : SmartDateRange(start!, end!);

  /// Whether a range start is waiting for its end.
  bool get isPending => start != null && end == null;

  /// Whether [day] is a selected date or an end of the range.
  bool isSelected(DateTime day) =>
      _keys.contains(_key(day)) ||
      SmartCalendarMath.isSameDay(day, start) ||
      SmartCalendarMath.isSameDay(day, end);
}

/// Controls the visible month, zoom level and selection of a calendar.
class SmartCalendarController extends ChangeNotifier {
  /// Creates a controller.
  ///
  /// The visible month defaults to that of the selection, then of today.
  SmartCalendarController({
    DateTime? displayedMonth,
    SmartCalendarSelection? selection,
    this._view = SmartCalendarView.day,
  }) : _selection = selection ?? SmartCalendarSelection.none(),
       _month = _firstOfMonth(displayedMonth ?? selection?.date ?? clock.now());

  static DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month);

  DateTime _month;
  SmartCalendarView _view;
  SmartCalendarSelection _selection;

  /// First day of the visible month.
  DateTime get displayedMonth => _month;
  set displayedMonth(DateTime value) {
    final month = _firstOfMonth(value);
    if (month == _month) return;
    _month = month;
    notifyListeners();
  }

  /// Zoom level.
  SmartCalendarView get view => _view;
  set view(SmartCalendarView value) {
    if (value == _view) return;
    _view = value;
    notifyListeners();
  }

  /// Selected dates.
  SmartCalendarSelection get selection => _selection;
  set selection(SmartCalendarSelection value) {
    _selection = value;
    notifyListeners();
  }

  /// Shows the following month.
  void nextMonth() => displayedMonth = SmartCalendarMath.addMonths(_month, 1);

  /// Shows the preceding month.
  void previousMonth() =>
      displayedMonth = SmartCalendarMath.addMonths(_month, -1);

  /// Shows the month containing [date].
  void goTo(DateTime date) => displayedMonth = date;

  /// Clears the selection.
  void clear() => selection = SmartCalendarSelection.none();
}
