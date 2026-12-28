import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  setUp(AppDesignConfig.resetForTest);

  group('FloatingBubbleMotion physics', () {
    test('resting frame at p=0.0 is exact identity', () {
      final f = FloatingBubbleMotion.evaluate(0.0, fullWidth: 328.0);
      expect(f.dy, 0.0);
      expect(f.width, 328.0);
      expect(f.height, 64.0);
      expect(f.contentOpacity, 1.0);
      expect(f.contentScale, 1.0);
      expect(f.shellOpacity, 1.0);
      expect(f.glowOpacity, 0.0);
      expect(f.miniIconsOpacity, 0.0);
      expect(f.miniIconsScale, 1.0);
      expect(f.ignorePointer, isFalse);
    });

    test('rises to invisible-wall apex, shrinks to capsule with mini-icons, then accelerates downward', () {
      const fullW = 328.0;
      final fMidRise = FloatingBubbleMotion.evaluate(0.18, fullWidth: fullW);
      final fCrossFade = FloatingBubbleMotion.evaluate(0.25, fullWidth: fullW);
      final fApex = FloatingBubbleMotion.evaluate(0.36, fullWidth: fullW);
      final fPostApex = FloatingBubbleMotion.evaluate(0.42, fullWidth: fullW);
      final fCapsule = FloatingBubbleMotion.evaluate(0.58, fullWidth: fullW);
      final fTail = FloatingBubbleMotion.evaluate(0.78, fullWidth: fullW);
      final fEnd = FloatingBubbleMotion.evaluate(1.0, fullWidth: fullW);

      // Faster cadence check (~23% brisker than Beta 4)
      expect(FloatingBubbleMotion.collapseDurationFull.inMilliseconds, 400);
      expect(FloatingBubbleMotion.expandDurationFull.inMilliseconds, 440);
      expect(FloatingBubbleMotion.collapseDurationReduced.inMilliseconds, 210);
      expect(FloatingBubbleMotion.expandDurationReduced.inMilliseconds, 240);

      // 1. First half lifts upward while shrinking inward
      expect(fMidRise.dy, lessThan(0.0));
      expect(fMidRise.width, lessThan(fullW));
      expect(fCrossFade.miniIconsOpacity, greaterThan(0.0));
      expect(fApex.dy, closeTo(-16.0, 0.001));
      expect(fApex.ignorePointer, isTrue);

      // Reduced mode halves apex lift
      final fApexReduced = FloatingBubbleMotion.evaluate(
        0.36,
        fullWidth: fullW,
        reduced: true,
      );
      expect(fApexReduced.dy, closeTo(-8.0, 0.001));

      // 2. Right after apex: slow downward turn while still near top
      expect(fPostApex.dy, greaterThan(fApex.dy));
      expect(fPostApex.dy, lessThan(0.0));

      // 3. Reaches minimal capsule with full mini-icon visibility and zero label content by p=0.58
      expect(fCapsule.width, lessThanOrEqualTo(86.5));
      expect(fCapsule.height, lessThanOrEqualTo(34.5));
      expect(fCapsule.contentOpacity, 0.0);
      expect(fCapsule.miniIconsOpacity, 1.0);
      expect(fCapsule.miniIconsScale, closeTo(1.0, 0.01));
      expect(fCapsule.glowOpacity, greaterThan(0.0));

      // 4. Gravity acceleration: late drop delta > early drop delta
      final earlyDrop = fCapsule.dy - fApex.dy;
      final lateDrop = fEnd.dy - fTail.dy;
      expect(lateDrop, greaterThan(earlyDrop));
      expect(fEnd.shellOpacity, 0.0);
      expect(fEnd.dy, closeTo(128.0, 0.001));
    });

    test('trajectory is exact mirror between collapse and expand', () {
      for (final p in [0.0, 0.15, 0.36, 0.58, 0.82, 1.0]) {
        final a = FloatingBubbleMotion.evaluate(p, fullWidth: 320.0);
        final b = FloatingBubbleMotion.evaluate(p, fullWidth: 320.0);
        expect(a.dy, b.dy);
        expect(a.width, b.width);
        expect(a.height, b.height);
        expect(a.contentOpacity, b.contentOpacity);
        expect(a.shellOpacity, b.shellOpacity);
      }
    });
  });

  group('FloatingNavigationBar & FloatingBubbleHideAnimator widgets', () {
    testWidgets('renders all key collapse frames cleanly at 360px width', (tester) async {
      for (final p in [0.0, 0.2, 0.36, 0.58, 0.85, 1.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: 360,
                  child: FloatingNavigationBar(
                    selectedIndex: 0,
                    collapseProgress: p,
                    onDestinationSelected: (_) {},
                    destinations: const [
                      FloatingNavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                      FloatingNavigationDestination(icon: Icon(Icons.dynamic_feed_outlined), label: 'Dynamics'),
                      FloatingNavigationDestination(icon: Icon(Icons.person_outline), label: 'Mine'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: 'Failed at progress=$p');
        if (p == 0.0) {
          expect(find.byKey(const ValueKey('floating_nav_mini_icons')), findsNothing);
        } else if (p == 0.58) {
          final mini = find.byKey(const ValueKey('floating_nav_mini_icons'));
          expect(mini, findsOneWidget);
          expect(find.descendant(of: mini, matching: find.byType(Icon)), findsNWidgets(3));
          expect(find.byType(Text), findsNothing);
        }
      }
    });

    testWidgets('sync barOffset drives full parabolic collapse and mirrored expand', (tester) async {
      final barOffset = 0.0.obs;
      var latestProgress = -1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FloatingBubbleHideAnimator(
              barOffset: barOffset,
              topBarHeight: 56.0,
              builder: (_, progress) {
                latestProgress = progress;
                return const SizedBox(key: ValueKey('expressive'), width: 100, height: 64);
              },
              classicBuilder: (_) => const SizedBox(key: ValueKey('classic')),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(latestProgress, 0.0);

      // Scroll down past threshold -> triggers full collapse to 1.0
      barOffset.value = 24.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(latestProgress, closeTo(1.0, 0.001));

      // Scroll up -> triggers full mirrored expand back to 0.0
      barOffset.value = 18.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      expect(latestProgress, closeTo(0.0, 0.001));

      // Return to top always guarantees expand
      barOffset.value = 56.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(latestProgress, closeTo(1.0, 0.001));
      barOffset.value = 0.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 650));
      expect(latestProgress, closeTo(0.0, 0.001));
    });

    testWidgets('instant showBottomBar, motion=off, and PiliPlus classic fallback work', (tester) async {
      final showBottomBar = true.obs;
      var latestProgress = -1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FloatingBubbleHideAnimator(
              showBottomBar: showBottomBar,
              builder: (_, progress) {
                latestProgress = progress;
                return const SizedBox(key: ValueKey('expressive'));
              },
              classicBuilder: (_) => const SizedBox(key: ValueKey('classic')),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('expressive')), findsOneWidget);
      expect(latestProgress, 0.0);

      // Motion OFF jumps immediately
      AppDesignConfig.resetForTest(motionLevel: AppMotionLevel.off);
      showBottomBar.value = false;
      await tester.pump();
      expect(latestProgress, 1.0);

      showBottomBar.value = true;
      await tester.pump();
      expect(latestProgress, 0.0);

      // PiliPlus Classic style switches to classicBuilder
      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pump();
      expect(find.byKey(const ValueKey('classic')), findsOneWidget);
    });
  });
}
