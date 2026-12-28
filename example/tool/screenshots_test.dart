// Renders the example app into ../screenshots. From example/, run:
// flutter test tool/screenshots_test.dart --update-goldens
import 'dart:io';

import 'package:datetime_smart/datetime_smart.dart';
import 'package:example/app/app_section.dart';
import 'package:example/app/app_settings.dart';
import 'package:example/app/example_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('../test/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Roboto', [
      for (final file in Directory('../test/fonts').listSync())
        if (file.uri.pathSegments.last.startsWith('Roboto') &&
            file.path.endsWith('.ttf'))
          file.uri.pathSegments.last,
    ]);
    await _loadFont('NotoSansKhmer', ['NotoSansKhmer.ttf']);
    for (final file in Directory('../test/fonts').listSync()) {
      final name = file.uri.pathSegments.last;
      if (name.startsWith('MaterialIcons') && !name.endsWith('.txt')) {
        await _loadFont('MaterialIcons', [name]);
      }
    }
  });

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
