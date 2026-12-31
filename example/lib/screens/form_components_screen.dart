import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../widgets/page_list.dart';

class FormComponentsScreen extends StatefulWidget {
  const FormComponentsScreen({super.key});

  @override
  State<FormComponentsScreen> createState() => _FormComponentsScreenState();
}

class _FormComponentsScreenState extends State<FormComponentsScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final ValueNotifier<TimeOfDay?> _time = ValueNotifier(null);

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  void _submit() {
    final valid = _form.currentState!.validate();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            valid
                ? tr(context, 'Form is valid', 'ទម្រង់ត្រឹមត្រូវ')
                : tr(context, 'Please fix the errors', 'សូមកែកំហុស'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = SmartDateTimeLocalizations.of(context);
    final today = DateTime.now().dateOnly;
    String? required(Object? value) =>
        value == null ? strings.errorRequired : null;
    const gap = SizedBox(height: 16);
    return Form(
      key: _form,
      child: PageList(
        maxWidth: 560,
        children: [
          SettingsGroup(
            title: tr(context, 'Event details', 'ព័ត៌មានព្រឹត្តិការណ៍'),
            children: [
              SmartDateField(
                key: const ValueKey('date-field'),
                validator: SmartDateField.validatorOf(
                  context,
                  const SmartDateValidator(isRequired: true),
                ),
                constraints: SmartDateConstraints(firstDate: today),
                options: SmartFieldOptions(
                  labelText: strings.date,
                  helperText: tr(context, 'Today or later', 'ចាប់ពីថ្ងៃនេះ'),
                ),
              ),
              gap,
              SmartTimeField(
                controller: _time,
                validator: required,
                minuteInterval: 5,
                options: SmartFieldOptions(labelText: strings.time),
              ),
              gap,
              SmartDateTimeField(
                options: SmartFieldOptions(
                  labelText: tr(context, 'Reminder', 'ការរំលឹក'),
                  suffixIcon: const Icon(Icons.notifications_rounded),
                ),
              ),
              gap,
              SmartDateRangeField(
                presets: const [
                  SmartQuickRange.thisWeek,
                  SmartQuickRange.thisMonth,
                ],
                options: SmartFieldOptions(labelText: strings.selectDateRange),
              ),
              gap,
              SmartDurationField(
                options: SmartFieldOptions(
                  labelText: tr(
                    context,
                    'Duration (inline)',
                    'រយៈពេល (ក្នុងទំព័រ)',
                  ),
                  presentation: SmartPresentation.inline,
                ),
              ),
              gap,
              SmartDateField(
                initialValue: today,
                options: SmartFieldOptions(
                  labelText: tr(context, 'Read-only', 'សម្រាប់មើលប៉ុណ្ណោះ'),
                  readOnly: true,
                ),
              ),
              gap,
              SmartTimeField(
                enabled: false,
                initialValue: const TimeOfDay(hour: 9, minute: 0),
                options: SmartFieldOptions(
                  labelText: tr(context, 'Disabled', 'បិទ'),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SmartButton(
                      label: tr(context, 'Reset', 'កំណត់ឡើងវិញ'),
                      kind: SmartButtonKind.tonal,
                      onPressed: () => _form.currentState!.reset(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SmartButton(
                      label: tr(context, 'Submit', 'បញ្ជូន'),
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
