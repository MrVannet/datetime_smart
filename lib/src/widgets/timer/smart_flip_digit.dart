import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/smart_scope.dart';

/// One card of a split-flap display that flips when [text] changes.
class SmartFlipCard extends StatefulWidget {
  /// Creates a card.
  const SmartFlipCard({super.key, required this.text, this.fontSize = 44});

  /// Text shown.
  final String text;

  /// Text size; the card scales with it.
  final double fontSize;

  @override
  State<SmartFlipCard> createState() => _SmartFlipCardState();
}

class _SmartFlipCardState extends State<SmartFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    value: 1,
  );
  late String _from = widget.text;

  @override
  void didUpdateWidget(SmartFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    _from = oldWidget.text;
    final motion = SmartScope.animationOf(context);
    if (motion.enabled) {
      _flip
        ..duration = motion.selection
        ..forward(from: 0);
    } else {
      _flip.value = 1;
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  Widget _half(String text, {required bool top}) {
    final s = SmartScope.styleOf(context);
    final size = widget.fontSize;
    final radius = Radius.circular(math.min(s.controlRadius, size * 0.25));
    return ClipRect(
      child: Align(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        heightFactor: 0.5,
        child: Container(
          width: size * 0.95,
          height: size * 1.5,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // Opaque even on glass: the halves overlap while flipping.
            color: Color.alphaBlend(
              s.onSurface.withValues(alpha: top ? 0.10 : 0.14),
              s.surface.withValues(alpha: 1),
            ),
            borderRadius: BorderRadius.all(radius),
          ),
          child: Text(
            text,
            textScaler: TextScaler.noScaling,
            style: s.text(size, weight: FontWeight.w700).copyWith(height: 1),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _flip,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_flip.value);
        final firstHalf = t < 0.5;
        Matrix4 tilt(double angle) => Matrix4.identity()
          ..setEntry(3, 2, 0.004)
          ..rotateX(angle);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                _half(widget.text, top: true),
                if (firstHalf)
                  Transform(
                    alignment: Alignment.bottomCenter,
                    transform: tilt(-t * math.pi),
                    child: _half(_from, top: true),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Stack(
              children: [
                _half(t < 1 ? _from : widget.text, top: false),
                if (!firstHalf && t < 1)
                  Transform(
                    alignment: Alignment.topCenter,
                    transform: tilt((1 - t) * math.pi),
                    child: _half(widget.text, top: false),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
