import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/rcmd/widgets/rcmd_last_seen_divider.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    UiTranslateService.warmGlossaryForTest();
    Get.testMode = true;
  });

  setUp(() {
    AppDesignConfig.resetForTest();
    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'zh-CN';
    // 必须设 >= 11，否则 UiTranslateService.onInit() 会因旧 revision 清空预置缓存。
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateCache = <String, String>{};
  });

  tearDown(() {
    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'zh-CN';
    Pref.uiTranslateCache = <String, String>{};
    if (Get.isRegistered<UiTranslateService>()) {
      Get.delete<UiTranslateService>(force: true);
    }
    AppDesignConfig.resetForTest();
  });

  tearDownAll(() async {
    await GStorage.setting.close();
  });

  Widget wrap(Widget child, {double width = 390}) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );

  group('RcmdLastSeenDivider', () {
    testWidgets('展示横向细胶囊气泡并响应点击刷新', (tester) async {
      var tapped = 0;

      await tester.pumpWidget(
        wrap(RcmdLastSeenDivider(onTap: () => tapped++)),
      );
      await tester.pump();

      expect(find.text(kRcmdLastSeenRefreshTip), findsOneWidget);
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
      expect(PrewarmStrings.all, contains(kRcmdLastSeenRefreshTip));

      final dividerSize = tester.getSize(find.byType(RcmdLastSeenDivider));
      expect(dividerSize.height, lessThan(56));

      await tester.tap(find.text(kRcmdLastSeenRefreshTip));
      await tester.pump();
      expect(tapped, 1);
    });

    testWidgets('接入 UiTranslateService 后随 revision 更新响应式切换译文', (tester) async {
      Pref.uiTranslateCache = {
        'en\u0001$kRcmdLastSeenRefreshTip': 'Last seen here, tap to refresh',
        'ja\u0001$kRcmdLastSeenRefreshTip': '前回はここまで、タップして更新',
      };
      Pref.uiTranslateEnabled = false;
      Pref.uiTranslateLang = 'zh-CN';

      final service = UiTranslateService();
      Get.put<UiTranslateService>(service, permanent: true);

      await tester.pumpWidget(wrap(RcmdLastSeenDivider(onTap: () {})));
      await tester.pump();
      expect(find.text(kRcmdLastSeenRefreshTip), findsOneWidget);

      // 不重新 pumpWidget，直接切至英文并递增 revision，验证 Obx 响应式刷新。
      Pref.uiTranslateEnabled = true;
      Pref.uiTranslateLang = 'en';
      service.revision.value++;
      await tester.pump();
      expect(find.text('Last seen here, tap to refresh'), findsOneWidget);

      // 再次切换至日文并递增 revision。
      Pref.uiTranslateLang = 'ja';
      service.revision.value++;
      await tester.pump();
      expect(find.text('前回はここまで、タップして更新'), findsOneWidget);

      // 冲刷 onInit 内的 1.5s warmGlossary 延时定时器。
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('窄屏下超长译文自动省略不溢出', (tester) async {
      const longLabel =
          'This is the exact position where you stopped watching last time, tap here to refresh the home feed';
      Pref.uiTranslateCache = {
        'en\u0001$kRcmdLastSeenRefreshTip': longLabel,
      };
      // 先在关闭翻译状态下注册服务，避免 onInit 启动 2s 探活定时器。
      Pref.uiTranslateEnabled = false;
      final service = UiTranslateService();
      Get.put<UiTranslateService>(service, permanent: true);

      Pref.uiTranslateEnabled = true;
      Pref.uiTranslateLang = 'en';

      await tester.pumpWidget(
        wrap(RcmdLastSeenDivider(onTap: () {}), width: 260),
      );
      await tester.pump();

      expect(find.text(longLabel), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('PiliBabel 与 PiliPlus 双风格均可正常渲染', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
      );
      await tester.pumpWidget(wrap(RcmdLastSeenDivider(onTap: () {})));
      await tester.pump();
      expect(find.text(kRcmdLastSeenRefreshTip), findsOneWidget);

      AppDesignConfig.resetForTest(
        style: AppUiStyle.piliplus,
        motionLevel: AppMotionLevel.off,
      );
      await tester.pump();
      expect(find.text(kRcmdLastSeenRefreshTip), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('在 SliverMainAxisGroup 中奇数新视频后横跨全宽且不占位错位', (tester) async {
      const delegate = SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        mainAxisExtent: 180,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true),
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 900,
              child: CustomScrollView(
                slivers: [
                  SliverMainAxisGroup(
                    slivers: [
                      SliverGrid.builder(
                        gridDelegate: delegate,
                        itemCount: 3,
                        itemBuilder: (_, i) => Container(
                          key: ValueKey('new_$i'),
                          color: Colors.blue,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: RcmdLastSeenDivider(onTap: () {}),
                      ),
                      SliverGrid.builder(
                        gridDelegate: delegate,
                        itemCount: 2,
                        itemBuilder: (_, i) => Container(
                          key: ValueKey('old_$i'),
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final new2Rect = tester.getRect(find.byKey(const ValueKey('new_2')));
      final dividerRect = tester.getRect(find.byType(RcmdLastSeenDivider));
      final old0Rect = tester.getRect(find.byKey(const ValueKey('old_0')));

      expect(dividerRect.width, closeTo(400, 0.5));
      expect(dividerRect.height, lessThan(56));
      expect(dividerRect.height, lessThan(new2Rect.height / 3));
      expect(dividerRect.top, greaterThanOrEqualTo(new2Rect.bottom));
      expect(old0Rect.top, greaterThanOrEqualTo(dividerRect.bottom));
      expect(old0Rect.left, closeTo(0, 0.5));
    });
  });
}
