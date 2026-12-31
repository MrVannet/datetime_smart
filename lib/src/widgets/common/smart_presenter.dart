import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../animations/smart_animation.dart';
import '../../constants/smart_defaults.dart';
import '../../enums/smart_enums.dart';
import '../../localization/smart_localizations.dart';
import '../../themes/smart_datetime_theme.dart';
import 'smart_picker.dart';
import 'smart_scope.dart';
import 'smart_surface.dart';

/// Opens [builder] in a modal picker with confirm and cancel buttons.
///
/// Every `Smart…Picker.show` method uses this, and so can custom pickers. The
/// builder must read and write the given notifier; its value is returned on
/// confirmation. Completes with null when cancelled or dismissed.
///
/// [popover][SmartPresentation.popover] panels are anchored to [context], so
/// pass the context of the button that opens them.
Future<T?> showSmartPicker<T extends Object>({
  required BuildContext context,
  required Widget Function(BuildContext context, ValueNotifier<T?> value)
  builder,
  required String Function(SmartDateTimeLocalizations strings) title,
  String Function(T value, SmartDateTimeLocalizations strings)? headline,
  T? initialValue,
  SmartPresentation presentation = SmartPresentation.adaptive,
  SmartDateTimeStyle? style,
  Locale? locale,
  SmartDateTimeTheme? theme,
  bool? enableAnimation,
  bool? enableHaptics,
  double maxWidth = kSmartPickerMaxWidth,
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final inherited = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );
  final motion = (theme?.animation ?? SmartScope.animationOf(context))
      .copyWith(enabled: enableAnimation)
      .resolve(context);
  final effective = switch (presentation) {
    SmartPresentation.adaptive || SmartPresentation.inline =>
      MediaQuery.sizeOf(context).width < kSmartCompactWidth
          ? SmartPresentation.bottomSheet
          : SmartPresentation.dialog,
    _ => presentation,
  };

  Rect? anchor;
  if (effective == SmartPresentation.popover) {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      anchor =
          box.localToGlobal(
            Offset.zero,
            ancestor: navigator.context.findRenderObject(),
          ) &
          box.size;
    }
  }

  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierLabel: SmartDateTimeLocalizations.of(
        context,
        locale: locale,
      ).cancel,
      barrierColor: effective == SmartPresentation.popover
          ? const Color(0x1F000000)
          : const Color(0x73000000),
      transitionDuration: motion.enabled
          ? motion.selectionDuration
          : Duration.zero,
      pageBuilder: (context, _, _) => inherited.wrap(
        SmartScope(
          style: style,
          locale: locale,
          theme: theme,
          enableAnimation: enableAnimation,
          enableHaptics: enableHaptics,
          child: _PickerHost<T>(
            presentation: effective,
            anchor: anchor,
            maxWidth: maxWidth,
            initialValue: initialValue,
            title: title,
            headline: headline,
            builder: builder,
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) =>
          _buildTransition(animation, child, effective, motion),
    ),
  );
}

Widget _buildTransition(
  Animation<double> animation,
  Widget child,
  SmartPresentation presentation,
  SmartAnimation motion,
) {
  if (!motion.enabled) return child;
  final sprung = CurvedAnimation(
    parent: animation,
    curve: motion.springCurve,
    reverseCurve: Curves.easeInCubic,
  );
  if (presentation == SmartPresentation.bottomSheet) {
    return SlideTransition(
      position: Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(sprung),
      child: child,
    );
  }
  // An Opacity ancestor would stop BackdropFilter from seeing the page, so
  // the fade ends as early as possible.
  return FadeTransition(
    opacity: CurvedAnimation(
      parent: animation,
      curve: const Interval(0, 0.4, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    ),
    child: presentation == SmartPresentation.fullscreen
        ? SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(sprung),
            child: child,
          )
        : ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(sprung),
            child: child,
          ),
  );
}

class _PickerHost<T extends Object> extends StatefulWidget {
  const _PickerHost({
    required this.presentation,
    required this.anchor,
    required this.maxWidth,
    required this.initialValue,
    required this.title,
    required this.headline,
    required this.builder,
  });

  final SmartPresentation presentation;
  final Rect? anchor;
  final double maxWidth;
  final T? initialValue;
  final String Function(SmartDateTimeLocalizations) title;
  final String Function(T, SmartDateTimeLocalizations)? headline;
  final Widget Function(BuildContext, ValueNotifier<T?>) builder;

  @override
  State<_PickerHost<T>> createState() => _PickerHostState<T>();
}

