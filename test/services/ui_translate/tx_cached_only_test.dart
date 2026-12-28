import 'dart:io';

import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pili-tx-cached-only-');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    UiTranslateService.warmGlossaryForTest();
    Get.testMode = true;
  });

  setUp(() {
    Pref.uiTranslateEnabled = true;
    Pref.uiTranslateProvider = TranslateProvider.builtin;
    Pref.uiTranslateLang = 'ja';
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

  test('txCachedOnly 命中术语/缓存同步返回，未命中仅返回原文不入队', () {
    final service = UiTranslateService();
    Get.put<UiTranslateService>(service, permanent: true);
    expect(UiTranslateService.txCachedOnly('绝区零'), 'ゼンゼロ');
    const uncached = '这是一条未缓存的测试弹幕文本999';
    expect(UiTranslateService.txCachedOnly(uncached), uncached);
    expect(service.cachedCount, 0);
  });
}
