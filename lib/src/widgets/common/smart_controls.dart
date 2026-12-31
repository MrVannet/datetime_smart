import 'package:material_ui/material_ui.dart';

import '../../constants/smart_defaults.dart';
import 'smart_scope.dart';

/// Interaction state passed to [SmartTappable] builders.
typedef SmartTapState = ({bool hovered, bool focused, bool pressed});

/// Accessible press, hover, focus and keyboard handling for custom controls.
class SmartTappable extends StatefulWidget {
  /// Creates a tappable. A null [onTap] disables it.
  const SmartTappable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.selected,
    this.haptics = true,
    this.focusRadius,
  });

  /// Called on tap, Enter or Space.
  final VoidCallback? onTap;

  /// Builds the visual for the current state.
  final Widget Function(BuildContext context, SmartTapState state) builder;

  /// Replaces the semantics of the content.
  final String? semanticLabel;

  /// Selected state announced by screen readers.
  final bool? selected;

  /// Whether to give haptic feedback.
  final bool haptics;

  /// Corner radius of the focus ring.
  final double? focusRadius;

  @override
  State<SmartTappable> createState() => _SmartTappableState();
}

class _SmartTappableState extends State<SmartTappable> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  void _tap() {
    if (widget.haptics) SmartScopeData.of(context).selectionHaptic();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final enabled = widget.onTap != null;
    final motion = scope.animation;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: enabled ? _tap : null,
      child: FocusableActionDetector(
        enabled: enabled,
        descendantsAreFocusable: false,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _tap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? _tap : null,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: AnimatedScale(
            scale: _pressed && motion.enabled ? motion.pressScale : 1,
            duration: motion.press,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  widget.focusRadius ?? scope.style.controlRadius,
                ),
                border: _focused
                    ? Border.all(color: scope.style.onSurface, width: 2)
                    : null,
              ),
              child: widget.builder(context, (
                hovered: _hovered && enabled,
                focused: _focused,
                pressed: _pressed,
              )),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emphasis of a [SmartButton].
enum SmartButtonKind {
  /// Filled with the primary colour.
  filled,

  /// Filled with a neutral tint.
  tonal,

  /// Text only.
  text,
}

/// A button drawn in the current style.
class SmartButton extends StatelessWidget {
  /// Creates a button. A null [onPressed] disables it.
  const SmartButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = SmartButtonKind.filled,
    this.icon,
    this.selected,
    this.compact = false,
  });

  /// Text.
  final String label;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Emphasis.
  final SmartButtonKind kind;

  /// Optional leading icon.
  final IconData? icon;

  /// Announces the button as a selectable option.
  final bool? selected;

  /// Reduces horizontal padding.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final enabled = onPressed != null;
    final filled = kind == SmartButtonKind.filled;
    final foreground = !enabled
        ? s.muted
        : switch (kind) {
            SmartButtonKind.filled => s.onPrimary,
            SmartButtonKind.tonal => s.onSurface,
            SmartButtonKind.text => s.primary,
          };
    return SmartTappable(
      onTap: onPressed,
      semanticLabel: label,
      selected: selected,
      builder: (context, state) => AnimatedContainer(
        duration: scope.animation.press,
        constraints: const BoxConstraints(minHeight: kSmartMinTouchTarget),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? s.tokens.spaceMd : s.tokens.spaceXl,
          vertical: s.tokens.spaceSm,
        ),
        decoration: filled && enabled
            ? s.selection(radius: s.controlRadius)
            : BoxDecoration(
                color: kind == SmartButtonKind.text && !state.hovered
                    ? s.fill.withValues(alpha: 0)
                    : state.hovered
                    ? s.primaryTint
                    : s.fill,
                borderRadius: BorderRadius.circular(s.controlRadius),
              ),
        foregroundDecoration: filled && state.hovered
            ? BoxDecoration(
                color: s.onPrimary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(s.controlRadius),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The check mark means selection is not shown by colour alone.
            if (icon != null || (selected ?? false))
              Padding(
                padding: EdgeInsetsDirectional.only(end: s.tokens.spaceSm),
                child: Icon(
                  icon ?? Icons.check_rounded,
                  size: 18,
                  color: foreground,
                ),
              ),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: s.text(15, weight: FontWeight.w600, color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A square icon button with a tooltip-like semantic label.
class SmartIconButton extends StatelessWidget {
  /// Creates an icon button. A null [onPressed] disables it.
  const SmartIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.size = kSmartMinTouchTarget,
  });

  /// Icon.
  final IconData icon;

  /// Screen reader label.
  final String label;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Uses the primary colour as background.
  final bool filled;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final active = filled && onPressed != null;
    return SmartTappable(
      onTap: onPressed,
      semanticLabel: label,
      focusRadius: size / 2,
      builder: (context, state) => AnimatedContainer(
        duration: scope.animation.press,
        width: size,
        height: size,
        decoration: active
            ? s.selection(radius: size / 2)
            : BoxDecoration(
                color: state.hovered
                    ? s.primaryTint
                    : filled
                    ? s.fill
                    : s.fill.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(size / 2),
              ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: onPressed == null
              ? s.muted.withValues(alpha: s.muted.a * 0.5)
              : active
              ? s.onPrimary
              : s.onSurface,
        ),
      ),
    );
  }
}

/// A row of mutually exclusive options with a sliding indicator.
class SmartSegmentedControl<T> extends StatelessWidget {
  /// Creates a segmented control.
  const SmartSegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Options and their labels, in order.
  final Map<T, String> options;

  /// Current option.
  final T value;

  /// Called with the chosen option.
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final index = options.keys.toList().indexOf(value);
    final radius = s.controlRadius;
    final count = options.length;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: s.fill,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        children: [
          if (index >= 0)
            Positioned.fill(
              child: AnimatedAlign(
                duration: scope.animation.selection,
                curve: scope.animation.springCurve,
                alignment: AlignmentDirectional(
                  count == 1 ? 0 : -1 + 2 * index / (count - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / count,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: s.selection(radius: radius - 2),
                  ),
                ),
              ),
            ),
          Row(
            children: [
              for (final MapEntry(:key, value: label) in options.entries)
                Expanded(
                  child: SmartTappable(
                    onTap: () => onChanged(key),
                    selected: key == value,
                    semanticLabel: label,
                    builder: (context, state) => Container(
                      constraints: const BoxConstraints(
                        minHeight: kSmartMinTouchTarget,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: s.text(
                          14,
                          weight: key == value
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: key == value ? s.onPrimary : s.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
