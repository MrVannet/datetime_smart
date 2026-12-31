import 'package:datetime_smart/datetime_smart.dart';
import 'package:example/app/app_section.dart';
import 'package:example/app/app_settings.dart';
import 'package:example/app/example_app.dart';
import 'package:example/widgets/catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void setSize(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final (name, size) in const [
    ('phone', Size(360, 740)),
    ('landscape phone', Size(740, 360)),
    ('tablet', Size(820, 1180)),
    ('desktop', Size(1440, 900)),
  ]) {
    testWidgets('every screen lays out on a $name', (tester) async {
      setSize(tester, size);
      final settings = AppSettings();
      addTearDown(settings.dispose);
      await tester.pumpWidget(ExampleApp(settings: settings));
      for (final locale in SmartDateTimeLocalizations.supportedLocales) {
        settings.locale = locale;
        for (final section in AppSection.values) {
          settings.section = section;
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: section.name);
          // Lazily built items further down must lay out too.
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(ListView).last,
              const Offset(0, -500),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 300));
            expect(tester.takeException(), isNull, reason: section.name);
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('search finds components and opens their section', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.enterText(find.byKey(const ValueKey('search')), 'pomodoro');
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Pomodoro timer'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SmartStopwatch), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('code can be shown and copied', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final settings = AppSettings()..section = AppSection.datePickers;
    addTearDown(settings.dispose);
    await tester.pumpWidget(ExampleApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Copy code').first);
    await tester.pumpAndSettle();
    expect(copied, catalog.first.code);
    await tester.tap(find.byTooltip('Show code').first);
    await tester.pumpAndSettle();
    expect(find.text(catalog.first.code), findsOneWidget);
  });
}
