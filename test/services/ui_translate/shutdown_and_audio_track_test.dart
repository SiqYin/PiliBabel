import 'dart:io';

import 'package:PiliPlus/plugin/pl_player/models/fullscreen_layout.dart';
import 'package:PiliPlus/services/shutdown_timer_service.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pili-shutdown-audio-track-test-',
    );
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    UiTranslateService.warmGlossaryForTest();
    Get.testMode = true;
  });

  setUp(() async {
    await GStorage.setting.clear();
    Pref.uiTranslateEnabled = true;
    Pref.uiTranslateProvider = TranslateProvider.builtin;
    Pref.uiTranslateBuiltinModel = BuiltinTranslateModel.fast2b;
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateLang = 'ja';
  });

  tearDown(() {
    shutdownTimerService.reset(0);
    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'zh-CN';
    if (Get.isRegistered<UiTranslateService>()) {
      Get.delete<UiTranslateService>(force: true);
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('占位符校验与定时关闭译文修复', () {
    test('hasMissingPlaceholders 与 isStaleTranslation 拦截丢失占位符的译文', () {
      expect(UiTranslateService.hasMissingPlaceholders('{0}分钟', '0分'), isTrue);
      expect(
        UiTranslateService.hasMissingPlaceholders('{0}分钟', '15分'),
        isTrue,
      );
      expect(
        UiTranslateService.hasMissingPlaceholders('{0}小时{1}分钟', '0時間1分'),
        isTrue,
      );
      expect(
        UiTranslateService.hasMissingPlaceholders('{0}分钟', '{0}分'),
        isFalse,
      );
      expect(
        UiTranslateService.hasMissingPlaceholders('{0}小时{1}分钟', '{0}時間{1}分'),
        isFalse,
      );

      expect(
        UiTranslateService.isStaleTranslation('{0}分钟', '0分', 'ja'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('{0}小时{1}分钟', '0時間1分', 'ja'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('{0}分钟', '{0}分', 'ja'),
        isFalse,
      );
    });

    test('加载缓存时自动清理丢占位符的旧条目，且 pinned 译文正确渲染 15/30/45/60', () {
      const sep = '\u0001';
      Pref.uiTranslateCache = {
        'ja$sep{0}分钟': '0分',
        'ja$sep定时关闭': '定期終了',
      };
      final service = UiTranslateService();
      Get.put<UiTranslateService>(service, permanent: true);

      expect(Pref.uiTranslateCache.containsKey('ja$sep{0}分钟'), isFalse);
      expect(Pref.uiTranslateCache['ja$sep定时关闭'], '定期終了');

      expect(uiTxP('{0}分钟', [15]), '15分');
      expect(uiTxP('{0}分钟', [30]), '30分');
      expect(uiTxP('{0}分钟', [45]), '45分');
      expect(uiTx('60分钟'), '60分');
      expect(uiTxP('{0}小时', [2]), '2時間');
      expect(uiTxP('{0}小时{1}分钟', [1, 30]), '1時間30分');

      Pref.uiTranslateLang = 'ko';
      expect(uiTxP('{0}分钟', [15]), '15분');
      expect(uiTxP('{0}小时{1}分钟', [1, 30]), '1시간 30분');

      Pref.uiTranslateLang = 'en';
      expect(uiTxP('{0}分钟', [45]), '45 min');
      expect(uiTxP('{0}小时{1}分钟', [1, 30]), '1 hr 30 min');
    });

    test('uiTxP 在未注册翻译服务时回退原文模板，绝不输出 0分', () {
      expect(uiTxP('{0}分钟', [15]), '15分钟');
      expect(uiTxP('{0}分钟', [30]), '30分钟');
      expect(uiTxP('{0}分钟', [45]), '45分钟');
    });

    testWidgets('窄屏 320px 下定时关闭面板无重复 0分、无溢出、底部两按钮都完整可点', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(() async {
        const sep = '\u0001';
        Pref.uiTranslateCache = {
          'ja$sep{0}分钟': '0分',
          'ja$sep定时关闭': '定期終了',
          'ja$sep禁用': '無効化',
          'ja$sep自定义': 'カスタム',
          'ja$sep额外等待视频播放完毕': '動画の再生が完了するまで待機しています',
          'ja$sep倒计时结束:': 'カウントダウン終了:',
          'ja$sep暂停视频': '動画を一時停止',
          'ja$sep退出APP': 'アプリを終了',
          'ja$sep当前播放结束后关闭': '現在の再生終了後に閉じる',
        };
        final service = UiTranslateService();
        Get.put<UiTranslateService>(service, permanent: true);
        await GStorage.setting.flush();
      });

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => shutdownTimerService.showScheduleExitDialog(
                    context,
                    isFullScreen: false,
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('0分'), findsNothing);
      expect(find.text('15分'), findsOneWidget);
      expect(find.text('30分'), findsOneWidget);
      expect(find.text('45分'), findsOneWidget);
      expect(find.text('60分'), findsOneWidget);

      final pauseFinder = find.textContaining('動画を一時停止');
      final exitFinder = find.textContaining('アプリを終了');

      await tester.scrollUntilVisible(pauseFinder, 120);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(exitFinder, 120);
      await tester.pumpAndSettle();

      expect(pauseFinder, findsOneWidget);
      expect(exitFinder, findsOneWidget);

      final pauseRect = tester.getRect(pauseFinder);
      final exitRect = tester.getRect(exitFinder);
      expect(pauseRect.left, greaterThanOrEqualTo(0));
      expect(pauseRect.right, lessThanOrEqualTo(320));
      expect(exitRect.left, greaterThanOrEqualTo(0));
      expect(exitRect.right, lessThanOrEqualTo(320));

      await tester.tap(exitFinder);
      await tester.pumpAndSettle();
      await tester.tap(pauseFinder);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.runAsync(() async {
        Pref.uiTranslateEnabled = false;
        Get.delete<UiTranslateService>(force: true);
        await GStorage.setting.flush();
        await Future<void>.delayed(const Duration(milliseconds: 1600));
      });
    });
  });

  group('音轨切换控件与默认设置回归', () {
    test('PlayerLayoutControl.aiTranslate 标签已改为音轨且保留枚举名兼容配置', () {
      expect(PlayerLayoutControl.aiTranslate.name, 'aiTranslate');
      expect(PlayerLayoutControl.aiTranslate.label, '音轨');
      expect(
        PlayerLayoutControl.fromName('aiTranslate'),
        PlayerLayoutControl.aiTranslate,
      );
    });

    test('Pref.audioTrackFollowUiLang 默认为 true 且可切换为原声', () {
      expect(Pref.audioTrackFollowUiLang, isTrue);
      Pref.audioTrackFollowUiLang = false;
      expect(Pref.audioTrackFollowUiLang, isFalse);
      Pref.audioTrackFollowUiLang = true;
      expect(Pref.audioTrackFollowUiLang, isTrue);
    });

    test('PrewarmStrings 覆盖定时关闭与音轨切换文案', () {
      expect(
        PrewarmStrings.video,
        containsAll(['音轨', '切换音轨', '原声音轨', '已切换音轨', '{0}分钟', '60分钟']),
      );
      expect(
        PrewarmStrings.setting,
        containsAll(['打开视频时的默认音轨', '跟随应用语言', '原声音轨']),
      );
    });
  });
}
