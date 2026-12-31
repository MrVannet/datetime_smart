import 'package:datetime_smart/datetime_smart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  DateTime jan(int d) => DateTime(2025, 1, d);

  group('fields', () {
    testWidgets('validate, pick, save, clear and reset', (tester) async {
      final form = GlobalKey<FormState>();
      DateTime? saved;
      final changes = <DateTime?>[];
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            Form(
              key: form,
              child: Builder(
                builder: (context) => SmartDateField(
                  options: const SmartFieldOptions(labelText: 'Due'),
                  validator: SmartDateField.validatorOf(
                    context,
                    const SmartDateValidator(isRequired: true),
                  ),
                  onChanged: changes.add,
                  onSaved: (d) => saved = d,
                ),
              ),
            ),
          ),
        );
        expect(form.currentState!.validate(), isFalse);
        await tester.pumpAndSettle();
        expect(find.text('This field is required'), findsOneWidget);
        await tester.tap(find.byType(SmartDateField));
        await tester.pumpAndSettle();
        await tester.tap(day(jan(20)));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm'));
        await tester.pumpAndSettle();
        expect(find.text('20 Jan 2025'), findsOneWidget);
        expect(form.currentState!.validate(), isTrue);
        form.currentState!.save();
        expect(saved, jan(20));
        await tester.tap(find.bySemanticsLabel('Clear'));
        await tester.pumpAndSettle();
        expect(changes, [jan(20), null]);
        expect(find.byType(SmartCalendar), findsNothing);
      });
    });

    testWidgets('a controller stays in sync, also on reset', (tester) async {
      final form = GlobalKey<FormState>();
      final controller = ValueNotifier<Duration?>(const Duration(minutes: 5));
      addTearDown(controller.dispose);
      Widget app() => testApp(
        Form(
          key: form,
          child: SmartDurationField(controller: controller),
        ),
      );
      await tester.pumpWidget(app());
      controller.value = const Duration(hours: 1);
      await tester.pump();
      expect(find.text('01:00:00'), findsOneWidget);
      await tester.pumpWidget(app());
      form.currentState!.reset();
      await tester.pumpAndSettle();
      expect(controller.value, const Duration(minutes: 5));
      expect(find.text('00:05:00'), findsOneWidget);
    });

    testWidgets('disabled and read-only fields do not open', (tester) async {
      await tester.pumpWidget(
        testApp(
          Column(
            children: [
              SmartTimeField(
                enabled: false,
                initialValue: const TimeOfDay(hour: 9, minute: 0),
              ),
              SmartDateField(
                initialValue: jan(5),
                options: const SmartFieldOptions(readOnly: true),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(SmartTimeField));
      await tester.tap(find.byType(SmartDateField));
      await tester.pumpAndSettle();
      expect(find.text('Confirm'), findsNothing);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('inline presentation expands with the keyboard', (
      tester,
    ) async {
      DateTime? picked;
      await atTime(tester, () async {
        await tester.pumpWidget(
          testApp(
            SmartDateField(
              onChanged: (d) => picked = d,
              options: const SmartFieldOptions(
                presentation: SmartPresentation.inline,
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        await tester.tap(day(jan(8)));
        await tester.pumpAndSettle();
      });
      expect(picked, jan(8));
      expect(find.text('8 Jan 2025'), findsOneWidget);
    });

    testWidgets('all kinds format and open', (tester) async {
      await atTime(tester, () async {
        for (final presentation in [
          SmartPresentation.dialog,
          SmartPresentation.inline,
        ]) {
          final options = SmartFieldOptions(presentation: presentation);
          final fields = <(Widget, String)>[
            (
              SmartTimeField(
                options: options,
                initialValue: const TimeOfDay(hour: 9, minute: 5),
              ),
              '9:05 AM',
            ),
            (
              SmartDateTimeField(options: options, initialValue: testNow),
              '15 Jan 2025, 10:08 AM',
            ),
            (
              SmartDateRangeField(
                options: options,
                initialValue: SmartDateRange(jan(1), jan(2)),
              ),
              '1 Jan 2025 – 2 Jan 2025',
            ),
            (
              SmartDurationField(
                options: options,
                initialValue: const Duration(minutes: 1),
              ),
              '00:01:00',
            ),
          ];
          for (final (field, text) in fields) {
            await tester.pumpWidget(testApp(field));
            expect(find.text(text), findsOneWidget);
            await tester.tap(find.text(text));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            if (presentation == SmartPresentation.dialog) {
              await tester.tap(find.text('Confirm'));
              await tester.pumpAndSettle();
              expect(find.text(text), findsOneWidget);
            }
            await tester.pumpWidget(const SizedBox());
          }
        }
      });
    });
  });

  group('theme', () {
    Future<SmartScopeData> resolve(
      WidgetTester tester,
      SmartDateTimeTheme theme, {
      Brightness brightness = Brightness.light,
      MediaQueryData Function(MediaQueryData)? media,
    }) async {
      late SmartScopeData data;
      await tester.pumpWidget(
        testApp(
          SmartScope(
            child: Builder(
              builder: (context) {
                data = SmartScopeData.of(context);
                return const SizedBox();
              },
            ),
          ),
          theme: theme,
          brightness: brightness,
          media: media,
        ),
      );
      await tester.pumpAndSettle();
      return data;
    }

    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    testWidgets('every style has readable text', (tester) async {
      for (final style in SmartDateTimeStyle.values) {
        for (final brightness in Brightness.values) {
          final s = (await resolve(
            tester,
            SmartDateTimeTheme(style: style, enableBlur: false),
            brightness: brightness,
          )).style;
          final surface = s.surface.withValues(alpha: 1);
          final reason = '${style.name} ${brightness.name}';
          expect(
            contrast(s.onSurface, surface),
            greaterThan(7),
            reason: 'text, $reason',
          );
          expect(
            contrast(Color.alphaBlend(s.muted, surface), surface),
            greaterThan(4.5),
            reason: 'secondary text, $reason',
          );
          expect(
            contrast(s.onPrimary, s.primary),
            greaterThan(4.5),
            reason: 'selection, $reason',
          );
          expect(
            contrast(s.primary, surface),
            greaterThan(3),
            reason: 'primary, $reason',
          );
        }
      }
    });

    testWidgets('adaptive follows the platform', (tester) async {
      for (final (platform, style) in [
        (TargetPlatform.iOS, SmartDateTimeStyle.cupertino),
        (TargetPlatform.android, SmartDateTimeStyle.material3),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        final data = await resolve(tester, const SmartDateTimeTheme());
        expect(data.style.style, style);
        await tester.pumpWidget(const SizedBox());
      }
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('live theme changes apply', (tester) async {
      const tokens = SmartDateTimeTokens(primary: Color(0xFFAA0000));
      final before = await resolve(
        tester,
        const SmartDateTimeTheme(style: SmartDateTimeStyle.minimal),
      );
      final after = await resolve(
        tester,
        const SmartDateTimeTheme(
          style: SmartDateTimeStyle.minimal,
          tokens: tokens,
        ),
      );
      expect(before.style.primary, isNot(after.style.primary));
      expect(after.style.primary, tokens.primary);
    });

    testWidgets('accessibility settings are respected', (tester) async {
      final data = await resolve(
        tester,
        const SmartDateTimeTheme(style: SmartDateTimeStyle.liquidGlass),
        media: (m) => m.copyWith(disableAnimations: true, highContrast: true),
      );
      expect(data.animation.enabled, isFalse);
      expect(data.style.enableBlur, isFalse);
      expect(data.style.borderWidth, 2);
    });

    testWidgets('glass blurs once and has a fallback', (tester) async {
      Future<void> pump(bool blur) async {
        await tester.pumpWidget(
          testApp(
            const SmartGlass(child: SmartGlass(child: Text('nested'))),
            theme: SmartDateTimeTheme(enableBlur: blur),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump(true);
      expect(find.byType(BackdropFilter), findsOneWidget);
      await pump(false);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    test('lerp and copyWith', () {
      const a = SmartDateTimeTheme();
      final b = a.copyWith(
        style: SmartDateTimeStyle.oled,
        tokens: const SmartDateTimeTokens().copyWith(radius: 12),
      );
      expect(a.lerp(b, 0.5).tokens.radius, 18);
      expect(a.lerp(b, 0.9).style, SmartDateTimeStyle.oled);
      expect(a.lerp(null, 1), a);
    });
  });

  testWidgets('locale can differ per component', (tester) async {
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          const Column(
            children: [
              SmartCalendar(),
              SmartCalendar(locale: Locale('km')),
              SmartCalendar(locale: Locale('fr')),
            ],
          ),
        ),
      );
    });
    expect(find.text('January 2025'), findsOneWidget);
    expect(find.text('មករា 2025'), findsOneWidget);
    expect(find.text('janvier 2025'), findsOneWidget);
  });

  testWidgets('tap targets are large enough and labelled', (tester) async {
    final handle = tester.ensureSemantics();
    setSize(tester, const Size(420, 1000));
    await atTime(tester, () async {
      await tester.pumpWidget(
        testApp(
          SmartDatePicker(value: jan(5), onConfirm: (_) {}, onCancel: () {}),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
    handle.dispose();
  });
}
