import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../widgets/catalog.dart';
import '../widgets/page_list.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => PageList(
    maxWidth: 560,
    children: [
      SettingsGroup(
        title: 'DateTime Smart',
        children: [
          Text(
            tr(
              context,
              'Smarter time. Beautiful design.',
              'ពេលវេលាឆ្លាតវៃ។ រចនាប័ទ្មស្រស់ស្អាត។',
            ),
          ),
          const SizedBox(height: 16),
          for (final (label, value) in [
            (tr(context, 'Package', 'កញ្ចប់'), 'datetime_smart'),
            (tr(context, 'Version', 'កំណែ'), '0.0.1'),
            (tr(context, 'Author', 'អ្នកនិពន្ធ'), 'Vannet'),
            (tr(context, 'License', 'អាជ្ញាប័ណ្ណ'), 'MIT'),
            (tr(context, 'Gallery demos', 'ឧទាហរណ៍'), '${catalog.length}'),
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(label)),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'DateTime Smart',
              applicationVersion: '0.0.1',
              applicationLegalese: '© 2026 Vannet',
            ),
            child: Text(tr(context, 'Licenses', 'អាជ្ញាប័ណ្ណទាំងអស់')),
          ),
        ],
      ),
      Text(
        tr(
          context,
          'Liquid Glass here is an original Flutter rendering inspired by '
              'translucent materials. It does not use Apple’s native material.',
          'រចនាប័ទ្មកញ្ចក់នេះត្រូវបានគូរដោយ Flutter ហើយមិនប្រើប្រាស់'
              'ប្រព័ន្ធដើមរបស់ Apple ទេ។',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );
}
