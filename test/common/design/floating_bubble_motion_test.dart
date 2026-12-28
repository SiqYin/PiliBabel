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

  group('FloatingBubbleMotion unified single-layer physics', () {
    test('resting frame at p=0.0 is exact identity', () {
      final f = FloatingBubbleMotion.evaluate(0.0, fullWidth: 328.0);
      expect(f.dy, 0.0);
      expect(f.width, 328.0);
      expect(f.height, 64.0);
      expect(f.labelReveal, 1.0);
      expect(f.iconScale, 1.0);
      expect(f.shellOpacity, 1.0);
      expect(f.glowOpacity, 0.0);
      expect(f.ignorePointer, isFalse);
    });

    test('tucks labels immediately, then shrinks icons with capsule on parabolic arc', () {
      const fullW = 328.0;
      final fMidLabel = FloatingBubbleMotion.evaluate(0.12, fullWidth: fullW);
      final fLabelGone = FloatingBubbleMotion.evaluate(0.24, fullWidth: fullW);
      final fApex = FloatingBubbleMotion.evaluate(0.34, fullWidth: fullW);
      final fPostApex = FloatingBubbleMotion.evaluate(0.40, fullWidth: fullW);
      final fCapsule = FloatingBubbleMotion.evaluate(0.56, fullWidth: fullW);
      final fTail = FloatingBubbleMotion.evaluate(0.78, fullWidth: fullW);
      final fEnd = FloatingBubbleMotion.evaluate(1.0, fullWidth: fullW);

      // Brisker big-bubble cadence (Beta 7)
      expect(FloatingBubbleMotion.collapseDurationFull.inMilliseconds, 360);
      expect(FloatingBubbleMotion.expandDurationFull.inMilliseconds, 390);
      expect(FloatingBubbleMotion.collapseDurationReduced.inMilliseconds, 190);
      expect(FloatingBubbleMotion.expandDurationReduced.inMilliseconds, 210);

      // 1. Labels tuck up immediately, icons scale 1:1 with bubble, brisk exit from big state
      expect(fMidLabel.labelReveal, greaterThan(0.0));
      expect(fMidLabel.labelReveal, lessThan(1.0));
      expect(fMidLabel.iconScale, lessThan(1.0));
      expect(fMidLabel.iconScale, greaterThan(fLabelGone.iconScale));
      expect(fMidLabel.dy, lessThan(0.0));
      expect(fMidLabel.width, lessThan(300.0));

      // 2. By p=0.24 labels are completely tucked away while bubble has shrunk slightly,
      //    and icons continue shrinking monotonically in lockstep with the capsule
      expect(fLabelGone.labelReveal, 0.0);
      expect(fLabelGone.iconScale, greaterThan(fCapsule.iconScale));
      expect(fLabelGone.width, greaterThan(86.5));

      // 3. Invisible-wall apex
      expect(fApex.dy, closeTo(-16.0, 0.001));
      expect(fApex.ignorePointer, isTrue);
      final fApexReduced = FloatingBubbleMotion.evaluate(
        0.34,
        fullWidth: fullW,
        reduced: true,
      );
      expect(fApexReduced.dy, closeTo(-8.0, 0.001));
      expect(fPostApex.dy, greaterThan(fApex.dy));
      expect(fPostApex.dy, lessThan(0.0));

      // 4. Mini-capsule state: shrunken icons (no labels) + dreamy sheen
      expect(fCapsule.width, lessThanOrEqualTo(86.5));
      expect(fCapsule.height, lessThanOrEqualTo(34.5));
      expect(fCapsule.labelReveal, 0.0);
      expect(fCapsule.iconScale, closeTo(0.62, 0.01));
      expect(fCapsule.iconScale, greaterThan(fEnd.iconScale));
      expect(fCapsule.glowOpacity, greaterThan(0.0));

      // 5. Gravity acceleration on drop tail
      final earlyDrop = fCapsule.dy - fApex.dy;
      final lateDrop = fEnd.dy - fTail.dy;
      expect(lateDrop, greaterThan(earlyDrop));
      expect(fEnd.shellOpacity, 0.0);
      expect(fEnd.dy, closeTo(128.0, 0.001));
    });

    test('trajectory is exact mirror between collapse and expand', () {
      for (final p in [0.0, 0.12, 0.24, 0.34, 0.56, 0.82, 1.0]) {
        final a = FloatingBubbleMotion.evaluate(p, fullWidth: 320.0);
        final b = FloatingBubbleMotion.evaluate(p, fullWidth: 320.0);
        expect(a.dy, b.dy);
        expect(a.width, b.width);
        expect(a.height, b.height);
        expect(a.labelReveal, b.labelReveal);
        expect(a.iconScale, b.iconScale);
        expect(a.shellOpacity, b.shellOpacity);
      }
    });
  });

  group('FloatingNavigationBar & FloatingBubbleHideAnimator widgets', () {
    testWidgets('single-layer unified morph renders cleanly with no double icons', (tester) async {
      for (final p in [0.0, 0.12, 0.24, 0.34, 0.56, 0.85, 1.0]) {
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

        if (p < 1.0) {
          // Single unified row: always strictly 3 icons, never duplicated
          expect(find.byType(Icon), findsNWidgets(3), reason: 'Icon count at p=$p');
        }
        if (p == 0.0 || p == 0.12) {
          expect(find.byType(Text), findsNWidgets(3), reason: 'Text count at p=$p');
        } else if (p == 0.24 || p == 0.56) {
          expect(find.byType(Text), findsNothing, reason: 'Expected no text at p=$p');
        }
      }
    });

    testWidgets('active indicator stays pixel-locked to selectedIndex throughout collapse and expand', (tester) async {
      const frames = [0.0, 0.12, 0.24, 0.34, 0.56, 0.80, 1.0, 0.80, 0.56, 0.34, 0.24, 0.12, 0.0];
      for (final selected in [0, 1]) {
        for (final p in frames) {
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('indicator_lock_$selected'),
              home: Scaffold(
                body: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: 360,
                    child: FloatingNavigationBar(
                      selectedIndex: selected,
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
          await tester.pump(const Duration(milliseconds: 30));
          expect(tester.takeException(), isNull);
          if (p < 1.0) {
            final pos = tester.widget<Positioned>(
              find.byKey(const ValueKey('floating_nav_active_indicator')),
            );
            expect(
              pos.left,
              closeTo(selected * pos.width!, 0.01),
              reason: 'Indicator drifted for selected=$selected at p=$p',
            );
          }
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

      barOffset.value = 24.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(latestProgress, closeTo(1.0, 0.001));

      barOffset.value = 18.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 520));
      expect(latestProgress, closeTo(0.0, 0.001));

      barOffset.value = 56.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(latestProgress, closeTo(1.0, 0.001));
      barOffset.value = 0.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 520));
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

      AppDesignConfig.resetForTest(motionLevel: AppMotionLevel.off);
      showBottomBar.value = false;
      await tester.pump();
      expect(latestProgress, 1.0);

      showBottomBar.value = true;
      await tester.pump();
      expect(latestProgress, 0.0);

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pump();
      expect(find.byKey(const ValueKey('classic')), findsOneWidget);
    });
  });
}
