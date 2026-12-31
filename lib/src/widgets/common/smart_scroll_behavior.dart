import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

/// Lets paged and wheel scrollables be dragged with a mouse, without
/// scrollbars.
class SmartScrollBehavior extends MaterialScrollBehavior {
  /// Creates the behaviour.
  const SmartScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Rounds [extent] down to an eighth of a pixel.
///
/// Sums of thousands of such extents are exact in floating point. Flutter
/// asserts this for long fixed-extent lists.
double snapExtent(double extent) => (extent * 8).floorToDouble() / 8;

/// Gives a [PageView] with many pages a width whose page extents are exact.
class SmartSnappedWidth extends StatelessWidget {
  /// Creates the box. [pages] is the number of pages visible at once.
  const SmartSnappedWidth({super.key, this.pages = 1, required this.child});

  /// Pages visible at once.
  final int pages;

  /// The page view.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Center(
      child: SizedBox(
        width: snapExtent(constraints.maxWidth / pages) * pages,
        child: child,
      ),
    ),
  );
}
