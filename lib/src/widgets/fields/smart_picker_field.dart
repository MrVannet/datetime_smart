import 'package:material_ui/material_ui.dart';

import '../../enums/smart_enums.dart';
import '../../localization/smart_localizations.dart';
import '../../themes/smart_datetime_theme.dart';
import '../common/smart_controls.dart';
import '../common/smart_scope.dart';

/// Options shared by all picker form fields.
@immutable
class SmartFieldOptions {
  /// Creates options.
  const SmartFieldOptions({
    this.labelText,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.decoration,
    this.readOnly = false,
    this.showClearButton = true,
    this.presentation = SmartPresentation.adaptive,
    this.focusNode,
    this.style,
    this.locale,
    this.theme,
    this.enableAnimation,
    this.enableHaptics,
  });

  /// Label.
  final String? labelText;

  /// Text shown while empty; a localized prompt by default.
  final String? hintText;

  /// Text below the field.
  final String? helperText;

  /// Leading widget; an icon for the kind of field by default.
  final Widget? prefixIcon;

  /// Trailing widget, shown after the clear button.
  final Widget? suffixIcon;

  /// Base decoration; replaces the style's default one.
  final InputDecoration? decoration;

  /// Shows the value normally but does not open the picker.
  final bool readOnly;

  /// Whether a filled field can be cleared.
  final bool showClearButton;

  /// How the picker opens. [SmartPresentation.inline] expands it below the
  /// field, and changes apply immediately.
  final SmartPresentation presentation;

  /// Focus node, owned by the caller.
  final FocusNode? focusNode;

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

/// Base of every picker form field.
///
/// Subclasses describe how to format, open and embed their picker; this class
/// handles the [Form] integration, controller, clear button and focus.
abstract class SmartPickerField<T extends Object> extends FormField<T> {
  /// Creates a field.
  SmartPickerField({
    super.key,
    this.controller,
    T? initialValue,
    this.onChanged,
    super.onSaved,
    super.validator,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    this.options = const SmartFieldOptions(),
  }) : assert(
         controller == null || initialValue == null,
         'Set the initial value on the controller',
       ),
       super(
         initialValue: controller?.value ?? initialValue,
         builder: (state) => (state as SmartPickerFieldState<T>).buildField(),
       );

  /// External holder of the value, owned by the caller.
  final ValueNotifier<T?>? controller;

  /// Called when the user picks or clears a value.
  final ValueChanged<T?>? onChanged;

  /// Appearance and behaviour.
  final SmartFieldOptions options;

  /// Default leading icon.
  IconData get icon;

  /// Default hint.
  String hint(SmartDateTimeLocalizations strings);

  /// Text for [value].
  String format(T value, SmartScopeData scope);

  /// Opens the modal picker.
  Future<T?> open(BuildContext context, T? value);

  /// Builds the picker for [SmartPresentation.inline].
  Widget buildInline(BuildContext context, T? value, ValueChanged<T> onChanged);

  @override
  SmartPickerFieldState<T> createState() => SmartPickerFieldState<T>();
}

/// State of a [SmartPickerField].
class SmartPickerFieldState<T extends Object> extends FormFieldState<T> {
  SmartPickerField<T> get _field => widget as SmartPickerField<T>;

  FocusNode? _ownFocus;
  FocusNode get _focus =>
      _field.options.focusNode ?? (_ownFocus ??= FocusNode());
  bool _expanded = false;
  bool _opening = false;

  // Kept because a rebuilt widget reports its controller's current value.
  late final T? _initialValue;

  @override
  void initState() {
    super.initState();
    _initialValue = widget.initialValue;
    _field.controller?.addListener(_controllerChanged);
  }

  @override
  void didUpdateWidget(SmartPickerField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != _field.controller) {
      oldWidget.controller?.removeListener(_controllerChanged);
      _field.controller?.addListener(_controllerChanged);
      if (_field.controller != null) setValue(_field.controller!.value);
    }
  }

