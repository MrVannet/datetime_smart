import '../localization/smart_localizations.dart';
import '../models/smart_date_constraints.dart';
import '../models/smart_date_range.dart';

/// Reasons a value can fail validation.
enum SmartDateError {
  /// No value was given.
  required,

  /// The text is not a valid date.
  invalid,

  /// Earlier than the minimum.
  tooEarly,

  /// Later than the maximum.
  tooLate,

  /// Disabled by a rule.
  unavailable,

  /// A range is shorter than allowed.
  rangeTooShort,

  /// A range is longer than allowed.
  rangeTooLong,
}

/// A custom rule: returns an error message, or null when valid.
typedef SmartDateRule = String? Function(DateTime date);

/// Validates dates and ranges against constraints and custom rules.
class SmartDateValidator {
  /// Creates a validator.
  const SmartDateValidator({
    this.constraints,
    this.isRequired = false,
    this.minDays,
    this.maxDays,
    this.rules = const [],
  });

  /// Bounds and disabled dates.
  final SmartDateConstraints? constraints;

  /// Whether null is an error.
  final bool isRequired;

  /// Fewest days in a range, counting both ends.
  final int? minDays;

  /// Most days in a range, counting both ends.
  final int? maxDays;

  /// Extra rules, run in order after the built-in ones.
  final List<SmartDateRule> rules;

  /// Checks [date] against the built-in rules.
  SmartDateError? check(DateTime? date) {
    if (date == null) return isRequired ? SmartDateError.required : null;
    final c = constraints;
    if (c == null || c.isSelectable(date)) return null;
    if (c.isInBounds(date)) return SmartDateError.unavailable;
    return date.isBefore(c.firstDate)
        ? SmartDateError.tooEarly
        : SmartDateError.tooLate;
  }

  /// Checks [range] against the built-in rules.
  SmartDateError? checkRange(SmartDateRange? range) {
    if (range == null) return isRequired ? SmartDateError.required : null;
    if (minDays != null && range.dayCount < minDays!) {
      return SmartDateError.rangeTooShort;
    }
    if (maxDays != null && range.dayCount > maxDays!) {
      return SmartDateError.rangeTooLong;
    }
    return check(range.start) ?? check(range.end);
  }

  /// A localized message for [date], or null when it is valid.
  ///
  /// The signature matches [FormField] validators after binding [strings].
  String? validate(
    DateTime? date, [
    SmartDateTimeLocalizations strings = const SmartDateTimeLocalizationsEn(),
  ]) {
    final error = check(date);
    if (error != null) return message(error, strings);
    return date == null ? null : _runRules(date);
  }

  /// A localized message for [range], or null when it is valid.
  String? validateRange(
    SmartDateRange? range, [
    SmartDateTimeLocalizations strings = const SmartDateTimeLocalizationsEn(),
  ]) {
    final error = checkRange(range);
    if (error != null) return message(error, strings);
    return range == null
        ? null
        : _runRules(range.start) ?? _runRules(range.end);
  }

  String? _runRules(DateTime date) {
    for (final rule in rules) {
      final message = rule(date);
      if (message != null) return message;
    }
    return null;
  }

  /// The localized text for [error].
  String message(SmartDateError error, SmartDateTimeLocalizations l) =>
      switch (error) {
        SmartDateError.required => l.errorRequired,
        SmartDateError.invalid => l.errorInvalidDate,
        SmartDateError.tooEarly => l.errorTooEarly(
          l.formatDate(constraints!.firstDate),
        ),
        SmartDateError.tooLate => l.errorTooLate(
          l.formatDate(constraints!.lastDate),
        ),
        SmartDateError.unavailable => l.errorUnavailable,
        SmartDateError.rangeTooShort => l.errorRangeTooShort(minDays!),
        SmartDateError.rangeTooLong => l.errorRangeTooLong(maxDays!),
      };
}
