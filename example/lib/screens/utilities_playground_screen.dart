import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../widgets/page_list.dart';

/// Output of the utilities for a date the user picks; updates every second.
class UtilitiesPlaygroundScreen extends StatefulWidget {
  const UtilitiesPlaygroundScreen({super.key});

  @override
  State<UtilitiesPlaygroundScreen> createState() =>
      _UtilitiesPlaygroundScreenState();
}

class _UtilitiesPlaygroundScreenState extends State<UtilitiesPlaygroundScreen> {
  final ValueNotifier<DateTime?> _date = ValueNotifier(DateTime.now());
  final TextEditingController _input = TextEditingController(
    text: '31/02/2025',
  );
  final TextEditingController _pattern = TextEditingController(
    text: 'EEEE, dd MMMM yyyy HH:mm',
  );
  final SmartBusinessCalendar _business = SmartBusinessCalendar();

  @override
  void dispose() {
    _date.dispose();
    _input.dispose();
    _pattern.dispose();
    super.dispose();
  }

  String _format(DateTime date, String locale) {
    try {
      return date.format(_pattern.text, locale: locale);
    } on FormatException catch (error) {
      return error.message;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DateTime?>(
    valueListenable: _date,
    builder: (context, picked, _) => SmartTimeBuilder(
      builder: (context, now) {
        final d = picked ?? now;
        final locale = Localizations.localeOf(context).languageCode;
        final parsed = SmartDateParser.tryParse(_input.text, 'dd/MM/yyyy');
        final dst = SmartTimezone.resolve(
          DateTime(2025, 3, 9, 2, 30),
          'America/New_York',
        );
        return PageList(
          children: [
            SettingsGroup(
              title: tr(context, 'Input', 'ទិន្នន័យបញ្ចូល'),
              children: [
                SmartDateTimeField(controller: _date),
                const SizedBox(height: 12),
                TextField(
                  controller: _pattern,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Pattern', 'ទម្រង់'),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
            _Output(tr(context, 'Formatting', 'ការបង្ហាញ'), {
              'format(…)': _format(d, 'en'),
              "format(…, locale: 'km')": _format(d, 'km'),
              'timeAgo()': d.timeAgo(locale: locale),
            }),
            _Output(tr(context, 'Properties', 'លក្ខណៈ'), {
              'isToday': '${d.isToday}',
              'isWeekend': '${d.isWeekend}',
              'isLeapYear': '${d.isLeapYear}',
              'isPast': '${d.isPast}',
              'isoWeekNumber': '${d.isoWeekNumber}',
              'dayOfYear': '${d.dayOfYear}',
            }),
            _Output(tr(context, 'Boundaries', 'ព្រំដែន'), {
              'startOfWeek': '${d.startOfWeek}',
              'endOfMonth': '${d.endOfMonth}',
              'endOfYear': '${d.endOfYear}',
            }),
            _Output(tr(context, 'Calculations', 'ការគណនា'), {
              'addDays(7)': '${d.addDays(7)}',
              'addMonths(1)': '${d.addMonths(1)}',
              'subtractYears(1)': '${d.subtractYears(1)}',
              'DateTime(2025, 1, 31).addMonths(1)':
                  '${DateTime(2025, 1, 31).addMonths(1)}',
              'addBusinessDays(d, 5)': '${_business.addBusinessDays(d, 5)}',
            }),
            _Output(tr(context, 'Timestamps', 'ត្រាពេលវេលា'), {
              'unixSeconds': '${d.unixSeconds}',
              'unixMilliseconds': '${d.unixMilliseconds}',
              'unixMicroseconds': '${d.unixMicroseconds}',
              'toIso8601Utc()': d.toIso8601Utc(),
            }),
            _Output(tr(context, 'Timezones', 'តំបន់ម៉ោង'), {
              for (final zone in const [
                'Asia/Phnom_Penh',
                'Asia/Tokyo',
                'America/New_York',
              ])
                "inTimezone('$zone')": '${d.inTimezone(zone)}',
              'New York 2025-03-09 02:30 (${dst.kind.name})': '${dst.value}',
            }),
            SettingsGroup(
              title: tr(context, 'Strict parsing', 'ការពិនិត្យតឹងរ៉ឹង'),
              children: [
                TextField(
                  key: const ValueKey('parse-input'),
                  controller: _input,
                  decoration: InputDecoration(
                    labelText: 'dd/MM/yyyy',
                    border: const OutlineInputBorder(),
                    errorText: parsed == null
                        ? SmartDateTimeLocalizations.of(context)
                              .errorInvalidDate
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Text(parsed?.format('EEEE, d MMMM y', locale: locale) ?? '–'),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _Output extends StatelessWidget {
  const _Output(this.title, this.rows);

  final String title;
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    title: title,
    children: [
      for (final MapEntry(:key, :value) in rows.entries)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(
                key,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
    ],
  );
}
