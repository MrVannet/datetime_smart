import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/about_screen.dart';
import '../screens/animation_gallery_screen.dart';
import '../screens/form_components_screen.dart';
import '../screens/gallery_screens.dart';
import '../screens/home_screen.dart';
import '../screens/localization_settings_screen.dart';
import '../screens/theme_settings_screen.dart';
import '../screens/utilities_playground_screen.dart';
import '../themes/app_theme.dart';
import 'app_section.dart';
import 'app_settings.dart';

/// Navigation: a sidebar on wide windows and a drawer on narrow ones.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static Widget screenFor(AppSection section) => switch (section) {
    AppSection.home => const HomeScreen(),
    AppSection.datePickers => const DatePickerGalleryScreen(),
    AppSection.timePickers => const TimePickerGalleryScreen(),
    AppSection.dateTimePickers => const DateTimePickerGalleryScreen(),
    AppSection.ranges => const DateRangeGalleryScreen(),
    AppSection.calendars => const CalendarGalleryScreen(),
    AppSection.clocks => const ClockGalleryScreen(),
    AppSection.countdowns => const CountdownGalleryScreen(),
    AppSection.stopwatches => const StopwatchGalleryScreen(),
    AppSection.timezones => const TimezoneGalleryScreen(),
    AppSection.forms => const FormComponentsScreen(),
    AppSection.utilities => const UtilitiesPlaygroundScreen(),
    AppSection.animations => const AnimationGalleryScreen(),
    AppSection.themeSettings => const ThemeSettingsScreen(),
    AppSection.localization => const LocalizationSettingsScreen(),
    AppSection.about => const AboutScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final section = settings.section;
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: section == AppSection.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) settings.section = AppSection.home;
      },
      child: AppBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            title: Text(section.title(context)),
            actions: [
              IconButton(
                tooltip: tr(context, 'Switch language', 'ប្តូរភាសា'),
                icon: const Icon(Icons.translate_rounded),
                onPressed: () =>
                    settings.locale = settings.locale.languageCode == 'en'
                    ? const Locale('km')
                    : const Locale('en'),
              ),
              IconButton(
                tooltip: tr(context, 'Switch brightness', 'ប្តូរពន្លឺ'),
                icon: Icon(
                  dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                onPressed: () => settings.themeMode = dark
                    ? ThemeMode.light
                    : ThemeMode.dark,
              ),
              const SizedBox(width: 8),
            ],
          ),
          drawer: wide ? null : const Drawer(child: _Navigation()),
          body: SafeArea(
            top: false,
            child: Row(
              children: [
                if (wide) const SizedBox(width: 260, child: _Navigation()),
                Expanded(
                  child: SmartSharedAxisSwitcher(
                    axis: SmartSharedAxis.vertical,
                    child: KeyedSubtree(
                      key: ValueKey(section),
                      child: screenFor(section),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation();

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      type: MaterialType.transparency,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DateTime Smart',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  'Smarter time. Beautiful design.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          for (final section in AppSection.values)
            ListTile(
              key: ValueKey('nav-${section.name}'),
              dense: true,
              leading: Icon(section.icon),
              title: Text(section.title(context)),
              selected: settings.section == section,
              selectedTileColor: scheme.primary.withValues(alpha: 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onTap: () {
                settings.section = section;
                final scaffold = Scaffold.maybeOf(context);
                if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
              },
            ),
        ],
      ),
    );
  }
}
