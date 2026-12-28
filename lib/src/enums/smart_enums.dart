/// Visual design styles supported by every DateTime Smart component.
enum SmartDateTimeStyle {
  /// Cupertino on iOS and macOS, Material 3 everywhere else.
  adaptive,

  /// Flat surfaces, thin outlines and restrained colour.
  minimal,

  /// Translucent, blurred surfaces inspired by Liquid Glass.
  ///
  /// This is a Flutter-drawn approximation, not Apple's native material.
  liquidGlass,

  /// Material 3 Expressive-inspired shapes using the ambient `ColorScheme`.
  material3,

  /// iOS-inspired grouped surfaces.
  cupertino,

  /// Pure black surfaces for OLED panels. Always dark.
  oled,

  /// Soft, raised (neumorphic-like) surfaces.
  soft,

  /// Greyscale only.
  monochrome,

  /// Cool, desaturated blue-grey palette.
  nordic,

  /// Gradient surfaces and selection indicators.
  gradient,
}

/// How a picker opened with a `show` method is presented.
enum SmartPresentation {
  /// Bottom sheet on compact widths, dialog otherwise.
  adaptive,

  /// A centred modal dialog.
  dialog,

  /// A modal sheet attached to the bottom edge.
  bottomSheet,

  /// A full-screen route.
  fullscreen,

  /// Embedded in place.
  ///
  /// Form fields expand the picker beneath themselves. A `show` method has no
  /// place to embed into, so it treats this like [adaptive]; put the picker
  /// widget directly in your layout instead.
  inline,

  /// A floating panel anchored to the widget that opened it.
  popover,
}

/// How a calendar reacts to taps.
enum SmartCalendarSelectionMode {
  /// Taps are reported but nothing is selected.
  none,

  /// One date.
  single,

  /// Any number of dates.
  multiple,

  /// A start and an end date.
  range,
}

/// The zoom level of a calendar.
enum SmartCalendarView {
  /// Days of a month.
  day,

  /// Months of a year.
  month,

  /// A grid of years.
  year,
}

/// Input method of a date picker.
enum SmartDatePickerMode {
  /// A month grid.
  calendar,

  /// Day, month and year wheels.
  wheel,
}

/// Input method of a time picker.
enum SmartTimePickerMode {
  /// A draggable clock face.
  analog,

  /// Large digits with step buttons.
  digital,

  /// Snapping wheels.
  wheel,
}

/// Explicit unit of a numeric Unix timestamp.
enum SmartTimestampUnit {
  /// 10^0 s.
  seconds,

  /// 10^-3 s.
  milliseconds,

  /// 10^-6 s.
  microseconds,
}

/// How often a recurrence repeats.
enum SmartRecurrenceFrequency {
  /// Every n days.
  daily,

  /// Every n weeks.
  weekly,

  /// Every n months.
  monthly,

  /// Every n years.
  yearly,
}

/// Life-cycle state of a timer controller.
enum SmartTimerStatus {
  /// Not started, or reset.
  idle,

  /// Running.
  running,

  /// Paused with progress retained.
  paused,

  /// Reached zero.
  completed,
}

/// Phases of a pomodoro session.
enum SmartPomodoroPhase {
  /// Work interval.
  focus,

  /// Break between focus intervals.
  shortBreak,

  /// Break after a full set of focus intervals.
  longBreak,
}
