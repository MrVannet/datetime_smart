import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_math.dart';
import '../../enums/smart_enums.dart';
import '../../localization/smart_localizations.dart';
import '../../models/smart_calendar_event.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';
import '../common/smart_surface.dart';

/// Events grouped by day along a vertical line, with a marker for now.
///
/// Rows are built lazily unless [shrinkWrap] is set.
class SmartAgendaTimeline extends StatelessWidget {
  /// Creates a timeline.
  const SmartAgendaTimeline({
    super.key,
    required this.events,
    this.onEventTap,
    this.eventBuilder,
    this.showDayHeaders = true,
    this.showNow = true,
    this.shrinkWrap = false,
    this.physics,
    this.showSurface = true,
    this.use24HourFormat,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  });

  /// Events in any order.
  final List<SmartCalendarEvent> events;

  /// Called when an event is tapped.
  final ValueChanged<SmartCalendarEvent>? onEventTap;

  /// Replaces the event card.
  final Widget Function(BuildContext context, SmartCalendarEvent event)?
  eventBuilder;

  /// Whether to show a heading per day.
  final bool showDayHeaders;

  /// Whether to mark the current time among today's events.
  final bool showNow;

  /// Sizes the list to its content instead of scrolling.
  final bool shrinkWrap;

  /// Scroll physics.
  final ScrollPhysics? physics;

  /// Whether to draw the style's container.
  final bool showSurface;

  /// Forces a 12- or 24-hour clock; the theme or system setting when null.
  final bool? use24HourFormat;

  /// Design style; inherited when null.
  final SmartDateTimeStyle? style;

  /// Language; inherited when null.
  final Locale? locale;

  /// Theme override; inherited when null.
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off; inherited when null.
  final bool? enableAnimation;

  /// Turns haptics on or off; inherited when null.
  final bool? enableHaptics;

  // Rows are day headers (DateTime), events, or the now marker (null).
  List<Object?> _rows(DateTime now) {
    final sorted = [...events]
      ..sort((a, b) {
        final day = SmartCalendarMath.daysBetween(b.start, a.start);
        if (day != 0) return day;
        if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
        return a.start.compareTo(b.start);
      });
    final rows = <Object?>[];
    DateTime? current;
    var nowPlaced = !showNow;
    for (final event in sorted) {
      final startsDay = !SmartCalendarMath.isSameDay(current, event.start);
      if (!nowPlaced &&
          startsDay &&
          SmartCalendarMath.isSameDay(current, now)) {
        rows.add(null);
        nowPlaced = true;
      }
      if (startsDay) {
        current = event.start;
        if (showDayHeaders) rows.add(SmartCalendarMath.dateOnly(event.start));
      }
      if (!nowPlaced &&
          !event.isAllDay &&
          SmartCalendarMath.isSameDay(event.start, now) &&
          event.start.isAfter(now)) {
        rows.add(null);
        nowPlaced = true;
      }
      rows.add(event);
    }
    if (!nowPlaced && SmartCalendarMath.isSameDay(current, now)) rows.add(null);
    return rows;
  }

  @override
  Widget build(BuildContext context) => SmartScope(
    style: style,
    locale: locale,
    theme: theme,
    enableAnimation: enableAnimation,
    enableHaptics: enableHaptics,
    child: Builder(
      builder: (context) {
        final scope = SmartScopeData.of(context);
        final now = clock.now();
        final rows = _rows(now);
        final use24Hour = use24HourFormat ?? scope.use24HourFormat;
        final Widget content;
        if (events.isEmpty) {
          content = Center(
            heightFactor: 1,
            child: Padding(
              padding: EdgeInsets.all(scope.style.tokens.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_available_rounded, color: scope.style.muted),
                  SizedBox(height: scope.style.tokens.spaceSm),
                  Text(scope.strings.noEvents, style: scope.style.caption),
                ],
              ),
            ),
          );
        } else {
          content = ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: shrinkWrap,
            physics:
                physics ??
                (shrinkWrap ? const NeverScrollableScrollPhysics() : null),
            itemCount: rows.length,
            itemBuilder: (context, index) => switch (rows[index]) {
              final DateTime day => _DayHeader(day: day, now: now),
              final SmartCalendarEvent event => _EventRow(
                event: event,
                use24Hour: use24Hour,
                onTap: onEventTap,
                builder: eventBuilder,
              ),
              _ => _NowRow(
                label: scope.strings.formatTime(now, use24Hour: use24Hour),
              ),
            },
          );
        }
        return showSurface ? SmartSurface(child: content) : content;
      },
    ),
  );
}

