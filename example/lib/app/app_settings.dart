import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import 'app_section.dart';

/// Live settings of the example, applied to the whole app.
class AppSettings extends ChangeNotifier {
  AppSection _section = AppSection.home;
  AppSection get section => _section;
  set section(AppSection value) => _set(() => _section = value);

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) => _set(() => _themeMode = value);

  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  set locale(Locale value) => _set(() => _locale = value);

  bool _khmerDigits = false;
  bool get khmerDigits => _khmerDigits;
  set khmerDigits(bool value) => _set(() => _khmerDigits = value);

  bool _rtl = false;
  bool get rtl => _rtl;
  set rtl(bool value) => _set(() => _rtl = value);

  SmartDateTimeTheme _theme = const SmartDateTimeTheme(
    style: SmartDateTimeStyle.gradient,
    tokens: SmartDateTimeTokens(fontFamilyFallback: ['NotoSansKhmer']),
  );
  SmartDateTimeTheme get theme => _theme;
  set theme(SmartDateTimeTheme value) => _set(() => _theme = value);

  void updateTokens(
    SmartDateTimeTokens Function(SmartDateTimeTokens tokens) change,
  ) => theme = theme.copyWith(tokens: change(theme.tokens));

  void updateAnimation(
    SmartAnimation Function(SmartAnimation animation) change,
  ) => theme = theme.copyWith(animation: change(theme.animation));

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

class SettingsScope extends InheritedNotifier<AppSettings> {
  const SettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);
}
