import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../app/app_settings.dart';
import '../widgets/page_list.dart';

class LocalizationSettingsScreen extends StatelessWidget {
  const LocalizationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final theme = settings.theme;
    final strings = SmartDateTimeLocalizations.of(context);
    final now = DateTime.now();
    return PageList(
      children: [
        SettingsGroup(
          title: tr(context, 'Language', 'ភាសា'),
          children: [
            SmartSegmentedControl<String>(
              options: const {'en': 'English', 'km': 'ភាសាខ្មែរ'},
              value: settings.locale.languageCode,
              onChanged: (code) => settings.locale = Locale(code),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Khmer digits (០–៩)', 'លេខខ្មែរ (០–៩)')),
              value: settings.khmerDigits,
              onChanged: (value) => settings.khmerDigits = value,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                tr(context, 'Right-to-left layout', 'ពីស្តាំទៅឆ្វេង'),
              ),
              value: settings.rtl,
              onChanged: (value) => settings.rtl = value,
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Regional formats', 'ទម្រង់តំបន់'),
          children: [
            SmartSegmentedControl<bool>(
              options: {
                false: tr(context, '12-hour', '១២ ម៉ោង'),
                true: tr(context, '24-hour', '២៤ ម៉ោង'),
              },
              value:
                  theme.use24HourFormat ??
                  MediaQuery.alwaysUse24HourFormatOf(context),
              onChanged: (value) =>
                  settings.theme = theme.copyWith(use24HourFormat: value),
            ),
            const SizedBox(height: 12),
            SmartSegmentedControl<int>(
              options: {
                for (final day in const [
                  DateTime.saturday,
                  DateTime.sunday,
                  DateTime.monday,
                ])
                  day: strings.shortWeekdays[day - 1],
              },
              value: theme.firstDayOfWeek ?? strings.firstDayOfWeek,
              onChanged: (day) =>
                  settings.theme = theme.copyWith(firstDayOfWeek: day),
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Examples', 'ឧទាហរណ៍'),
          children: [
            for (final text in [
              strings.formatFullDate(now),
              strings.formatDate(now),
              strings.formatTime(
                now,
                use24Hour: theme.use24HourFormat ?? false,
              ),
              strings.relativeTime(now.subtractDays(3), now),
              strings.relativeTime(now.addMonths(2), now),
              for (final range in SmartQuickRange.values.take(4))
                strings.quickRange(range),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(text),
              ),
          ],
        ),
        SmartDatePicker(value: now),
      ],
    );
  }
}
