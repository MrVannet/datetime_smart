import 'package:datetime_smart/datetime_smart.dart';
import 'package:example/app/app_section.dart';
import 'package:example/app/app_settings.dart';
import 'package:example/app/example_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Complete user journeys through the example, run on a real device.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Clocks animate forever, so pumpAndSettle would never return.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<AppSettings> launch(WidgetTester tester, AppSection section) async {
    final settings = AppSettings()..section = section;
    addTearDown(settings.dispose);
    await tester.pumpWidget(ExampleApp(settings: settings));
    await settle(tester);
    return settings;
  }

  testWidgets('search, open a sheet, pick a date and confirm', (tester) async {
    await launch(tester, AppSection.home);
    await tester.enterText(find.byKey(const ValueKey('search')), 'sheet');
    await settle(tester);
    await tester.tap(find.text('Bottom sheet date picker'));
    await settle(tester);

    final demo = find.byKey(const ValueKey('sheet-date-picker'));
    await tester.scrollUntilVisible(
      demo,
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settle(tester);
    await tester.ensureVisible(demo);
    await settle(tester);
    await tester.tap(find.text('Open sheet'));
    await settle(tester);
    final target = DateTime(DateTime.now().year, DateTime.now().month, 12);
    await tester.tap(
      find.bySemanticsLabel(RegExp('^${target.format('EEEE, d MMMM y')}')).last,
    );
    await settle(tester);
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    expect(find.text(target.format('yyyy-MM-dd')), findsOneWidget);
  });

  testWidgets('a form reports errors, then accepts a date', (tester) async {
    await launch(tester, AppSection.forms);
    final submit = find.text('Submit');
    await tester.scrollUntilVisible(
      submit,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(submit);
    await settle(tester);
    await tester.tap(submit);
    await settle(tester);
    expect(find.text('Please fix the errors'), findsOneWidget);
    final field = find.byKey(const ValueKey('date-field'));
    await tester.ensureVisible(field);
    await settle(tester);
    expect(find.text('This field is required'), findsWidgets);
    await tester.tap(field);
    await settle(tester);
    final today = DateTime.now();
    await tester.tap(
      find.bySemanticsLabel(RegExp('^${today.format('EEEE, d MMMM y')}')).last,
    );
    await settle(tester);
    await tester.tap(find.text('Confirm'));
    await settle(tester);
    // The read-only field shows today as well.
    expect(
      find.descendant(of: field, matching: find.text(today.format('d MMM y'))),
      findsOneWidget,
    );
  });

  testWidgets('language, brightness and style change live', (tester) async {
    final settings = await launch(tester, AppSection.themeSettings);
    await tester.tap(find.text('liquidGlass'));
    await settle(tester);
    expect(settings.theme.style, SmartDateTimeStyle.liquidGlass);
    expect(find.byType(BackdropFilter), findsWidgets);
    await tester.tap(find.byTooltip('Switch language'));
    await settle(tester);
    expect(find.text('រចនាប័ទ្ម'), findsWidgets);
    final before = Theme.of(tester.element(find.byType(AppBar))).brightness;
    await tester.tap(find.byTooltip('ប្តូរពន្លឺ'));
    await settle(tester);
    expect(
      Theme.of(tester.element(find.byType(AppBar))).brightness,
      isNot(before),
    );
  });

  testWidgets('the stopwatch runs in real time', (tester) async {
    await launch(tester, AppSection.stopwatches);
    await tester.tap(find.bySemanticsLabel('Start').first);
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Lap'));
    await tester.pump();
    expect(find.text('Lap 1'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Pause').first);
    await settle(tester);
    expect(find.text('00:00.00'), findsNothing);
  });

  testWidgets('every section opens without errors', (tester) async {
    final settings = await launch(tester, AppSection.home);
    for (final section in AppSection.values) {
      settings.section = section;
      await settle(tester);
      expect(tester.takeException(), isNull, reason: section.name);
    }
  });
}
