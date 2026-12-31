import 'package:material_ui/material_ui.dart';

import '../../constants/smart_defaults.dart';
import '../../enums/smart_enums.dart';
import '../../themes/smart_datetime_theme.dart';
import 'smart_controls.dart';
import 'smart_scope.dart';
import 'smart_surface.dart';

/// Shared behaviour of every inline picker.
///
/// A picker can be used in three ways:
///
/// * **Uncontrolled:** pass an initial [value] and listen to [onChanged].
/// * **Controlled:** rebuild with a new [value] whenever it changes.
/// * **With a controller:** pass a [controller]; [value] is then ignored. The
///   caller owns and disposes the controller.
///
/// Supplying [onConfirm] or [onCancel] adds the matching buttons.
abstract class SmartPicker<T extends Object> extends StatefulWidget {
  /// Creates a picker.
  const SmartPicker({
    super.key,
    this.value,
    this.controller,
    this.onChanged,
    this.onConfirm,
    this.onCancel,
    this.title,
    this.showSurface = true,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  });

  /// Selected value.
  final T? value;

  /// External holder of the selected value.
  final ValueNotifier<T?>? controller;

  /// Called when the user selects a value.
  final ValueChanged<T>? onChanged;

  /// Called with the value when the confirm button is pressed.
  final ValueChanged<T>? onConfirm;

  /// Called when the cancel button is pressed.
  final VoidCallback? onCancel;

  /// Optional heading.
  final String? title;

  /// Whether to draw the style's container behind the picker.
  final bool showSurface;

  /// Design style; inherited when null.
  final SmartDateTimeStyle? style;

  /// Language; inherited when null.
  final Locale? locale;

  /// Theme override; inherited when null.
  final SmartDateTimeTheme? theme;

  /// Turns motion on or off; inherited when null.
  final bool? enableAnimation;

  /// Turns haptics on or off; inherited when null.
  final bool? enableHaptics;
}

/// State counterpart of [SmartPicker]; subclasses only build their body.
abstract class SmartPickerState<T extends Object, W extends SmartPicker<T>>
    extends State<W> {
  T? _internal;

  /// Current value.
  T? get value =>
      widget.controller == null ? _internal : widget.controller!.value;

  /// Widest useful layout.
  double get maxWidth => kSmartPickerMaxWidth;

  @override
  void initState() {
    super.initState();
    _internal = widget.value;
    widget.controller?.addListener(_controllerChanged);
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_controllerChanged);
      widget.controller?.addListener(_controllerChanged);
      valueReplaced();
    }
    if (oldWidget.value != widget.value) {
      final changed = _internal != widget.value;
      _internal = widget.value;
      if (changed && widget.controller == null) valueReplaced();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_controllerChanged);
    super.dispose();
  }

  bool _selecting = false;

  void _controllerChanged() {
    if (!_selecting) valueReplaced();
    if (mounted) setState(() {});
  }

  /// Called when the value changed from outside, not through [select].
  void valueReplaced() {}

  /// Stores a selection made by the user. Null means "incomplete": it clears
  /// the value without calling [SmartPicker.onChanged].
  void select(T? next) {
    if (next == value) return;
    _selecting = true;
    if (widget.controller case final controller?) {
      controller.value = next;
    } else {
      setState(() => _internal = next);
    }
    _selecting = false;
    if (next != null) widget.onChanged?.call(next);
  }

  /// Builds the picker without surface, title or buttons.
  Widget buildPicker(BuildContext context, SmartScopeData scope);

  @override
  Widget build(BuildContext context) => SmartScope(
    style: widget.style,
    locale: widget.locale,
    theme: widget.theme,
    enableAnimation: widget.enableAnimation,
    enableHaptics: widget.enableHaptics,
    child: Builder(
      builder: (context) {
        final scope = SmartScopeData.of(context);
        Widget content = buildPicker(context, scope);
        if (widget.title != null ||
            widget.onConfirm != null ||
            widget.onCancel != null) {
          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.title case final title?) SmartPickerTitle(title),
              content,
              if (widget.onConfirm != null || widget.onCancel != null)
                SmartPickerActions(
                  onCancel: widget.onCancel,
                  onConfirm: widget.onConfirm == null || value == null
                      ? null
                      : () => widget.onConfirm!(value!),
                  showConfirm: widget.onConfirm != null,
                ),
            ],
          );
        }
        if (!widget.showSurface) return content;
        return Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SmartSurface(child: content),
          ),
        );
      },
    ),
  );
}

/// Heading of a picker.
class SmartPickerTitle extends StatelessWidget {
  /// Creates a heading, optionally with a prominent [headline] below it.
  const SmartPickerTitle(this.title, {super.key, this.headline});

  /// Small heading.
  final String title;

  /// Current selection.
  final String? headline;

  @override
  Widget build(BuildContext context) {
    final s = SmartScope.styleOf(context);
    return Padding(
      padding: EdgeInsets.only(bottom: s.tokens.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: headline == null ? s.title : s.caption),
          ),
          if (headline case final headline?) ...[
            const SizedBox(height: 2),
            Semantics(
              liveRegion: true,
              child: Text(headline, style: s.text(22, weight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The cancel and confirm buttons of a picker.
class SmartPickerActions extends StatelessWidget {
  /// Creates the buttons. A null [onConfirm] disables confirmation.
  const SmartPickerActions({
    super.key,
    this.onCancel,
    this.onConfirm,
    this.showConfirm = true,
  });

  /// Called by the cancel button, which is hidden when null.
  final VoidCallback? onCancel;

  /// Called by the confirm button.
  final VoidCallback? onConfirm;

  /// Whether the confirm button is shown.
  final bool showConfirm;

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final gap = scope.style.tokens.spaceMd;
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: Row(
        children: [
          if (onCancel != null)
            Expanded(
              child: SmartButton(
                label: scope.strings.cancel,
                kind: SmartButtonKind.tonal,
                compact: true,
                onPressed: onCancel,
              ),
            ),
          if (onCancel != null && showConfirm) SizedBox(width: gap),
          if (showConfirm)
            Expanded(
              child: SmartButton(
                label: scope.strings.confirm,
                compact: true,
                onPressed: onConfirm,
              ),
            ),
        ],
      ),
    );
  }
}
