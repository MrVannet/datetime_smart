import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../app/app_settings.dart';
import '../widgets/page_list.dart';

class AnimationGalleryScreen extends StatefulWidget {
  const AnimationGalleryScreen({super.key});

  @override
  State<AnimationGalleryScreen> createState() => _AnimationGalleryScreenState();
}

class _AnimationGalleryScreenState extends State<AnimationGalleryScreen> {
  int _step = 0;
  SmartSharedAxis _axis = SmartSharedAxis.horizontal;

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final motion = settings.theme.animation;
    final replay = SmartButton(
      label: tr(context, 'Replay', 'លេងម្តងទៀត'),
      icon: Icons.replay_rounded,
      onPressed: () => setState(() => _step++),
    );
    return PageList(
      children: [
        SettingsGroup(
          title: tr(context, 'Controls', 'ការគ្រប់គ្រង'),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Animations', 'ចលនា')),
              value: motion.enabled,
              onChanged: (value) =>
                  settings.updateAnimation((a) => a.copyWith(enabled: value)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr(context, 'Haptic feedback', 'រំញ័រ')),
              value: settings.theme.enableHaptics,
              onChanged: (value) => settings.theme = settings.theme.copyWith(
                enableHaptics: value,
              ),
            ),
            Text(
              '${tr(context, 'Transition', 'រយៈពេលប្តូរ')}: '
              '${motion.transitionDuration.inMilliseconds} ms',
            ),
            Slider(
              min: 100,
              max: 1000,
              divisions: 18,
              value: motion.transitionDuration.inMilliseconds.toDouble(),
              onChanged: (value) => settings.updateAnimation(
                (a) => a.copyWith(
                  transitionDuration: Duration(milliseconds: value.round()),
                ),
              ),
            ),
            Text(
              '${tr(context, 'Spring damping', 'កម្លាំងស្ព្រីង')}: '
              '${motion.spring.damping.round()}',
            ),
            Slider(
              min: 8,
              max: 40,
              value: motion.spring.damping.clamp(8, 40),
              onChanged: (value) => settings.updateAnimation(
                (a) => a.copyWith(
                  selectionDuration: const Duration(milliseconds: 700),
                  spring: SpringDescription(
                    mass: 1,
                    stiffness: 380,
                    damping: value,
                  ),
                ),
              ),
            ),
            Align(alignment: AlignmentDirectional.centerStart, child: replay),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Shared axis', 'ប្តូរតាមអ័ក្ស'),
          children: [
            SmartSegmentedControl<SmartSharedAxis>(
              options: {for (final a in SmartSharedAxis.values) a: a.name},
              value: _axis,
              onChanged: (axis) => setState(() => _axis = axis),
            ),
            const SizedBox(height: 16),
            ClipRect(
              child: SmartSharedAxisSwitcher(
                axis: _axis,
                child: Text(
                  DateTime(
                    2025,
                    1 + _step % 12,
                  ).format('MMMM', locale: settings.locale.languageCode),
                  key: ValueKey(_step),
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Entrance and digits', 'ការបង្ហាញ និងតួលេខ'),
          children: [
            for (var i = 0; i < 3; i++)
              SmartEntrance(
                key: ValueKey((_step, i)),
                delay: Duration(milliseconds: 80 * i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: SmartButton(
                    label: 'SmartEntrance ${i + 1}',
                    kind: SmartButtonKind.tonal,
                    onPressed: () {},
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SmartAnimatedDigits(
              '${1000 + _step * 137}',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ],
        ),
        SettingsGroup(
          title: tr(context, 'Flip, hands and progress', 'ត្រឡប់ និងទ្រនិច'),
          children: const [
            SmartCountdown.flip(
              duration: Duration(minutes: 10),
              showDays: false,
              showSurface: false,
            ),
            SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 20,
              runSpacing: 20,
              children: [
                SmartClock.analog(size: 180, showSurface: false),
                SmartCountdown.circular(
                  duration: Duration(minutes: 1),
                  size: 180,
                  showControls: false,
                  showSurface: false,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
