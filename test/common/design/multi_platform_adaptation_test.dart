import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/pages/setting/pages/layout_motion_setting.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    if (!Hive.isBoxOpen('setting')) {
      GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    }
  });

  setUp(AppDesignConfig.resetForTest);

  test('DevicePerfDetector distinguishes desktop vs mobile thresholds', () {
    expect(
      DevicePerfDetector.isLowSpecHardware(
        totalRamMb: 16384,
        cpuCores: 4,
        isDesktop: true,
      ),
      isFalse,
    );
    expect(
      DevicePerfDetector.isLowSpecHardware(
        totalRamMb: 16384,
        cpuCores: 2,
        isDesktop: true,
      ),
      isTrue,
    );
    expect(
      DevicePerfDetector.isLowSpecHardware(
        totalRamMb: 4096,
        cpuCores: 8,
        isDesktop: true,
      ),
      isTrue,
    );
    expect(
      DevicePerfDetector.isLowSpecHardware(
        totalRamMb: 8192,
        cpuCores: 4,
        androidSdkInt: 34,
        isDesktop: false,
      ),
      isTrue,
    );
  });

  testWidgets(
    'BubbleSegmentedControl locks active pill across resize and exposes click cursor',
    (tester) async {
      final width = 320.0.obs;
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Center(
              child: Obx(
                () => SizedBox(
                  width: width.value,
                  child: BubbleSegmentedControl<int>(
                    selectedValue: 2,
                    onChanged: (_) {},
                    options: const [
                      BubbleSegmentOption(value: 0, label: 'A'),
                      BubbleSegmentOption(value: 1, label: 'B'),
                      BubbleSegmentOption(value: 2, label: 'C'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final mouseRegions = tester.widgetList<MouseRegion>(
        find.byType(MouseRegion),
      );
      expect(
        mouseRegions.any((m) => m.cursor == SystemMouseCursors.click),
        isTrue,
      );

      for (final w in const [320.0, 760.0, 480.0]) {
        width.value = w;
        await tester.pump();
        final expectedSegment = (w - 8.0) / 3.0;
        final pill = tester.widget<Positioned>(
          find.byKey(const ValueKey('bubble_segmented_active_pill')),
        );
        expect(pill.width, closeTo(expectedSegment, 0.01));
        expect(pill.left, closeTo(2 * expectedSegment, 0.01));
      }
    },
  );

  testWidgets(
    'LayoutMotionSettingPage adapts cleanly across phone, tablet and desktop',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      const sizes = <Size>[
        Size(390, 844), // Android phone portrait
        Size(844, 390), // Android phone landscape
        Size(800, 1280), // Android tablet portrait
        Size(1280, 800), // Android tablet landscape
        Size(420, 360), // Tablet split-screen pane
        Size(1600, 900), // Desktop wide
      ];

      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          const GetMaterialApp(home: LayoutMotionSettingPage()),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow or error at $size',
        );
        if (size.width >= 1200) {
          final segmented = tester.getSize(
            find.byType(BubbleSegmentedControl<AppUiStyle>),
          );
          expect(
            segmented.width,
            lessThanOrEqualTo(720.0),
            reason: 'wide screen should cap settings width at 720',
          );
        }
      }
    },
  );

  testWidgets(
    'showExpressiveDialog transitions cleanly with blur across landscape and desktop',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
        blurEnabled: true,
      );

      for (final size in const [Size(844, 360), Size(1440, 900)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => FilledButton(
                  onPressed: () => showExpressiveDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(title: Text('Demo')),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'dialog error at $size');
        expect(find.text('Demo'), findsOneWidget);
        Get.back<void>();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'FloatingNavigationBar avoids overflow across phone, tablet and narrow desktop',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      const sizes = <Size>[
        Size(360, 800),
        Size(800, 360),
        Size(800, 1280),
        Size(640, 520),
      ];
      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              bottomNavigationBar: FloatingNavigationBar(
                selectedIndex: 1,
                onDestinationSelected: (_) {},
                destinations: const [
                  FloatingNavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  FloatingNavigationDestination(
                    icon: Icon(Icons.dynamic_feed_outlined),
                    selectedIcon: Icon(Icons.dynamic_feed),
                    label: 'Dynamics',
                  ),
                  FloatingNavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'nav error at $size');
      }
    },
  );
}
