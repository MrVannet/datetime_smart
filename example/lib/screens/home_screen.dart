import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import '../app/app_settings.dart';
import '../widgets/catalog.dart';
import '../widgets/page_list.dart';

/// Dashboard: search, live bento tiles and links to every section.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text;
    return PageList(
      maxWidth: 1120,
      children: [
        TextField(
          key: const ValueKey('search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: tr(context, 'Search components', 'ស្វែងរកសមាសភាគ'),
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: tr(context, 'Clear', 'សម្អាត'),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(_search.clear),
                  ),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (query.isEmpty) ...[
          const _Bento(),
          const SizedBox(height: 16),
          const _SectionGrid(),
        ] else
          _Results(query: query),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final results = catalog.where((demo) => demo.matches(query)).toList();
    if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(48),
        child: Text(
          tr(context, 'Nothing found', 'រកមិនឃើញ'),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          for (final demo in results)
            ListTile(
              leading: Icon(demo.section.icon),
              title: Text(demo.title(context)),
              subtitle: Text(demo.section.title(context)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => AppSettings.of(context).section = demo.section,
            ),
        ],
      ),
    );
  }
}

/// Live components in tiles of different sizes.
class _Bento extends StatelessWidget {
  const _Bento();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 16.0;
      final today = DateTime.now().dateOnly;
      final week = SmartWeekCalendar(value: today);
      const clock = _Tile(child: SmartClock.digital(showSurface: false));
      const analog = _Tile(
        child: SmartClock.analog(size: 168, showSurface: false),
      );
      final countdown = _Tile(
        child: SmartCountdown.flip(
          target: DateTime(today.year + 1),
          size: 34,
          showSurface: false,
        ),
      );
      final month = SmartDatePicker(value: today);
      final agenda = SmartAgendaTimeline(
        events: sampleEvents(),
        shrinkWrap: true,
      );
      final heatmap = SmartHeatmapCalendar(values: sampleActivity());
      Widget column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: gap),
            child,
          ],
        ],
      );
      if (constraints.maxWidth < 720) {
        return column([clock, week, countdown, analog, agenda, heatmap]);
      }
      return column([
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: column([
                const Row(
                  children: [
                    Expanded(child: SizedBox(height: 200, child: clock)),
                    SizedBox(width: gap),
                    Expanded(child: SizedBox(height: 200, child: analog)),
                  ],
                ),
                countdown,
                agenda,
              ]),
            ),
            const SizedBox(width: gap),
            SizedBox(
              width: constraints.maxWidth * 0.4,
              child: column([month, week]),
            ),
          ],
        ),
        heatmap,
      ]);
    },
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SmartScope(
    child: SmartSurface(child: Center(heightFactor: 1, child: child)),
  );
}

class _SectionGrid extends StatelessWidget {
  const _SectionGrid();

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    return SmartScope(
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final section in AppSection.values.skip(1))
            SmartButton(
              label: section.title(context),
              icon: section.icon,
              kind: SmartButtonKind.tonal,
              compact: true,
              onPressed: () => settings.section = section,
            ),
        ],
      ),
    );
  }
}