  @override
  void dispose() {
    _field.controller?.removeListener(_controllerChanged);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _controllerChanged() {
    final next = _field.controller!.value;
    if (next != value) super.didChange(next);
  }

  @override
  void didChange(T? value) {
    super.didChange(value);
    if (_field.controller?.value != value) _field.controller?.value = value;
  }

  @override
  void reset() {
    super.reset();
    setValue(_initialValue);
    _field.controller?.value = _initialValue;
  }

  void _userChanged(T? value) {
    didChange(value);
    _field.onChanged?.call(value);
  }

  bool get _canOpen => _field.enabled && !_field.options.readOnly;

  Future<void> _activate(BuildContext context) async {
    if (!_canOpen || _opening) return;
    _focus.requestFocus();
    if (_field.options.presentation == SmartPresentation.inline) {
      setState(() => _expanded = !_expanded);
      return;
    }
    _opening = true;
    try {
      final picked = await _field.open(context, value);
      if (picked != null && mounted) _userChanged(picked);
    } finally {
      _opening = false;
    }
  }

  /// Builds the field. Called by [SmartPickerField].
  Widget buildField() {
    final options = _field.options;
    return SmartScope(
      style: options.style,
      locale: options.locale,
      theme: options.theme,
      enableAnimation: options.enableAnimation,
      enableHaptics: options.enableHaptics,
      child: Builder(
        builder: (context) {
          final scope = SmartScopeData.of(context);
          final motion = scope.animation;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInput(context, scope),
              if (options.presentation == SmartPresentation.inline)
                AnimatedSize(
                  duration: motion.enabled
                      ? motion.transition
                      : const Duration(microseconds: 1),
                  curve: motion.transitionCurve,
                  alignment: Alignment.topCenter,
                  child: _expanded && _canOpen
                      ? Padding(
                          padding: EdgeInsets.only(
                            top: scope.style.tokens.spaceSm,
                          ),
                          child: _field.buildInline(
                            context,
                            value,
                            _userChanged,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInput(BuildContext context, SmartScopeData scope) {
    final options = _field.options;
    final s = scope.style;
    final l = scope.strings;
    final current = value;
    final text = current == null ? null : _field.format(current, scope);
    final hint = options.hintText ?? _field.hint(l);
    final enabled = _field.enabled;
    final radius = BorderRadius.circular(s.controlRadius);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    final decoration =
        (options.decoration ??
                InputDecoration(
                  filled: true,
                  fillColor: s.fill,
                  border: border(s.outline),
                  enabledBorder: border(s.outline),
                  disabledBorder: border(s.outline),
                  focusedBorder: border(s.primary, 2),
                  errorBorder: border(s.error),
                  focusedErrorBorder: border(s.error, 2),
                  labelStyle: s.body.copyWith(color: s.muted),
                  hintStyle: s.body.copyWith(color: s.muted),
                  helperStyle: s.text(12, color: s.muted),
                  errorStyle: s.text(12, color: s.error),
                  errorMaxLines: 3,
                ))
            .copyWith(
              labelText: options.labelText,
              hintText: hint,
              helperText: options.helperText,
              errorText: errorText,
              enabled: enabled,
              prefixIcon:
                  options.prefixIcon ??
                  Icon(_field.icon, size: 20, color: s.muted),
              suffixIcon: _buildSuffix(scope, text != null),
            );

    // Actions must be above the focus node to receive its key events.
    return Actions(
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activate(context),
        ),
      },
      child: Focus(
        focusNode: _focus,
        canRequestFocus: enabled,
        onFocusChange: (_) => setState(() {}),
        child: Semantics(
          container: true,
          button: _canOpen,
          enabled: enabled,
          readOnly: options.readOnly,
          label: options.labelText ?? hint,
          value: text ?? '',
          hint: errorText,
          onTap: _canOpen ? () => _activate(context) : null,
          child: MouseRegion(
            cursor: _canOpen
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _canOpen ? () => _activate(context) : null,
              child: Material(
                type: MaterialType.transparency,
                child: InputDecorator(
                  decoration: decoration,
                  isEmpty: text == null,
                  isFocused: _focus.hasFocus,
                  child: ExcludeSemantics(
                    child: Text(
                      text ?? '',
                      style: s.body.copyWith(
                        color: enabled ? s.onSurface : s.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffix(SmartScopeData scope, bool hasValue) {
    final options = _field.options;
    final clear = hasValue && options.showClearButton && _canOpen
        ? SmartIconButton(
            icon: Icons.close_rounded,
            label: scope.strings.clear,
            onPressed: () => _userChanged(null),
          )
        : null;
    if (clear == null || options.suffixIcon == null) {
      return clear ?? options.suffixIcon;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [clear, options.suffixIcon!],
    );
  }
}
