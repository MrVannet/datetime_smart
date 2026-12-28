import 'package:clock/clock.dart';
import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wednesday, 15 January 2025, 10:08:42.
final DateTime testNow = DateTime(2025, 1, 15, 10, 8, 42);

/// Wraps [child] in an app with a fixed size.
Widget testApp(
  Widget child, {
  SmartDateTimeTheme theme = const SmartDateTimeTheme(
    style: SmartDateTimeStyle.minimal,
  ),
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  TextDirection? direction,
  MediaQueryData Function(MediaQueryData data)? media,
  bool scroll = true,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('km'), Locale('ar')],
  localizationsDelegates: const [
    SmartDateTimeLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  theme: ThemeData(brightness: brightness, extensions: [theme]),
  builder: (context, app) {
    Widget result = app!;
    if (direction != null) {
      result = Directionality(textDirection: direction, child: result);
    }
    if (media != null) {
      result = MediaQuery(data: media(MediaQuery.of(context)), child: result);
    }
    return result;
  },
  home: Scaffold(
    body: scroll
        ? SingleChildScrollView(padding: const EdgeInsets.all(8), child: child)
        : child,
  ),
);

/// Sets the logical window size for one test.
void setSize(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Runs [body] with the clock starting at [now] and following fake time.
Future<void> atTime(
  WidgetTester tester,
  Future<void> Function() body, {
  DateTime? now,
}) {
  final base = now ?? testNow;
  final origin = tester.binding.clock.now();
  return withClock(
    Clock(() => base.add(tester.binding.clock.now().difference(origin))),
    body,
  );
}

/// Finds a day cell by its English screen reader label.
Finder day(DateTime date) =>
    find.bySemanticsLabel(RegExp('^${date.format('EEEE, d MMMM y')}'));
