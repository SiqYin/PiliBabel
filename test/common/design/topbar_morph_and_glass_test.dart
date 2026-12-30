import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  group('True translucent frosted glass', () {
    testWidgets('all GlassTiers are clearly translucent when blurred', (
      tester,
    ) async {
      for (final mode in [Brightness.light, Brightness.dark]) {
        for (final intensity in AppGlassIntensity.values) {
          AppDesignConfig.glassIntensity.value = intensity;
          await tester.pumpWidget(
            MaterialApp(
              theme: mode == Brightness.light
                  ? ThemeData.light(useMaterial3: true)
                  : ThemeData.dark(useMaterial3: true),
              home: Builder(
                builder: (context) {
                  for (final tier in GlassTier.values) {
                    final s = GlassStyle.resolve(context, tier: tier);
                    expect(
                      s.fillColor.a,
                      lessThan(0.55),
                      reason: '$mode $intensity $tier alpha should be < 0.55',
                    );
                    expect(s.sigma, greaterThan(6.0));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
        }
      }
    });
  });

  group('Top bar shrink → merge → collapse choreography', () {
    test('shrinks search bar to circle first, then merges centered on msg', () {
      const availW = 360.0;
      const c = 42.0;

      // Expanded (p = 0.0)
      final f0 = FloatingBubbleMotion.evaluateTopBar(0.0, fullHeight: 54.0);
      final l0 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f0.searchShrinkT,
        mergeT: f0.mergeT,
      );
      expect(f0.searchShrinkT, 0.0);
      expect(f0.mergeT, 0.0);
      expect(f0.clusterScale, 1.0);
      expect(f0.contentReveal, 1.0);
      expect(l0.searchLeft, 0.0);
      expect(l0.searchWidth, greaterThan(200.0));
      expect(l0.avatarLeft, closeTo(availW - c, 0.01));

      // Text faded out cleanly (p = 0.18)
      final f18 = FloatingBubbleMotion.evaluateTopBar(0.18, fullHeight: 54.0);
      expect(f18.contentReveal, 0.0);
      expect(f18.searchShrinkT, greaterThan(0.0));
      expect(f18.searchShrinkT, lessThan(1.0));

      // Search shrunk into pure circle (p = 0.34)
      final f34 = FloatingBubbleMotion.evaluateTopBar(0.34, fullHeight: 54.0);
      final l34 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f34.searchShrinkT,
        mergeT: f34.mergeT,
        collapseT: f34.collapseT,
      );
      expect(f34.searchShrinkT, closeTo(1.0, 0.01));
      expect(f34.contentReveal, 0.0);
      expect(l34.searchWidth, closeTo(c, 0.01));

      // Merged & strictly centered on middle msg button (p = 0.54)
      final f54 = FloatingBubbleMotion.evaluateTopBar(0.54, fullHeight: 54.0);
      final l54 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f54.searchShrinkT,
        mergeT: f54.mergeT,
        collapseT: f54.collapseT,
      );
      expect(f54.mergeT, closeTo(1.0, 0.01));
      expect(l54.msgLeft + c / 2.0, closeTo(availW / 2.0, 0.5));
      expect(
        (l54.msgLeft - (l54.searchLeft + c)),
        closeTo(l54.avatarLeft - (l54.msgLeft + c), 0.5),
      );

      // Cluster scales down together smoothly after merging (p = 0.75)
      final f75 = FloatingBubbleMotion.evaluateTopBar(0.75, fullHeight: 54.0);
      expect(f75.clusterScale, lessThan(f54.clusterScale));
      expect(f75.slotHeight, lessThan(54.0));
      expect(f75.shellOpacity, greaterThan(0.0));
      expect(f75.shellOpacity, lessThan(1.0));

      // Fully collapsed (p = 1.0)
      final f100 = FloatingBubbleMotion.evaluateTopBar(1.0, fullHeight: 54.0);
      expect(f100.shellOpacity, 0.0);
      expect(f100.slotHeight, 0.0);
    });

    test('100-step frame continuity has zero reversal or dead zone', () {
      const availW = 360.0;
      const c = 42.0;
      FloatingTopBarLayout? prevLayout;
      FloatingTopBarFrame? prevFrame;

      for (var i = 0; i <= 100; i++) {
        final p = i / 100.0;
        final f = FloatingBubbleMotion.evaluateTopBar(p, fullHeight: 54.0);
        final l = FloatingBubbleMotion.layoutTopBarButtons(
          availableWidth: availW,
          circleSize: c,
          hasMsgButton: true,
          searchShrinkT: f.searchShrinkT,
          mergeT: f.mergeT,
          collapseT: f.collapseT,
        );
        if (prevFrame != null && prevLayout != null) {
          // Search left never jumps backwards across entire collapse
          expect(
            l.searchLeft,
            greaterThanOrEqualTo(prevLayout.searchLeft - 0.01),
            reason: 'searchLeft reversed at p=$p',
          );
          // Search right edge shrinks monotonically until magnetic collapse
          if (p <= 0.48) {
            expect(
              l.searchLeft + l.searchWidth,
              lessThanOrEqualTo(
                prevLayout.searchLeft + prevLayout.searchWidth + 0.01,
              ),
              reason: 'searchRight reversed at p=$p',
            );
          }
          // Avatar glides monotonically leftward (zero double-jerk)
          expect(
            l.avatarLeft,
            lessThanOrEqualTo(prevLayout.avatarLeft + 0.01),
            reason: 'avatarLeft reversed at p=$p',
          );
          // Scale shrinks monotonically
          expect(
            f.clusterScale,
            lessThanOrEqualTo(prevFrame.clusterScale + 0.0001),
            reason: 'clusterScale bounced at p=$p',
          );
          // No huge single-step opacity snap
          expect(
            (prevFrame.shellOpacity - f.shellOpacity).abs(),
            lessThan(0.06),
            reason: 'shellOpacity snapped at p=$p',
          );
        }
        prevFrame = f;
        prevLayout = l;
      }

      // Wide top bar moves immediately from p = 0.0 (no frozen dead zone)
      final w10 = FloatingBubbleMotion.evaluateWideTopBar(
        0.10,
        fullHeight: 38.0,
      );
      expect(w10.scale, lessThan(1.0));
      expect(w10.dy, lessThan(0.0));
      expect(w10.slotHeight, lessThan(38.0));
      final w100 = FloatingBubbleMotion.evaluateWideTopBar(
        1.0,
        fullHeight: 38.0,
      );
      expect(w100.shellOpacity, 0.0);
      expect(w100.slotHeight, 0.0);
    });

    test('logged-out 2 buttons center symmetrically and RTL mirrors', () {
      const availW = 360.0;
      const c = 42.0;

      final f54 = FloatingBubbleMotion.evaluateTopBar(0.54, fullHeight: 54.0);
      final twoBtn = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: false,
        searchShrinkT: f54.searchShrinkT,
        mergeT: f54.mergeT,
        collapseT: f54.collapseT,
      );
      final pairCenter = ((twoBtn.searchLeft) + (twoBtn.avatarLeft + c)) / 2.0;
      expect(pairCenter, closeTo(availW / 2.0, 0.5));

      final rtl = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: 0.0,
        mergeT: 0.0,
        isRtl: true,
      );
      expect(rtl.avatarLeft, closeTo(0.0, 0.01));
      expect(rtl.searchLeft + rtl.searchWidth, closeTo(availW, 0.01));
    });
  });

  group('SearchPage GlassAppBar regression', () {
    testWidgets('TextField stays visible and accepts input inside SimpleScaffold', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          home: BackdropGroup(
            child: SimpleScaffold(
              extendBodyBehindAppBar: true,
              appBar: GlassAppBar(
                title: GlassSurface(
                  tier: GlassTier.subtle,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  borderRadius: AppShapes.pillBorderRadius,
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: '搜索',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {},
                  ),
                ],
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(tester.takeException(), isNull);

      final fieldFinder = find.byType(TextField);
      expect(fieldFinder, findsOneWidget);
      final size = tester.getSize(fieldFinder);
      expect(size.width, greaterThanOrEqualTo(100));
      expect(size.height, greaterThanOrEqualTo(20));

      await tester.enterText(fieldFinder, 'bilibili');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('bilibili'), findsOneWidget);
    });
  });
}
