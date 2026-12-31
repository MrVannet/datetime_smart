import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolling page with a readable maximum width.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children, this.maxWidth = 860});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = ((constraints.maxWidth - maxWidth) / 2).clamp(
        16.0,
        double.infinity,
      );
      return ListView.builder(
        padding: EdgeInsets.fromLTRB(side, 8, side, 40),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      );
    },
  );
}

/// A titled group of settings on a package surface.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: SmartScope(
      child: SmartSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );
}
