# Calendars, clocks and timers

## Events

```dart
final events = [
  SmartCalendarEvent(
    title: 'Design review',
    start: DateTime(2025, 1, 15, 14),
    end: DateTime(2025, 1, 15, 15),
    color: Colors.pink,
  ),
  SmartCalendarEvent(
    title: 'Release',
    start: DateTime(2025, 1, 17),
    isAllDay: true,
  ),
];
```

## Calendars

```dart
SmartMonthCalendar(
  value: DateTime.now(),
  events: const [],
  onEventTap: (event) {},
)
```

```dart
SmartWeekCalendar(value: DateTime.now(), onChanged: (day) {})
```

```dart
SmartHorizontalCalendar(value: DateTime.now(), onChanged: (day) {})
```

```dart
SmartYearCalendar(onMonthTap: (month) {})
```

```dart
SmartHeatmapCalendar(values: {DateTime(2025, 1, 5): 3})
```

```dart
const SmartAgendaTimeline(events: [], shrinkWrap: true)
```

## Control a calendar from outside

```dart
final controller = SmartCalendarController();
controller.goTo(DateTime(2025, 6));
controller.view = SmartCalendarView.year;
controller.dispose();
```

Pass it to `SmartCalendar(controller: controller)`.

## Clocks

```dart
const SmartClock.analog(timezone: 'Asia/Tokyo')
```

```dart
const SmartWorldClock(timezones: ['Asia/Phnom_Penh', 'Europe/London'])
```

## Timers

```dart
SmartCountdown.flip(target: DateTime(2030), onCompleted: () {})
```

```dart
SmartCountdown.circular(
  duration: const Duration(minutes: 5),
  onCompleted: () {},
)
```

```dart
SmartStopwatch(onLap: (lap) {})
```

```dart
SmartPomodoroTimer(onPhaseCompleted: (phase) {})
```

Timers work from a deadline, not by counting ticks, so they stay correct when
the app is paused. They do not run while the app is closed and do not send
notifications.
