import 'package:material_ui/material_ui.dart';

/// Every screen of the example.
enum AppSection {
  home('Home', 'ទំព័រដើម', Icons.dashboard_rounded),
  datePickers('Date pickers', 'ជ្រើសរើសថ្ងៃ', Icons.calendar_month_rounded),
  timePickers('Time pickers', 'ជ្រើសរើសម៉ោង', Icons.schedule_rounded),
  dateTimePickers('DateTime pickers', 'ថ្ងៃ និងម៉ោង', Icons.event_rounded),
  ranges('Date ranges', 'ចន្លោះថ្ងៃ', Icons.date_range_rounded),
  calendars('Calendars', 'ប្រតិទិន', Icons.view_week_rounded),
  clocks('Clocks', 'នាឡិកា', Icons.watch_later_rounded),
  countdowns('Countdowns', 'រាប់ថយក្រោយ', Icons.hourglass_bottom_rounded),
  stopwatches('Stopwatch & focus', 'នាឡិកាកំណត់ពេល', Icons.timer_rounded),
  timezones('Timezones', 'តំបន់ម៉ោង', Icons.public_rounded),
  forms('Form fields', 'ទម្រង់បំពេញ', Icons.edit_note_rounded),
  utilities('Utilities', 'ឧបករណ៍គណនា', Icons.functions_rounded),
  animations('Animations', 'ចលនា', Icons.animation_rounded),
  themeSettings('Theme', 'រចនាប័ទ្ម', Icons.palette_rounded),
  localization('Localization', 'ភាសា', Icons.translate_rounded),
  about('About', 'អំពី', Icons.info_rounded);

  const AppSection(this.en, this.km, this.icon);

  final String en;
  final String km;
  final IconData icon;

  String title(BuildContext context) => tr(context, en, km);
}

/// Picks the English or Khmer text for the current locale.
String tr(BuildContext context, String en, String km) =>
    Localizations.localeOf(context).languageCode == 'km' ? km : en;
