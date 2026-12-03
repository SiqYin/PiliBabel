import 'package:flutter_test/flutter_test.dart';
import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/pages/setting/ui_translate/language_search.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';

void main() {
  group('传统蒙文（mn-Mong）支持', () {
    test('条目元数据与书写方向（横排 LTR、传统蒙文字母、官方清单外）', () {
      final l = appLanguageByCode('mn-Mong');
      expect(l.code, 'mn-Mong');
      expect(l.name, 'ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ');
      expect(l.official, isFalse);
      expect(l.isRtl, isFalse);
      expect(l.chineseFamily, isFalse);
      expect(l.nativeScript, 'mongolian');
      expect(l.mongolianScriptOnly, isTrue);
      expect(l.latinOnly, isFalse);
      expect(l.variantOf, 'Монгол');

      final cyrillic = appLanguageByCode('mn');
      expect(cyrillic.code, 'mn');
      expect(cyrillic.mongolianScriptOnly, isFalse);
      expect(cyrillic.variantOf, isNull);
    });

    test('官方与清单外语言计数更新', () {
      expect(kOfficialLanguageCount, 150);
      expect(kUnofficialLanguageCount, 7);
    });

    test('脚本判定：传统蒙文字母 / 西里尔字母 / 原生脚本跳过与双向 LTR', () {
      expect(containsMongolianScript('ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ'), isTrue);
      expect(containsMongolianScript('Монгол бичиг'), isFalse);
      expect(containsCyrillic('Монгол бичиг'), isTrue);
      expect(containsCyrillic('ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ'), isFalse);

      expect(looksLikeNativeScript('ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ', 'mongolian'), isTrue);
      expect(looksLikeNativeScript('ᠮᠣᠩᠭᠣᠯ᠃', 'mongolian'), isTrue);
      expect(looksLikeNativeScript('᠃', 'mongolian'), isFalse);
      expect(looksLikeNativeScript('Монгол', 'mongolian'), isFalse);
      expect(looksLikeNativeScript('中文 ᠮᠣᠩᠭᠣᠯ', 'mongolian'), isTrue);

      expect(firstStrongIsRtl('ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ'), isFalse);
    });

    test('locale 解析：mn_Mong 与 mn 各自归位', () {
      expect(languageCodeFromLocale('mn_Mong'), 'mn-Mong');
      expect(languageCodeFromLocale('mn-Mong'), 'mn-Mong');
      expect(languageCodeFromLocale('mn_Mong_CN'), 'mn-Mong');
      expect(languageCodeFromLocale('mn_MN'), 'mn');
      expect(languageCodeFromLocale('mn'), 'mn');
    });

    test('搜索别名与选择器排序（紧挨西里尔蒙文之后）', () {
      for (final q in <String>[
        'traditional mongolian',
        'mongolian',
        'hudum',
        'mongol bichig',
        '传统蒙文',
        '传统蒙古文',
        '蒙文',
        'ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ',
      ]) {
        expect(
          filterAppLanguagesByQuery(appLanguages, q).map((e) => e.code),
          contains('mn-Mong'),
          reason: '搜索「$q」应命中 mn-Mong',
        );
      }

      final codes = pickerLanguageRows.map((e) => e.code).toList();
      final mnIdx = codes.indexOf('mn');
      final mongIdx = codes.indexOf('mn-Mong');
      expect(mnIdx, greaterThanOrEqualTo(0));
      expect(mongIdx, mnIdx + 1);
    });

    test('内置传统蒙文黑体字体回退族名配置完整', () {
      expect(AppFont.bundledMongolianFamily, 'Noto Sans Mongolian');
      expect(
        AppFont.bundledFontFallback,
        contains(AppFont.bundledMongolianFamily),
      );
    });

    test('isStaleTranslation 自动判废 3.10.16 遗留的西里尔/中文混杂缓存', () {
      expect(
        UiTranslateService.isStaleTranslation('首页', 'Нүүр хуудас', 'mn-Mong'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation(
          '动态',
          'ᠮᠣᠩᠭᠣᠯ кирилл',
          'mn-Mong',
        ),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('首页', '首页', 'mn-Mong'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation(
          '首页',
          'ᠨᠢᠭᠤᠷ ᠬᠠᠭᠤᠳᠠᠰᠤ',
          'mn-Mong',
        ),
        isFalse,
      );
    });
  });
}
