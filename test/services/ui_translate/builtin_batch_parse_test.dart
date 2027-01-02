import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UiTranslateService.parseBuiltinBatchJson', () {
    test('合法 6 条 JSON 数组完整解析', () {
      const sources = ['标题一', '标题二', '标题三', '标题四', '标题五', '标题六'];
      const raw = '["タイトル1","タイトル2","タイトル3","タイトル4","タイトル5","タイトル6"]';
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          raw,
          sources,
          langCode: 'ja',
        ),
        ['タイトル1', 'タイトル2', 'タイトル3', 'タイトル4', 'タイトル5', 'タイトル6'],
      );
    });

    test('支持 Markdown json 代码块围栏与元信息剥离', () {
      const sources = ['你好', '再见'];
      const raw = '```json\n["こんにちは（翻訳できません）", "さようなら"]\n```';
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          raw,
          sources,
          langCode: 'ja',
        ),
        ['こんにちは', 'さようなら'],
      );
    });

    test('非法 JSON 或条数不匹配返回 null 触发整体回退', () {
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          'not json at all',
          ['a', 'b'],
          langCode: 'ja',
        ),
        isNull,
      );
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          '["only-one"]',
          ['a', 'b'],
          langCode: 'ja',
        ),
        isNull,
      );
    });

    test('单条缺失占位符/自我循环/纯罗马字含汉字仅标记对应槽位为 null', () {
      const sources = ['共 {0} 条', '正常标题', '循环测试'];
      const raw = '["全件", "通常のタイトル", "テスト, テスト, テスト"]';
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          raw,
          sources,
          langCode: 'ja',
        ),
        [null, '通常のタイトル', null],
      );

      expect(
        UiTranslateService.parseBuiltinBatchJson(
          '["漢字あり", "Lí-hó"]',
          ['你好', '你好'],
          langCode: 'nan-TW-latn',
          latinOnly: true,
        ),
        [null, 'Lí-hó'],
      );
    });

    test('单条代码幻觉或粘连循环仅标记对应槽位为 null', () {
      const sources = ['小美满', '相爱就像风一样', '正常句子'];
      final loopedTail = 'NavController' * 8;
      final raw = '["$loopedTail", "UserManager.getUserById(1).displayName || navController.currentDestination?.route.toString()", "普通の文"]';
      expect(
        UiTranslateService.parseBuiltinBatchJson(
          raw,
          sources,
          langCode: 'ja',
        ),
        [null, null, '普通の文'],
      );
    });

    test('collectGuardedStream 在粘连循环流中提前中止并触发 onAbort', () async {
      var aborted = false;
      Stream<String> endlessLoop() async* {
        for (var i = 0; i < 100; i++) {
          yield 'NavController';
        }
      }

      await expectLater(
        () => UiTranslateService.collectGuardedStream(
          endlessLoop(),
          maxChars: 2000,
          onAbort: () => aborted = true,
        ),
        throwsFormatException,
      );
      expect(aborted, isTrue);
    });

    test('collectGuardedStream 在超长流中提前中止并触发 onAbort', () async {
      var aborted = false;
      Stream<String> tooLong() async* {
        for (var i = 0; i < 50; i++) {
          yield 'あいうえおかきくけこ';
        }
      }

      await expectLater(
        () => UiTranslateService.collectGuardedStream(
          tooLong(),
          maxChars: 100,
          onAbort: () => aborted = true,
        ),
        throwsFormatException,
      );
      expect(aborted, isTrue);
    });
  });
}
