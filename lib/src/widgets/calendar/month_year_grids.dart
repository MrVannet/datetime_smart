import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/smart_defaults.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';

/// Selectable tile shared by the month and year grids.
class SmartGridTile extends StatelessWidget {
  /// Creates a tile.
  const SmartGridTile({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  /// Visible text.
  final String label;

  /// Screen reader text.
  final String semanticLabel;

  /// Whether selected.
  final bool isSelected;

  /// Whether this is the current month or year.
  final bool isCurrent;

  /// Tap handler; null when disabled.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final radius = s.cellRadius.clamp(0.0, s.controlRadius);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: SmartTappable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        selected: isSelected,
        focusRadius: radius,
        builder: (context, state) => AnimatedContainer(
          duration: scope.animation.transition,
          alignment: Alignment.center,
          decoration: isSelected
              ? s.selection(radius: radius)
              : BoxDecoration(
                  color: state.hovered
                      ? s.primaryTint
                      : s.fill.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(radius),
                  border: isCurrent
                      ? Border.all(color: s.primary, width: 1.5)
                      : null,
                ),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: s
                  .text(
                    15,
                    weight: isSelected || isCurrent
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: isSelected
                        ? s.onPrimary
                        : onTap == null
                        ? s.muted
                        : s.onSurface,
                  )
                  .copyWith(
                    decoration: onTap == null
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The twelve months of a year.
class SmartMonthGrid extends StatelessWidget {
  /// Creates a month grid.
  const SmartMonthGrid({
    super.key,
    required this.year,
    required this.selected,
    required this.firstDate,
    required this.lastDate,
    required this.onSelected,
    this.height = 320,
  });

  /// Year shown.
  final int year;

  /// Selected month.
  final DateTime? selected;

  /// Months before this one are disabled.
  final DateTime firstDate;

  /// Months after this one are disabled.
  final DateTime lastDate;

  /// Called with the first day of a month.
  final ValueChanged<DateTime> onSelected;

  /// Total height.
  final double height;

  @override
  Widget build(BuildContext context) {
    final l = SmartScope.stringsOf(context);
    final now = clock.now();
    Widget tile(int month) {
      final index = year * 12 + month;
      final enabled =
          index >= firstDate.year * 12 + firstDate.month &&
          index <= lastDate.year * 12 + lastDate.month;
      return SmartGridTile(
        label: l.shortMonths[month - 1],
        semanticLabel: l.format(DateTime(year, month), l.monthYearPattern),
        isSelected: selected?.year == year && selected?.month == month,
        isCurrent: now.year == year && now.month == month,
        onTap: enabled ? () => onSelected(DateTime(year, month)) : null,
      );
    }

    return SizedBox(
      height: height,
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 1; column <= 3; column++)
                    Expanded(child: tile(row * 3 + column)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A scrolling grid of years, opened at the selected one.
class SmartYearGrid extends StatefulWidget {
  /// Creates a year grid.
  const SmartYearGrid({
    super.key,
    required this.selected,
    required this.firstYear,
    required this.lastYear,
    required this.onSelected,
    this.height = 320,
  });

  /// Selected year.
  final int? selected;

  /// First year offered.
  final int firstYear;

  /// Last year offered.
  final int lastYear;

  /// Called with the chosen year.
  final ValueChanged<int> onSelected;

  /// Visible height.
  final double height;

  @override
  State<SmartYearGrid> createState() => _SmartYearGridState();
}

class _SmartYearGridState extends State<SmartYearGrid> {
  static const int _columns = 3;
  static const double _extent = kSmartMinTouchTarget + 8;
  late final ScrollController _scroll;

  @override
  void initState() {
    super.initState();
    final year = (widget.selected ?? clock.now().year).clamp(
      widget.firstYear,
      widget.lastYear,
    );
    final row = (year - widget.firstYear) ~/ _columns;
    final rows = (widget.lastYear - widget.firstYear) ~/ _columns + 1;
    final max = (rows * _extent - widget.height).clamp(0.0, double.infinity);
    _scroll = ScrollController(
      initialScrollOffset: (row * _extent - widget.height / 2 + _extent / 2)
          .clamp(0.0, max),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = SmartScope.stringsOf(context);
    final current = clock.now().year;
    return SizedBox(
      height: widget.height,
      child: GridView.builder(
        controller: _scroll,
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columns,
          mainAxisExtent: _extent,
        ),
        itemCount: widget.lastYear - widget.firstYear + 1,
        itemBuilder: (context, index) {
          final year = widget.firstYear + index;
          return SmartGridTile(
            label: l.number(year),
            semanticLabel: l.number(year),
            isSelected: year == widget.selected,
            isCurrent: year == current,
            onTap: () => widget.onSelected(year),
          );
        },
      ),
    );
  }
}
