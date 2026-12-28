import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../themes/app_theme.dart';
import 'app_settings.dart';
import 'app_shell.dart';

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key, this.settings});

  /// Supplied by tests; created internally otherwise.
  final AppSettings? settings;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late final AppSettings _settings = widget.settings ?? AppSettings();

  @override
  void dispose() {
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsScope(
    settings: _settings,
    child: ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp(
        title: 'DateTime Smart',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(_settings.theme, Brightness.light),
        darkTheme: buildAppTheme(_settings.theme, Brightness.dark),
        themeMode: _settings.themeMode,
        locale: _settings.locale,
        supportedLocales: SmartDateTimeLocalizations.supportedLocales,
        localizationsDelegates: [
          SmartDateTimeLocalizationsDelegate(
            nativeDigits: _settings.khmerDigits,
          ),
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => Directionality(
          textDirection: _settings.rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: const AppShell(),
      ),
    ),
  );
}