double _timeWidth(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(12) * 5.6;

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.now});

  final DateTime day;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    final l = SmartScope.stringsOf(context);
    final relative = l.relativeDay(day, now);
    final full = l.formatFullDate(day);
    final isRelative = relative != l.formatDate(day);
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: s.tokens.spaceSm),
        child: Text.rich(
          TextSpan(
            text: isRelative ? relative : full,
            style: s.text(15, weight: FontWeight.w700),
            children: [
              if (isRelative)
                TextSpan(
                  text: '  $full',
                  style: s.text(12, color: s.muted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({
    required this.event,
    required this.use24Hour,
    required this.onTap,
    required this.builder,
  });

  final SmartCalendarEvent event;
  final bool use24Hour;
  final ValueChanged<SmartCalendarEvent>? onTap;
  final Widget Function(BuildContext, SmartCalendarEvent)? builder;

  String _time(SmartDateTimeLocalizations l) {
    if (event.isAllDay) return l.allDay;
    final start = l.formatTime(event.start, use24Hour: use24Hour);
    return event.end == null
        ? start
        : '$start – ${l.formatTime(event.end!, use24Hour: use24Hour)}';
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final l = scope.strings;
    final color = event.color ?? s.primary;
    final time = _time(l);

    Widget card(bool hovered) =>
        builder?.call(context, event) ??
        AnimatedContainer(
          duration: scope.animation.press,
          padding: EdgeInsets.all(s.tokens.spaceMd),
          decoration: BoxDecoration(
            color: hovered ? s.primaryTint : s.fill,
            borderRadius: BorderRadius.circular(s.controlRadius),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.icon case final icon?)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: s.tokens.spaceSm),
                  child: Icon(icon, size: 20, color: color),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: s.text(15, weight: FontWeight.w600),
                    ),
                    if (event.description case final description?)
                      Text(description, style: s.caption),
                    Text(time, style: s.text(12, color: s.muted)),
                  ],
                ),
              ),
            ],
          ),
        );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _timeWidth(context),
            child: Padding(
              padding: EdgeInsets.only(top: s.tokens.spaceMd),
              child: ExcludeSemantics(
                child: Text(
                  event.isAllDay
                      ? l.allDay
                      : l.formatTime(event.start, use24Hour: use24Hour),
                  style: s.text(12, weight: FontWeight.w600, color: s.muted),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 20,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned.fill(
                  child: Center(child: Container(width: 2, color: s.outline)),
                ),
                Container(
                  width: 12,
                  height: 12,
                  margin: EdgeInsets.only(top: s.tokens.spaceMd + 2),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: s.tokens.spaceSm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: s.tokens.spaceSm),
              child: onTap == null
                  ? MergeSemantics(child: card(false))
                  : SmartTappable(
                      onTap: () => onTap!(event),
                      semanticLabel: [
                        event.title,
                        ?event.description,
                        time,
                      ].join(', '),
                      builder: (context, state) => card(state.hovered),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NowRow extends StatelessWidget {
  const _NowRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    final l = SmartScope.stringsOf(context);
    return Semantics(
      label: '${l.now}, $label',
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.only(bottom: s.tokens.spaceSm),
        child: Row(
          children: [
            SizedBox(
              width: _timeWidth(context),
              child: Text(
                label,
                style: s.text(12, weight: FontWeight.w700, color: s.error),
              ),
            ),
            SizedBox(
              width: 20,
              child: Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: s.error,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Expanded(child: Container(height: 2, color: s.error)),
          ],
        ),
      ),
    );
  }
}
