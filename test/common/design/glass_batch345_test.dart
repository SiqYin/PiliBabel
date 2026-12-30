import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/app_bar_ani.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/quality_downgrade_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  group('Frosted Glass Batch 3 (AppBar / Sheet / Toast / Segmented)', () {
    testWidgets('GlassAppBar renders GlassSurface only in expressive style', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: GlassAppBar(title: Text('Settings')),
            body: SizedBox.shrink(),
          ),
        ),
      );
      expect(find.byType(GlassSurface), findsOneWidget);

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pump();
      expect(find.byType(GlassSurface), findsNothing);
    });

    testWidgets('showExpressiveBottomSheet wraps content with GlassSurface when blur is on', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showExpressiveBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) => const SizedBox(
                    height: 120,
                    child: Center(child: Text('sheet')),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('sheet'), findsOneWidget);
      expect(find.byType(GlassSurface), findsOneWidget);
    });

    testWidgets('CustomToast, LoadingWidget, and NotifyWarning use GlassSurface', (
      tester,
    ) async {
      CustomToast.toastOpacity = 1.0;
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CustomToast('ok'),
                LoadingWidget('loading'),
                NotifyWarning('warn'),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(GlassSurface), findsNWidgets(3));
    });

    testWidgets('BubbleSegmentedControl uses GlassSurface track when useGlass is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BubbleSegmentedControl<int>(
              selectedValue: 0,
              onChanged: (_) {},
              options: const [
                BubbleSegmentOption(value: 0, label: 'A'),
                BubbleSegmentOption(value: 1, label: 'B'),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(GlassSurface), findsOneWidget);
    });
  });

  group('Frosted Glass Batch 5 (Player HUD & Quality Bubble)', () {
    testWidgets('AppBarAni stays pure transparent without BackdropFilter or GlassSurface', (
      tester,
    ) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
        value: 0.0,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppBarAni(
              controller: controller,
              isTop: true,
              isFullScreen: false,
              removeSafeArea: true,
              child: const SizedBox(height: 48, width: 320),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(GlassSurface), findsNothing);

      controller.value = 1.0;
      await tester.pump();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(GlassSurface), findsNothing);
    });

    testWidgets('showExpressiveDialog uses transparent dark scrim without BackdropFilter', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showExpressiveDialog<void>(
                  context: context,
                  builder: (_) => const AlertDialog(title: Text('Dialog')),
                ),
                child: const Text('open-dialog'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open-dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Dialog'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('QualityDowngradeBubble renders via unified GlassSurface', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QualityDowngradeBubble(
              nextDesc: '720P',
              onAccept: () {},
              onDismiss: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(GlassSurface), findsOneWidget);
    });
  });
}
