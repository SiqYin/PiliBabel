import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/setting/pages/layout_motion_setting.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
  });

  tearDownAll(() async {
    await GStorage.setting.close();
  });

  setUp(AppDesignConfig.resetForTest);

  group('AppDesignConfig & AppMotion', () {
    test('defaults to pilibabel expressive style and full motion', () {
      expect(AppDesignConfig.style.value, AppUiStyle.pilibabel);
      expect(AppDesignConfig.motionLevel.value, AppMotionLevel.full);
      expect(AppDesignConfig.isExpressive, isTrue);
      expect(AppDesignConfig.effectiveMotion(), AppMotionLevel.full);
      expect(AppDesignConfig.useBlur(), isTrue);
    });

    test('piliplus style disables expressive mode, blur and motion helpers', () {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.piliplus,
        motionLevel: AppMotionLevel.full,
        blurEnabled: true,
      );
      expect(AppDesignConfig.isExpressive, isFalse);
      expect(AppDesignConfig.effectiveMotion(), AppMotionLevel.off);
      expect(AppDesignConfig.useBlur(), isFalse);
      expect(AppMotion.duration(AppMotion.medium), Duration.zero);
      expect(AppMotion.curve(AppMotion.spring), Curves.linear);
    });

    test('reduced motion shortens duration, softens curve and turns off blur', () {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.reduced,
        blurEnabled: true,
      );
      expect(AppDesignConfig.effectiveMotion(), AppMotionLevel.reduced);
      expect(AppDesignConfig.useBlur(), isFalse);
      expect(
        AppMotion.duration(const Duration(milliseconds: 200)),
        const Duration(milliseconds: 110),
      );
      expect(AppMotion.curve(AppMotion.spring), AppMotion.soft);
    });

    test('groupedItemRadius follows M3 Expressive outer/inner pattern', () {
      expect(
        AppShapes.groupedItemRadius(0, 1),
        const BorderRadius.all(Radius.circular(20)),
      );
      expect(
        AppShapes.groupedItemRadius(0, 3),
        const BorderRadius.vertical(
          top: Radius.circular(20),
          bottom: Radius.circular(6),
        ),
      );
      expect(
        AppShapes.groupedItemRadius(1, 3),
        const BorderRadius.all(Radius.circular(6)),
      );
      expect(
        AppShapes.groupedItemRadius(2, 3),
        const BorderRadius.vertical(
          top: Radius.circular(6),
          bottom: Radius.circular(20),
        ),
      );
    });
  });

  group('DevicePerfDetector', () {
    test('parseProcMemInfoTotalMb parses standard /proc/meminfo output', () {
      const sample = 'MemTotal:        3876864 kB\nMemFree:          123456 kB\n';
      expect(DevicePerfDetector.parseProcMemInfoTotalMb(sample), 3786);
      expect(DevicePerfDetector.parseProcMemInfoTotalMb('invalid'), isNull);
    });

    test('isLowSpecHardware flags low RAM, few cores, old SDK or low-ram flag', () {
      expect(DevicePerfDetector.isLowSpecHardware(isLowRamFlag: true), isTrue);
      expect(
        DevicePerfDetector.isLowSpecHardware(
          totalRamMb: 4096,
          cpuCores: 8,
          androidSdkInt: 34,
        ),
        isTrue,
      );
      expect(
        DevicePerfDetector.isLowSpecHardware(
          totalRamMb: 8192,
          cpuCores: 4,
          androidSdkInt: 34,
        ),
        isTrue,
      );
      expect(
        DevicePerfDetector.isLowSpecHardware(
          totalRamMb: 8192,
          cpuCores: 8,
          androidSdkInt: 29,
        ),
        isTrue,
      );
      expect(
        DevicePerfDetector.isLowSpecHardware(
          totalRamMb: 8192,
          cpuCores: 8,
          androidSdkInt: 34,
        ),
        isFalse,
      );
    });
  });

  group('ThemeUtils style switching', () {
    test('expressive style preserves ColorScheme while using pill/bubble shapes', () {
      final cs = ColorScheme.fromSeed(seedColor: Colors.teal);
      AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
      final expressiveTheme = ThemeUtils.getThemeData(
        colorScheme: cs,
        isDynamic: false,
      );
      expect(expressiveTheme.colorScheme, cs);
      expect(
        expressiveTheme.filledButtonTheme.style?.shape?.resolve({}),
        isA<StadiumBorder>(),
      );
      final dialogShape = expressiveTheme.dialogTheme.shape;
      expect(dialogShape, isA<RoundedRectangleBorder>());
      expect(
        (dialogShape! as RoundedRectangleBorder).borderRadius,
        AppShapes.dialogRadius,
      );

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      final classicTheme = ThemeUtils.getThemeData(
        colorScheme: cs,
        isDynamic: false,
      );
      expect(classicTheme.colorScheme, cs);
      expect(classicTheme.filledButtonTheme.style?.shape?.resolve({}), isNull);
      expect(classicTheme.dialogTheme.shape, isNull);
    });
  });

  group('Design widgets', () {
    testWidgets('BubbleSegmentedControl supports tap and horizontal drag', (
      tester,
    ) async {
      AppMotionLevel selected = AppMotionLevel.reduced;
      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: StatefulBuilder(
                  builder: (context, setState) =>
                      BubbleSegmentedControl<AppMotionLevel>(
                        selectedValue: selected,
                        onChanged: (v) => setState(() => selected = v),
                        options: const [
                          BubbleSegmentOption(
                            value: AppMotionLevel.full,
                            label: '完整',
                          ),
                          BubbleSegmentOption(
                            value: AppMotionLevel.reduced,
                            label: '精简',
                          ),
                          BubbleSegmentOption(
                            value: AppMotionLevel.off,
                            label: '关闭',
                          ),
                        ],
                      ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('完整'));
      await tester.pumpAndSettle();
      expect(selected, AppMotionLevel.full);

      // Drag from left segment to right segment
      await tester.dragFrom(
        tester.getCenter(find.text('完整')),
        const Offset(200, 0),
      );
      await tester.pumpAndSettle();
      expect(selected, AppMotionLevel.off);
    });

    testWidgets('BubbleSegmentedControl supports RTL drag directionality', (
      tester,
    ) async {
      int selected = 0;
      await tester.pumpWidget(
        GetMaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: StatefulBuilder(
                    builder: (context, setState) =>
                        BubbleSegmentedControl<int>(
                          selectedValue: selected,
                          onChanged: (v) => setState(() => selected = v),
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
        ),
      );

      // In RTL, dragging left moves from 0 toward 2
      await tester.dragFrom(
        tester.getCenter(find.text('A')),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      expect(selected, 2);
    });

    testWidgets('PressableScale and StaggeredEntrance settle cleanly across modes', (
      tester,
    ) async {
      for (final mode in AppMotionLevel.values) {
        AppDesignConfig.resetForTest(
          style: AppUiStyle.pilibabel,
          motionLevel: mode,
        );
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: StaggeredEntrance(
                key: ValueKey(mode),
                index: 2,
                child: const PressableScale(child: Text('Item')),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Item'), findsOneWidget);
      }
    });

    testWidgets('LayoutMotionSettingPage switches style and motion level', (
      tester,
    ) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
      );
      await tester.pumpWidget(
        const GetMaterialApp(home: LayoutMotionSettingPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('布局风格与动效'), findsOneWidget);
      await tester.tap(find.text('精简'));
      await tester.pumpAndSettle();
      expect(AppDesignConfig.motionLevel.value, AppMotionLevel.reduced);

      await tester.tap(find.text('PiliPlus 原风格'));
      await tester.pumpAndSettle();
      expect(AppDesignConfig.style.value, AppUiStyle.piliplus);
      expect(AppDesignConfig.isExpressive, isFalse);
      expect(find.text('当前为 PiliPlus 原风格，切换为 PiliBabel 风格后生效'), findsOneWidget);
    });

    testWidgets(
      'BubbleSegmentedControl(alwaysAnimate: true) animates into PiliPlus style',
      (tester) async {
        AppDesignConfig.resetForTest(
          style: AppUiStyle.pilibabel,
          motionLevel: AppMotionLevel.full,
        );
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: Obx(
                () => SizedBox(
                  width: 300,
                  child: BubbleSegmentedControl<AppUiStyle>(
                    selectedValue: AppDesignConfig.style.value,
                    alwaysAnimate: true,
                    onChanged: (v) =>
                        AppDesignConfig.setStyle(v, notifyTheme: false),
                    options: const [
                      BubbleSegmentOption(
                        value: AppUiStyle.pilibabel,
                        label: 'A',
                      ),
                      BubbleSegmentOption(
                        value: AppUiStyle.piliplus,
                        label: 'B',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pillFinder = find.byKey(
          const ValueKey('bubble_segmented_active_pill'),
        );
        final startLeft = tester.getTopLeft(pillFinder).dx;
        await tester.tap(find.text('B'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 90));
        final midLeft = tester.getTopLeft(pillFinder).dx;
        expect(midLeft, greaterThan(startLeft));
        expect(AppDesignConfig.style.value, AppUiStyle.piliplus);

        await tester.pumpAndSettle();
        final endLeft = tester.getTopLeft(pillFinder).dx;
        expect(endLeft, greaterThan(midLeft));
      },
    );

    testWidgets(
      'StaggeredEntrance bubblePop and shiftDown mount child on frame 0 and settle',
      (tester) async {
        for (final mode in AppMotionLevel.values) {
          for (final style in const [
            EntranceStyle.bubblePop,
            EntranceStyle.shiftDown,
          ]) {
            AppDesignConfig.resetForTest(
              style: AppUiStyle.pilibabel,
              motionLevel: mode,
            );
            await tester.pumpWidget(
              GetMaterialApp(
                home: Scaffold(
                  body: StaggeredEntrance(
                    key: ValueKey('${mode.name}_${style.name}'),
                    index: 3,
                    style: style,
                    child: const Text('Card'),
                  ),
                ),
              ),
            );
            // 第 0 帧即挂载子组件（不阻塞图片并发加载）
            expect(find.text('Card'), findsOneWidget);
            await tester.pump(const Duration(milliseconds: 400));
            expect(find.text('Card'), findsOneWidget);
          }
        }
      },
    );
  });
}
