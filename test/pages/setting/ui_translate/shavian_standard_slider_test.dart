import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/setting/ai_setting/controller.dart';
import 'package:PiliPlus/pages/setting/ui_translate/view.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_converter.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
  });

  tearDownAll(() async {
    Get.reset();
    await GStorage.setting.close();
  });

  setUp(() async {
    await GStorage.setting.clear();
    await GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ja');
    Get.reset();
    ShavianConverter.standard = ShavianConverter.standardReadlex;
  });

  test('Pref.uiTranslateShavianStandard defaults to readlex and normalises',
      () {
    expect(Pref.uiTranslateShavianStandard, 'readlex');
    Pref.uiTranslateShavianStandard = 'ga';
    expect(Pref.uiTranslateShavianStandard, 'ga');
    Pref.uiTranslateShavianStandard = 'bogus';
    expect(Pref.uiTranslateShavianStandard, 'readlex');
  });

  test('switching the Shavian standard clears only the en-Shaw cache bucket',
      () {
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateShavianCacheVersion = 1;
    Pref.uiTranslateCache = {
      'en-Shaw\u0001首页': '𐑣𐑴𐑥',
      'ja\u0001首页': 'ホーム',
    };
    final service = Get.put(UiTranslateService());
    expect(Pref.uiTranslateCache.containsKey('en-Shaw\u0001首页'), isTrue);

    service.onShavianStandardChanged('ga');

    expect(ShavianConverter.standard, 'ga');
    expect(Pref.uiTranslateCache.containsKey('en-Shaw\u0001首页'), isFalse);
    expect(Pref.uiTranslateCache['ja\u0001首页'], 'ホーム');

    // Switching back restores ReadLex and keeps other languages untouched.
    service.onShavianStandardChanged('readlex');
    expect(ShavianConverter.standard, 'readlex');
    expect(Pref.uiTranslateCache['ja\u0001首页'], 'ホーム');
  });

  test('upgrading from the old Shavian engine purges only cached en-Shaw entries',
      () {
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateShavianCacheVersion = 0;
    Pref.uiTranslateCache = {
      'en-Shaw\u0001首页': '𐑣𐑩𐑤𐑴', // cached by the old v0.2.0 speller
      'ja\u0001首页': 'ホーム',
    };
    Get.put(UiTranslateService());
    expect(Pref.uiTranslateShavianCacheVersion, 1);
    expect(Pref.uiTranslateCache.containsKey('en-Shaw\u0001首页'), isFalse);
    expect(Pref.uiTranslateCache['ja\u0001首页'], 'ホーム');

    // Once migrated, newer en-Shaw entries survive later starts.
    Get.reset();
    Pref.uiTranslateCache = {
      'en-Shaw\u0001首页': '𐑣𐑴𐑥',
      'ja\u0001首页': 'ホーム',
    };
    Get.put(UiTranslateService());
    expect(Pref.uiTranslateCache['en-Shaw\u0001首页'], '𐑣𐑴𐑥');
    expect(Pref.uiTranslateCache['ja\u0001首页'], 'ホーム');
  });

  testWidgets(
    'Shavian standard slider only shows for en-Shaw, expands/collapses smoothly and persists the choice',
    (tester) async {
      // Use a tall viewport so the whole settings list is laid out (the
      // language section sits below the fold on the default 800x600 surface).
      tester.view.physicalSize = const Size(800, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Get.put(UiTranslateService());
      final controller = Get.put(AiSettingController());
      await tester.pumpWidget(
        const MaterialApp(
          home: UiTranslateSettingPage(showAppBar: false),
        ),
      );
      await tester.pumpAndSettle();

      // Default language is Japanese: the slider must not be shown.
      expect(find.text('ReadLex'), findsNothing);
      expect(find.text('通用美式'), findsNothing);
      expect(find.text('肖伯纳字母拼写标准'), findsNothing);

      // Select Shavian -> the expander starts animating open.
      controller.saveUiTranslateLang('en-Shaw');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      // Mid-animation: the slider is already mounted and visible (partially).
      expect(find.text('ReadLex'), findsOneWidget);
      final midHeight = tester.getSize(find.byType(BubbleSegmentedControl<String>)).height;
      expect(midHeight, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.text('ReadLex'), findsOneWidget);
      expect(find.text('通用美式'), findsOneWidget);
      expect(find.text('肖伯纳字母拼写标准'), findsOneWidget);

      // Default is ReadLex (left).
      expect(controller.shavianStandard.value, 'readlex');
      final seg = tester.widget<BubbleSegmentedControl<String>>(
        find.byType(BubbleSegmentedControl<String>),
      );
      expect(seg.selectedValue, 'readlex');
      expect(seg.options.map((o) => o.value).toList(), ['readlex', 'ga']);
      expect(seg.options.first.label, 'ReadLex');
      expect(seg.options.last.label, '通用美式');

      // The controls below the language field were pushed down (slider above them).
      final sliderY = tester.getTopLeft(find.byType(BubbleSegmentedControl<String>)).dy;
      final followY = tester.getTopLeft(find.byType(SegmentedButton<String>)).dy;
      expect(sliderY, lessThan(followY));

      // Tap the right option (General American).
      await tester.ensureVisible(find.text('通用美式'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('通用美式'));
      await tester.pumpAndSettle();
      expect(controller.shavianStandard.value, 'ga');
      expect(Pref.uiTranslateShavianStandard, 'ga');
      expect(ShavianConverter.standard, 'ga');
      expect(
        tester
            .widget<BubbleSegmentedControl<String>>(
              find.byType(BubbleSegmentedControl<String>),
            )
            .selectedValue,
        'ga',
      );

      // Switch to another language -> collapse animation, then fully removed.
      controller.saveUiTranslateLang('ko');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      // Still in the tree while collapsing.
      expect(find.text('ReadLex'), findsOneWidget);
      final collapsingHeight = tester
          .getSize(find.byType(BubbleSegmentedControl<String>))
          .height;
      expect(collapsingHeight, greaterThanOrEqualTo(0));
      await tester.pumpAndSettle();
      expect(find.text('ReadLex'), findsNothing);
      expect(find.text('通用美式'), findsNothing);
      expect(find.text('肖伯纳字母拼写标准'), findsNothing);

      // Switching back remembers General American.
      controller.saveUiTranslateLang('en-Shaw');
      await tester.pumpAndSettle();
      expect(find.text('ReadLex'), findsOneWidget);
      expect(controller.shavianStandard.value, 'ga');
      expect(
        tester
            .widget<BubbleSegmentedControl<String>>(
              find.byType(BubbleSegmentedControl<String>),
            )
            .selectedValue,
        'ga',
      );

      // Reach the collapse path again and drain timers.
      controller.saveUiTranslateLang('ja');
      await tester.pumpAndSettle();
      expect(find.text('ReadLex'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    },
  );
}
