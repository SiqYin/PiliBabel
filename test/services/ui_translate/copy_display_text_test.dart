import 'dart:io';

import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

/// 3.10.32 复制口径与展示一致：
/// 复制入口（视频标题/弹幕列表/昵称走同步 uiTx，评论「复制全部」走异步
/// commentTextAsync）取的必须是与展示同一来源的译文；「显示原文」态仍复制原文。
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pili-copy-display-test-',
    );
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    UiTranslateService.warmGlossaryForTest();
    Get.testMode = true;
  });

  setUp(() {
    Pref.uiTranslateEnabled = true;
    Pref.uiTranslateProvider = TranslateProvider.builtin;
    Pref.uiTranslateLang = 'en';
  });

  tearDown(() {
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

  test('同步复制入口与展示同源：缓存命中即译文（static tx 同一入口）', () async {
    final service = UiTranslateService();
    // 生产里由界面渲染先把译文灌进缓存；测试里用异步入口等效灌一次。
    expect(
      await service.commentTextAsync('神里绫华', 'copy-prime'),
      'Kamisato Ayaka',
    );
    Get.put<UiTranslateService>(service, permanent: true);
    // 复制走的 static tx 与展示同一入口：命中缓存即返回译文。
    expect(UiTranslateService.tx('神里绫华'), 'Kamisato Ayaka');
  });

  test('评论「复制全部」异步取词返回译文（窄位选型）', () async {
    Pref.uiTranslateLang = 'ja';
    final service = UiTranslateService();
    final out = await service.commentTextAsync('绝区零', 'rpid-1');
    expect(out, 'ゼンゼロ');
  });

  test('「显示原文」态复制回原文（commentTextAsync 尊重 per-id 开关）', () async {
    Pref.uiTranslateLang = 'ja';
    final service = UiTranslateService();
    service.toggleShowOriginal('rpid-2');
    final out = await service.commentTextAsync('绝区零', 'rpid-2');
    expect(out, '绝区零');
    service.toggleShowOriginal('rpid-2');
    expect(await service.commentTextAsync('绝区零', 'rpid-2'), 'ゼンゼロ');
  });
}
