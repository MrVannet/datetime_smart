import 'package:flutter/widgets.dart';

/// An entry shown in calendars and the agenda timeline.
@immutable
class SmartCalendarEvent {
  /// Creates an event. Omit [end] for an event without a duration.
  const SmartCalendarEvent({
    required this.title,
    required this.start,
    this.end,
    this.description,
    this.color,
    this.icon,
    this.isAllDay = false,
  });

  /// Short name.
  final String title;

  /// When the event begins.
  final DateTime start;

  /// When the event ends.
  final DateTime? end;

  /// Optional second line.
  final String? description;

  /// Marker colour; the theme's primary colour when null.
  final Color? color;

  /// Optional icon.
  final IconData? icon;

  /// Whether the time of day is irrelevant.
  final bool isAllDay;
}
