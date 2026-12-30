import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  group('GlassSurface & GlassStyle', () {
    testWidgets('resolves intensities, OLED mode, and classic fallback', (
      tester,
    ) async {
      late GlassStyle lightStandard;
      late GlassStyle lightRich;
      late GlassStyle oledStandard;
      late GlassStyle classicStyle;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Builder(
            builder: (context) {
              lightStandard = GlassStyle.resolve(
                context,
                tier: GlassTier.standard,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(lightStandard.blurEnabled, isTrue);
      expect(lightStandard.sigma, closeTo(16.0, 0.01));
      expect(lightStandard.fillColor.a, lessThan(0.55));

      AppDesignConfig.glassIntensity.value = AppGlassIntensity.rich;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Builder(
            builder: (context) {
              lightRich = GlassStyle.resolve(
                context,
                tier: GlassTier.standard,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(lightRich.sigma, greaterThan(lightStandard.sigma));

      AppDesignConfig.glassIntensity.value = AppGlassIntensity.standard;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: const ColorScheme.dark(surface: Colors.black),
          ),
          home: Builder(
            builder: (context) {
              oledStandard = GlassStyle.resolve(
                context,
                tier: GlassTier.standard,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(oledStandard.isOled, isTrue);
      expect(oledStandard.fillColor.r, greaterThan(0));
      expect(oledStandard.fillColor.a, lessThan(0.55));

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: Builder(
            builder: (context) {
              classicStyle = GlassStyle.resolve(
                context,
                tier: GlassTier.standard,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(classicStyle.blurEnabled, isFalse);
      expect(classicStyle.sigma, 0.0);
    });

      testWidgets(
    'uses BackdropFilter inside BackdropGroup and skips when disabled',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BackdropGroup(
              child: const GlassSurface(
                child: Text('glass'),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);

      AppDesignConfig.resetForTest(blurEnabled: false);
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('SimpleScaffold extendBodyBehindAppBar & GlassOverlayScope', () {
    testWidgets('places body at y=0 when extendBodyBehindAppBar is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SimpleScaffold(
            extendBodyBehindAppBar: true,
            appBar: SizedBox(height: 56, width: double.infinity),
            body: SizedBox.expand(key: ValueKey('body_box')),
          ),
        ),
      );
      expect(tester.getTopLeft(find.byKey(const ValueKey('body_box'))).dy, 0.0);

      await tester.pumpWidget(
        const MaterialApp(
          home: SimpleScaffold(
            extendBodyBehindAppBar: false,
            appBar: SizedBox(height: 56, width: double.infinity),
            body: SizedBox.expand(key: ValueKey('body_box')),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('body_box'))).dy,
        56.0,
      );
    });

    testWidgets('BubbleTabBar and FloatingNavigationBar render glass cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DefaultTabController(
              length: 2,
              child: BackdropGroup(
                child: Column(
                  children: [
                    const GlassOverlayScope(
                      topInset: 48,
                      child: BubbleTabBar(
                        controller: null,
                        tabs: [Tab(text: 'A'), Tab(text: 'B')],
                      ),
                    ),
                    FloatingNavigationBar(
                      selectedIndex: 0,
                      destinations: const [
                        FloatingNavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          label: 'Home',
                        ),
                        FloatingNavigationDestination(
                          icon: Icon(Icons.person_outline),
                          label: 'Mine',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(GlassSurface), findsNWidgets(2));
    });
  });
}
