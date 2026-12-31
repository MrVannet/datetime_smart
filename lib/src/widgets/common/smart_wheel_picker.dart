import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'smart_scope.dart';
import 'smart_scroll_behavior.dart';

/// A snapping wheel of [items].
///
/// Can be dragged, flicked, tapped, moved with the arrow keys and adjusted by
/// screen readers. Several wheels are combined with [SmartWheelGroup].
class SmartWheelPicker<T> extends StatefulWidget {
  /// Creates a wheel.
  const SmartWheelPicker({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.labelBuilder,
    this.semanticLabel,
    this.looping = false,
    this.itemExtent = 44,
    this.visibleItems = 5,
    this.showIndicator = true,
  });

  /// Values, in order. Must not be empty.
  final List<T> items;

  /// Centred value. If missing from [items], the first item is centred.
  final T value;

  /// Called for each value that snaps into the centre.
  final ValueChanged<T> onChanged;

  /// Text of a value.
  final String Function(T item) labelBuilder;

  /// Name of the wheel for screen readers.
  final String? semanticLabel;

  /// Repeats the items endlessly.
  final bool looping;

  /// Height of one item, before text scaling.
  final double itemExtent;

  /// Number of items visible; use an odd number.
  final int visibleItems;

  /// Whether to draw the selection band. [SmartWheelGroup] draws its own.
  final bool showIndicator;

  @override
  State<SmartWheelPicker<T>> createState() => _SmartWheelPickerState<T>();
}

class _SmartWheelPickerState<T> extends State<SmartWheelPicker<T>> {
  late final FixedExtentScrollController _scroll;
  late int _position;
  bool _syncing = false;
  bool _focused = false;

  int _valueIndex() {
    final index = widget.items.indexOf(widget.value);
    return index < 0 ? 0 : index;
  }

  int _wrap(int position) => position % widget.items.length;

  @override
  void initState() {
    super.initState();
    _position = _valueIndex();
    _scroll = FixedExtentScrollController(initialItem: _position);
  }

  @override
  void didUpdateWidget(SmartWheelPicker<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _valueIndex();
    final outOfRange = !widget.looping && _position >= widget.items.length;
    if (outOfRange || _wrap(_position) != target) {
      final length = widget.items.length;
      var next = target;
      if (widget.looping) {
        // Take the shortest way round.
        var delta = (target - _wrap(_position)) % length;
        if (delta > length / 2) delta -= length;
        next = _position + delta;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync(next));
    }
  }

  Future<void> _sync(int position) async {
    if (!mounted || !_scroll.hasClients) return;
    setState(() => _position = position);
    _syncing = true;
    final motion = SmartScope.animationOf(context);
    if (motion.enabled) {
      await _scroll.animateToItem(
        position,
        duration: motion.transition,
        curve: motion.transitionCurve,
      );
    } else {
      _scroll.jumpToItem(position);
    }
    _syncing = false;
  }

  void _onItemChanged(int position) {
    if (_syncing || position == _position) return;
    setState(() => _position = position);
    SmartScopeData.of(context).selectionHaptic();
    widget.onChanged(widget.items[_wrap(position)]);
  }

  void _step(int delta) {
    final next = _position + delta;
    if (!widget.looping && (next < 0 || next >= widget.items.length)) return;
    final motion = SmartScope.animationOf(context);
    if (motion.enabled) {
      unawaited(
        _scroll.animateToItem(
          next,
          duration: motion.transition,
          curve: motion.transitionCurve,
        ),
      );
    } else {
      _scroll.jumpToItem(next);
    }
  }

  String? _labelAt(int position) {
    if (!widget.looping && (position < 0 || position >= widget.items.length)) {
      return null;
    }
    return widget.labelBuilder(widget.items[_wrap(position)]);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final extent = SmartWheelGroup.extentOf(context, widget.itemExtent);
    final height = extent * widget.visibleItems;

    final wheel = ScrollConfiguration(
      behavior: const SmartScrollBehavior(),
      child: ListWheelScrollView.useDelegate(
        controller: _scroll,
        itemExtent: extent,
        diameterRatio: 1.6,
        perspective: 0.004,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: _onItemChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.looping ? null : widget.items.length,
          builder: (context, position) {
            final active = position == _position;
            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    _labelAt(position)!,
                    maxLines: 1,
                    style: s.text(
                      active ? 20 : 17,
                      weight: active ? FontWeight.w700 : FontWeight.w400,
                      color: active ? s.onSurface : s.muted,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: _labelAt(_position),
      increasedValue: _labelAt(_position + 1),
      decreasedValue: _labelAt(_position - 1),
      onIncrease: _labelAt(_position + 1) == null ? null : () => _step(1),
      onDecrease: _labelAt(_position - 1) == null ? null : () => _step(-1),
      excludeSemantics: true,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: (node, event) {
          if (event is KeyUpEvent) return KeyEventResult.ignored;
          switch (event.logicalKey) {
            case LogicalKeyboardKey.arrowUp:
              _step(-1);
            case LogicalKeyboardKey.arrowDown:
              _step(1);
            default:
              return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
        child: SizedBox(
          height: height,
          child: GestureDetector(
            excludeFromSemantics: true,
            onTapUp: (details) => _step(
              ((details.localPosition.dy - height / 2) / extent).round(),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (widget.showIndicator || _focused)
                  SmartWheelIndicator(
                    height: extent,
                    filled: widget.showIndicator,
                    focused: _focused,
                  ),
                wheel,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The band marking the selected row of a wheel.
class SmartWheelIndicator extends StatelessWidget {
  /// Creates a band of the given [height].
  const SmartWheelIndicator({
    super.key,
    required this.height,
    this.filled = true,
    this.focused = false,
  });

  /// Row height.
  final double height;

  /// Whether to paint the background.
  final bool filled;

  /// Whether to paint a focus ring.
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: filled ? s.primaryTint : null,
        borderRadius: BorderRadius.circular(s.controlRadius),
        border: focused
            ? Border.all(color: s.onSurface, width: 2)
            : s.isGlass && filled
            ? Border.all(color: s.outline)
            : null,
      ),
    );
  }
}

/// Lays out wheels side by side over one selection band.
class SmartWheelGroup extends StatelessWidget {
  /// Creates a group. Give the wheels `showIndicator: false`.
  const SmartWheelGroup({
    super.key,
    required this.children,
    this.flex,
    this.labels,
  });

  /// Wheels.
  final List<Widget> children;

  /// Relative widths, one per wheel.
  final List<int>? flex;

  /// Optional unit names above the wheels.
  final List<String>? labels;

  /// Row height after text scaling.
  static double extentOf(BuildContext context, [double base = 44]) =>
      base * MediaQuery.textScalerOf(context).scale(16).clamp(16, 32) / 16;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    Widget row(List<Widget> cells) => Row(
      children: [
        for (final (i, cell) in cells.indexed)
          Expanded(flex: flex?[i] ?? 1, child: cell),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (labels case final labels?)
          ExcludeSemantics(
            child: row([
              for (final label in labels)
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: s.caption,
                ),
            ]),
          ),
        Stack(
          alignment: Alignment.center,
          children: [
            SmartWheelIndicator(height: extentOf(context)),
            row(children),
          ],
        ),
      ],
    );
  }
}
