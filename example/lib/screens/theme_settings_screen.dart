import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../app/app_settings.dart';
import '../widgets/page_list.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  static const Map<String, Color> _colors = {
    'Indigo': Color(0xFF4F46E5),
    'Pink': Color(0xFFBE185D),
    'Teal': Color(0xFF0F766E),
    'Orange': Color(0xFFC2410C),
    'Blue': Color(0xFF1D4ED8),
    'Green': Color(0xFF15803D),
  };

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final theme = settings.theme;
    final tokens = theme.tokens;
    return PageList(
      children: [
        SettingsGroup(
          title: tr(context, 'Style', 'រចនាប័ទ្ម'),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final style in SmartDateTimeStyle.values)
                  SmartButton(
                    label: style.name,
                    compact: true,
                    selected: style == theme.style,
                    kind: style == theme.style
                        ? SmartButtonKind.filled
                        : SmartButtonKind.tonal,
                    onPressed: () =>
                        settings.theme = theme.copyWith(style: style),
                  ),
              ],
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Brightness', 'ពន្លឺ'),
          children: [
            SmartSegmentedControl<ThemeMode>(
              options: {
                ThemeMode.system: tr(context, 'System', 'ប្រព័ន្ធ'),
                ThemeMode.light: tr(context, 'Light', 'ភ្លឺ'),
                ThemeMode.dark: tr(context, 'Dark', 'ងងឹត'),
              },
              value: settings.themeMode,
              onChanged: (mode) => settings.themeMode = mode,
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Primary colour', 'ពណ៌ចម្បង'),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final MapEntry(key: name, value: color) in _colors.entries)
                  IconButton(
                    tooltip: name,
                    isSelected: tokens.primary == color,
                    onPressed: () => settings.updateTokens(
                      (t) => t.copyWith(
                        primary: color,
                        accent: Color.lerp(color, Colors.white, 0.45),
                      ),
                    ),
                    icon: CircleAvatar(
                      radius: 18,
                      backgroundColor: color,
                      child: tokens.primary == color
                          ? const Icon(Icons.check_rounded, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
        SettingsGroup(
          title:
              '${tr(context, 'Corner radius', 'ជ្រុងមូល')}: '
              '${tokens.radius.round()}',
          children: [
            Slider(
              max: 40,
              value: tokens.radius,
              onChanged: (value) =>
                  settings.updateTokens((t) => t.copyWith(radius: value)),
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Liquid Glass', 'កញ្ចក់'),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Background blur', 'ព្រិលផ្ទៃក្រោយ')),
              value: theme.enableBlur,
              onChanged: (value) =>
                  settings.theme = theme.copyWith(enableBlur: value),
            ),
            Text(
              '${tr(context, 'Opacity', 'ភាពស្រអាប់')}: '
              '${(tokens.glassOpacity * 100).round()}%',
            ),
            Slider(
              min: 0.3,
              max: 0.9,
              value: tokens.glassOpacity,
              onChanged: (value) =>
                  settings.updateTokens((t) => t.copyWith(glassOpacity: value)),
            ),
          ],
        ),
        SmartDatePicker(value: DateTime.now(), title: 'Preview'),
      ],
    );
  }
}
