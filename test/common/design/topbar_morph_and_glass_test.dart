import 'package:PiliPlus/common/design/design.dart';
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

      // Search shrunk into pure circle (p = 0.22)
      final f22 = FloatingBubbleMotion.evaluateTopBar(0.22, fullHeight: 54.0);
      final l22 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f22.searchShrinkT,
        mergeT: f22.mergeT,
      );
      expect(f22.searchShrinkT, closeTo(1.0, 0.01));
      expect(f22.contentReveal, 0.0);
      expect(l22.searchWidth, closeTo(c, 0.01));

      // Merged & strictly centered on middle msg button (p = 0.36)
      final f36 = FloatingBubbleMotion.evaluateTopBar(0.36, fullHeight: 54.0);
      final l36 = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: true,
        searchShrinkT: f36.searchShrinkT,
        mergeT: f36.mergeT,
      );
      expect(f36.mergeT, closeTo(1.0, 0.01));
      expect(l36.msgLeft + c / 2.0, closeTo(availW / 2.0, 0.5));
      expect(
        (l36.msgLeft - (l36.searchLeft + c)),
        closeTo(l36.avatarLeft - (l36.msgLeft + c), 0.5),
      );

      // Cluster scales down together after merging (p = 0.70)
      final f70 = FloatingBubbleMotion.evaluateTopBar(0.70, fullHeight: 54.0);
      expect(f70.clusterScale, lessThan(f36.clusterScale));
      expect(f70.slotHeight, lessThan(54.0));

      // Fully collapsed (p = 1.0)
      final f100 = FloatingBubbleMotion.evaluateTopBar(1.0, fullHeight: 54.0);
      expect(f100.shellOpacity, 0.0);
      expect(f100.slotHeight, 0.0);
    });

    test('logged-out 2 buttons center symmetrically and RTL mirrors', () {
      const availW = 360.0;
      const c = 42.0;

      final f36 = FloatingBubbleMotion.evaluateTopBar(0.36, fullHeight: 54.0);
      final twoBtn = FloatingBubbleMotion.layoutTopBarButtons(
        availableWidth: availW,
        circleSize: c,
        hasMsgButton: false,
        searchShrinkT: f36.searchShrinkT,
        mergeT: f36.mergeT,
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
}
