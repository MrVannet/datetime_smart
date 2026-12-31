// Renders the example app into ../screenshots. From example/, run:
// flutter test tool/screenshots_test.dart --update-goldens
import 'package:datetime_smart/datetime_smart.dart';
import 'package:example/app/app_section.dart';
import 'package:example/app/app_settings.dart';
import 'package:example/app/example_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  const desktop = Size(1280, 860);
  const phone = Size(412, 860);
  for (final (name, size, section, style, mode, locale) in const [
    (
      'home',
      desktop,
      AppSection.home,
      SmartDateTimeStyle.gradient,
      ThemeMode.light,
      'en',
    ),
    (
      'home_glass_dark',
      desktop,
      AppSection.home,
      SmartDateTimeStyle.liquidGlass,
      ThemeMode.dark,
      'en',
    ),
    (
      'phone_home',
      phone,
      AppSection.home,
      SmartDateTimeStyle.liquidGlass,
      ThemeMode.light,
      'en',
    ),
    (
      'phone_khmer',
      phone,
      AppSection.calendars,
      SmartDateTimeStyle.soft,
      ThemeMode.light,
      'km',
    ),
    (
      'phone_time_picker',
      phone,
      AppSection.timePickers,
      SmartDateTimeStyle.gradient,
      ThemeMode.dark,
      'en',
    ),
    (
      'phone_range',
      phone,
      AppSection.ranges,
      SmartDateTimeStyle.material3,
      ThemeMode.light,
      'en',
    ),
    (
      'phone_countdown',
      phone,
      AppSection.countdowns,
      SmartDateTimeStyle.oled,
      ThemeMode.dark,
      'en',
    ),
    (
      'phone_theme',
      phone,
      AppSection.themeSettings,
      SmartDateTimeStyle.liquidGlass,
      ThemeMode.light,
      'en',
    ),
  ]) {
    testWidgets(name, (tester) async {
      tester.view
        ..physicalSize = size * 2
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      debugDisableShadows = false;
      final settings = AppSettings()
        ..section = section
        ..themeMode = mode
        ..locale = Locale(locale);
      settings.theme = settings.theme.copyWith(style: style);
      await tester.pumpWidget(ExampleApp(settings: settings));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await expectLater(
        find.byType(ExampleApp),
        matchesGoldenFile('../../screenshots/$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
      settings.dispose();
      debugDisableShadows = true;
    });
  }
}
