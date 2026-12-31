import 'package:datetime_smart/datetime_smart.dart';
import 'package:material_ui/material_ui.dart';

ThemeData buildAppTheme(SmartDateTimeTheme smart, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: smart.tokens.primary,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamilyFallback: const ['NotoSansKhmer'],
    scaffoldBackgroundColor: dark ? smart.tokens.dark : smart.tokens.light,
    extensions: [smart],
  );
}

/// Soft coloured page background that gives glass surfaces something to blur.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = SmartDateTimeTheme.of(context).tokens;
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? tokens.dark : tokens.light;
    Color tint(Color color, double amount) => Color.lerp(base, color, amount)!;
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    tint(tokens.primary, dark ? 0.35 : 0.22),
                    base,
                    tint(tokens.secondary, dark ? 0.28 : 0.30),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
