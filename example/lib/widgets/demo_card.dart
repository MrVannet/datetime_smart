import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_section.dart';
import 'catalog.dart';

/// A live component with its name and copyable source.
class DemoCard extends StatefulWidget {
  const DemoCard({super.key, required this.demo});

  final Demo demo;

  @override
  State<DemoCard> createState() => _DemoCardState();
}

class _DemoCardState extends State<DemoCard> {
  bool _showCode = false;

  Future<void> _copy() async {
    final message = tr(context, 'Code copied', 'បានចម្លងកូដ');
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: widget.demo.code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.demo.title(context),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: tr(context, 'Show code', 'បង្ហាញកូដ'),
                isSelected: _showCode,
                icon: const Icon(Icons.code_rounded),
                onPressed: () => setState(() => _showCode = !_showCode),
              ),
              IconButton(
                tooltip: tr(context, 'Copy code', 'ចម្លងកូដ'),
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: _copy,
              ),
            ],
          ),
          if (_showCode)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                widget.demo.code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.5,
                  color: Color(0xFFE2E8F0),
                ),
              ),
            ),
          widget.demo.builder(context),
        ],
      ),
    );
  }
}

/// A button that opens a modal and shows what it returned.
class ModalDemo<T extends Object> extends StatefulWidget {
  const ModalDemo({
    super.key,
    required this.label,
    required this.open,
    required this.describe,
  });

  final String label;
  final Future<T?> Function(BuildContext context) open;
  final String Function(T value) describe;

  @override
  State<ModalDemo<T>> createState() => _ModalDemoState<T>();
}

class _ModalDemoState<T extends Object> extends State<ModalDemo<T>> {
  String? _result;

  @override
  Widget build(BuildContext context) => SmartScope(
    child: SmartSurface(
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // The button's own context anchors popovers.
          Builder(
            builder: (context) => SmartButton(
              label: widget.label,
              icon: Icons.open_in_new_rounded,
              onPressed: () async {
                final value = await widget.open(context);
                if (!mounted) return;
                setState(
                  () =>
                      _result = value == null ? 'null' : widget.describe(value),
                );
              },
            ),
          ),
          Text(_result ?? '–'),
        ],
      ),
    ),
  );
}