class _PickerHostState<T extends Object> extends State<_PickerHost<T>> {
  late final ValueNotifier<T?> _value = ValueNotifier(widget.initialValue);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _confirm() {
    final scope = SmartScopeData.of(context);
    SmartHaptics.confirm(enabled: scope.enableHaptics);
    Navigator.of(context).pop(_value.value);
  }

  @override
  Widget build(BuildContext context) {
    final scope = SmartScopeData.of(context);
    final s = scope.style;
    final media = MediaQuery.of(context);
    final isSheet = widget.presentation == SmartPresentation.bottomSheet;
    final isFullscreen = widget.presentation == SmartPresentation.fullscreen;

    final body = Column(
      mainAxisSize: isFullscreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isSheet)
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: EdgeInsets.only(bottom: s.tokens.spaceMd),
              decoration: BoxDecoration(
                color: s.muted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ValueListenableBuilder<T?>(
          valueListenable: _value,
          builder: (context, value, _) => SmartPickerTitle(
            widget.title(scope.strings),
            headline: widget.headline == null
                ? null
                : value == null
                ? '–'
                : widget.headline!(value, scope.strings),
          ),
        ),
        Flexible(
          fit: isFullscreen ? FlexFit.tight : FlexFit.loose,
          child: SingleChildScrollView(child: widget.builder(context, _value)),
        ),
        ValueListenableBuilder<T?>(
          valueListenable: _value,
          builder: (context, value, _) => SmartPickerActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: value == null ? null : _confirm,
          ),
        ),
      ],
    );

    final Widget panel = Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: widget.title(scope.strings),
      child: isFullscreen
          ? Material(
              color: s.surface.withValues(alpha: 1),
              child: SafeArea(
                minimum: EdgeInsets.all(s.tokens.spaceLg),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: widget.maxWidth),
                    child: body,
                  ),
                ),
              ),
            )
          : ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widget.maxWidth),
              child: SmartSurface(child: body),
            ),
    );
    if (isFullscreen) return panel;

    final positioned = switch (widget.presentation) {
      SmartPresentation.bottomSheet => Align(
        alignment: Alignment.bottomCenter,
        child: _DragToDismiss(child: panel),
      ),
      SmartPresentation.popover when widget.anchor != null =>
        CustomSingleChildLayout(
          delegate: _PopoverLayout(widget.anchor!, media.padding),
          child: panel,
        ),
      _ => Center(child: panel),
    };
    if (widget.presentation == SmartPresentation.popover &&
        widget.anchor != null) {
      return positioned;
    }
    return AnimatedPadding(
      duration: scope.animation.transition,
      padding: media.viewInsets,
      child: SafeArea(
        minimum: EdgeInsets.all(isSheet ? s.tokens.spaceSm : s.tokens.spaceLg),
        child: positioned,
      ),
    );
  }
}

class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout(this.anchor, this.padding);

  final Rect anchor;
  final EdgeInsets padding;
  static const double _gap = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest)
          .deflate(padding + const EdgeInsets.all(_gap));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final below = anchor.bottom + _gap;
    final fitsBelow = below + child.height <= size.height - padding.bottom;
    final y = fitsBelow ? below : anchor.top - _gap - child.height;
    final top = padding.top + _gap;
    final left = padding.left + _gap;
    return Offset(
      (anchor.center.dx - child.width / 2).clamp(
        left,
        math.max(left, size.width - child.width - padding.right - _gap),
      ),
      y.clamp(
        top,
        math.max(top, size.height - child.height - padding.bottom - _gap),
      ),
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.anchor != anchor || old.padding != padding;
}

/// Lets a sheet be dragged down, springing back if released early.
class _DragToDismiss extends StatefulWidget {
  const _DragToDismiss({required this.child});

  final Widget child;

  @override
  State<_DragToDismiss> createState() => _DragToDismissState();
}

class _DragToDismissState extends State<_DragToDismiss>
    with SingleTickerProviderStateMixin {
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _end(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final height = context.size?.height ?? 400;
    if (velocity > 700 || _offset.value > height * 0.35) {
      Navigator.of(context).pop();
      return;
    }
    final motion = SmartScope.animationOf(context);
    if (motion.enabled) {
      _offset.animateWith(
        SpringSimulation(motion.spring, _offset.value, 0, velocity),
      );
    } else {
      _offset.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onVerticalDragUpdate: (d) =>
        _offset.value = math.max(0, _offset.value + d.primaryDelta!),
    onVerticalDragEnd: _end,
    child: AnimatedBuilder(
      animation: _offset,
      builder: (context, child) =>
          Transform.translate(offset: Offset(0, _offset.value), child: child),
      child: widget.child,
    ),
  );
}
