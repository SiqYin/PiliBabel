import 'dart:io';

import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

/// 字幕翻譯與彈幕翻譯接入術語表：
/// 整行／整條命中的術語直接採用官方譯名，句中出現的術語注入提示詞。
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'pili-glossary-content-test-',
    );
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    UiTranslateService.warmGlossaryForTest();
  });

  setUp(() {
    Pref.uiTranslateEnabled = true;
    Pref.uiTranslateProvider = TranslateProvider.builtin;
    Pref.uiTranslateLang = 'en';
  });

  tearDown(() {
    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'zh-CN';
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('字幕整行命中術語表時直接採用官方譯名（不走模型）', () async {
    final service = UiTranslateService();
    final out = await service.translateSubtitleLines(
      const ['神里绫华', '纳西妲'],
    );
    expect(out, ['Kamisato Ayaka', 'Nahida']);
  });

  test('彈幕整條命中術語表時同樣直接採用官方譯名（窄位選簡稱）', () async {
    Pref.uiTranslateLang = 'ja';
    final service = UiTranslateService();
    final out = await service.translateSubtitleLines(
      const ['绝区零'],
      hintWidth: UiTextWidth.tight,
    );
    expect(out, ['ゼンゼロ']);
  });

  test('句中的術語注入提示詞（按調用處寬度選型）', () {
    final hints = UiTranslateService.glossaryPromptHintsForTest(
      const ['神里绫华登场了'],
      'en',
      widths: const {'神里绫华登场了': UiTextWidth.tight},
    );
    expect(hints, contains('神里绫华'));
    expect(hints, contains('Kamisato Ayaka'));
  });
}
