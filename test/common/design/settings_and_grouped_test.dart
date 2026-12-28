import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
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

  Widget wrap(Widget child, {Key? key}) {
    return MaterialApp(
      key: key,
      home: Scaffold(body: child),
    );
  }

  group('BubbleCardItem', () {
    testWidgets('applies grouped BorderRadius in PiliBabel style and unwraps in PiliPlus style', (
      tester,
    ) async {
      AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              BubbleCardItem(index: 0, count: 3, child: Text('first')),
              BubbleCardItem(index: 1, count: 3, child: Text('mid')),
              BubbleCardItem(index: 2, count: 3, child: Text('last')),
              BubbleCardItem(index: 0, count: 1, child: Text('single')),
            ],
          ),
          key: const ValueKey('grouped-expressive'),
        ),
      );

      final materials = tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(BubbleCardItem),
              matching: find.byType(Material),
            ),
          )
          .toList();
      expect(materials.length, 4);
      expect(
        (materials[0].shape! as RoundedRectangleBorder).borderRadius,
        AppShapes.groupedItemRadius(0, 3),
      );
      expect(
        (materials[1].shape! as RoundedRectangleBorder).borderRadius,
        AppShapes.groupedItemRadius(1, 3),
      );
      expect(
        (materials[2].shape! as RoundedRectangleBorder).borderRadius,
        AppShapes.groupedItemRadius(2, 3),
      );
      expect(
        (materials[3].shape! as RoundedRectangleBorder).borderRadius,
        AppShapes.groupedItemRadius(0, 1),
      );
      expect(materials[0].clipBehavior, Clip.antiAlias);

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pumpWidget(
        wrap(
          const BubbleCardItem(index: 0, count: 2, child: Text('flat')),
          key: const ValueKey('grouped-classic'),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(BubbleCardItem),
          matching: find.byType(Material),
        ),
        findsNothing,
      );
      expect(find.text('flat'), findsOneWidget);
    });
  });

  group('BubbleSurfaceCard', () {
    testWidgets('wraps in rounded Material card in PiliBabel style and unwraps in PiliPlus style', (
      tester,
    ) async {
      AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
      await tester.pumpWidget(
        wrap(
          const BubbleSurfaceCard(
            padding: EdgeInsets.all(12),
            child: Text('card-body'),
          ),
          key: const ValueKey('surface-expressive'),
        ),
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(BubbleSurfaceCard),
          matching: find.byType(Material),
        ),
      );
      expect(material.clipBehavior, Clip.antiAlias);
      expect(
        (material.shape! as RoundedRectangleBorder).borderRadius,
        const BorderRadius.all(Radius.circular(AppShapes.radiusL)),
      );

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pumpWidget(
        wrap(
          const BubbleSurfaceCard(child: Text('card-body-flat')),
          key: const ValueKey('surface-classic'),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(BubbleSurfaceCard),
          matching: find.byType(Material),
        ),
        findsNothing,
      );
      expect(find.text('card-body-flat'), findsOneWidget);
    });
  });

  group('CommonSetting integration', () {
    testWidgets('renders cleanly in both PiliBabel and PiliPlus styles', (
      tester,
    ) async {
      for (final style in AppUiStyle.values) {
        AppDesignConfig.resetForTest(style: style);
        await tester.pumpWidget(
          wrap(
            const CommonSetting(
              settingType: SettingType.privacySetting,
              showAppBar: false,
            ),
            key: ValueKey('common-setting-$style'),
          ),
        );
        await tester.pump();
        expect(find.byType(ListView), findsOneWidget);
        if (style == AppUiStyle.pilibabel) {
          expect(find.byType(BubbleCardItem), findsWidgets);
        } else {
          expect(find.byType(BubbleCardItem), findsNothing);
        }
      }
    });
  });
}
