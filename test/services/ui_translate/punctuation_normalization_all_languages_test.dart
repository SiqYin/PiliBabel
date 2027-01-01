import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_ui_translations.dart';
import 'package:PiliPlus/services/ui_translate/punctuation_normalizer.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    final ueyBytes = File(
      'packs/transliterators/v1/uey_to_uly_pack.json.gz',
    ).readAsBytesSync();
    UyghurUeyToUlyConverter.loadFromGzipBytes(ueyBytes);
  });

  tearDownAll(() async {
    Get.reset();
    UyghurUeyToUlyConverter.unload();
    await GStorage.setting.close();
  });

  setUp(() async {
    await GStorage.setting.clear();
    await GStorage.setting.put(SettingBoxKey.uiTranslateEnabled, true);
    Get.reset();
  });

  group('All 159 appLanguages exhaustive punctuation audit', () {
    test('every language in appLanguages has valid profile & exact bucket counts', () {
      expect(appLanguages.length, 159);
      final counts = <PunctuationProfile, int>{};
      for (final lang in appLanguages) {
        final p = punctuationProfileForLanguage(lang.code);
        counts[p] = (counts[p] ?? 0) + 1;
      }
      expect(counts[PunctuationProfile.cjkChinese], 6);
      expect(counts[PunctuationProfile.cjkJapanese], 1);
      expect(counts[PunctuationProfile.uyghurLatin], 1);
      expect(counts[PunctuationProfile.shavian], 1);
      expect(counts[PunctuationProfile.mongolianTraditional], 1);
      expect(counts[PunctuationProfile.tibetan], 1);
      expect(counts[PunctuationProfile.myanmar], 1);
      expect(counts[PunctuationProfile.khmer], 1);
      expect(counts[PunctuationProfile.ethiopic], 2);
      expect(counts[PunctuationProfile.armenian], 2);
      expect(counts[PunctuationProfile.indicDanda], 8);
      expect(counts[PunctuationProfile.arabicStandard], 12);
      expect(counts[PunctuationProfile.urduFullStop], 1);
      expect(counts[PunctuationProfile.thaana], 1);
      expect(counts[PunctuationProfile.halfwidthWestern], 120);
      expect(counts.values.fold<int>(0, (a, b) => a + b), 159);
    });

    test('zero leaked CJK full-width punct or 1em curly quotes remain across all non-CJK languages', () {
      const sample =
          'A，B、C。D：E；F？G！‘h’“i”（j）【k】～　1,000 3.14 12:30 '
          'https://example.com?a=1，2 user@example.com {0} `x，y`';
      final forbiddenInNonCjk = RegExp(
        r'[\uFF0C\u3001\u3002\uFF1A\uFF1B\uFF1F\uFF01\uFF08\uFF09\u3010\u3011\uFF5E\u3000\u2018\u2019\u201C\u201D]',
      );

      for (final lang in appLanguages) {
        final profile = punctuationProfileForLanguage(lang.code);
        final out = normalizePunctuation(sample, lang.code);

        // Protected spans must always survive verbatim for every single language.
        expect(
          out,
          contains('https://example.com?a=1，2'),
          reason: '${lang.code} mutated URL',
        );
        expect(
          out,
          contains('user@example.com'),
          reason: '${lang.code} mutated email',
        );
        expect(out, contains('{0}'), reason: '${lang.code} mutated placeholder');
        expect(out, contains('`x，y`'), reason: '${lang.code} mutated code span');
        expect(out, contains('1,000'), reason: '${lang.code} broke 1,000');
        expect(out, contains('3.14'), reason: '${lang.code} broke 3.14');
        expect(out, contains('12:30'), reason: '${lang.code} broke 12:30');

        if (profile == PunctuationProfile.cjkChinese ||
            profile == PunctuationProfile.cjkJapanese) {
          continue;
        }

        // Strip protected spans before checking for leaked CJK punctuation.
        final visible = out
            .replaceAll('https://example.com?a=1，2', '')
            .replaceAll('`x，y`', '');
        expect(
          forbiddenInNonCjk.hasMatch(visible),
          isFalse,
          reason:
              '${lang.code} (${profile.name}) leaked CJK/curly punct in: $visible',
        );
      }
    });
  });

  group('Per-script punctuation rules verification', () {
    test('Uyghur Latin (ug-Latn): strict ASCII apostrophe & half-width punct', () {
      expect(
        UyghurUeyToUlyConverter.convert('ئائىلە، نغ، نگ، زھ。'),
        "a'ile, n'gh, n'g, z'h.",
      );
      expect(
        normalizePunctuation('Sür\u2019etʼ，Me\u2019shuqlar！', 'ug-Latn'),
        "Sür'et', Me'shuqlar!",
      );
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('粉丝'), "Me'shuqlar");
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('倍速'), "Sür'et");
    });

    test('Latin, Cyrillic, Korean, Vietnamese, Uzbek preserve authentic marks and strip curly/CJK', () {
      expect(
        normalizePunctuation('Don\u2019t stop，\u201CHello\u201D！（test）。', 'en'),
        'Don\'t stop, "Hello"! (test).',
      );
      expect(
        normalizePunctuation('L\u2019utilisateur：ok，merci。', 'fr'),
        "L'utilisateur: ok, merci.",
      );
      expect(
        normalizePunctuation('한국어，테스트。\u201C안녕\u201D！', 'ko'),
        '한국어, 테스트. "안녕"!',
      );
      expect(
        normalizePunctuation('Привет，мир！\u201Cтест\u201D。', 'ru'),
        'Привет, мир! "тест".',
      );
      // Uzbek & Hawaiian modifier turned comma U+02BB stays intact.
      expect(normalizePunctuation('O\u02BBzbekcha，til。', 'uzn-latn'), 'O\u02BBzbekcha, til.');
      expect(normalizePunctuation('\u02BBŌlelo Hawai\u02BBi，ok。', 'haw-latn'), '\u02BBŌlelo Hawai\u02BBi, ok.');
    });

    test('Japanese converts Chinese comma/guillemets only; Chinese stays untouched', () {
      expect(normalizePunctuation('テスト，確認《タイトル》', 'ja'), 'テスト、確認『タイトル』');
      expect(normalizePunctuation('中文，测试。《标题》', 'zh-TW'), '中文，测试。《标题》');
      expect(normalizePunctuation('中文，测试。《标题》', 'yue-Hant'), '中文，测试。《标题》');
    });

    test('Arabic, Persian, Uyghur(UEY), Urdu, Thaana use native RTL punctuation', () {
      expect(normalizePunctuation('مرحبا, عالم; كيف حالك?', 'ar'), 'مرحبا، عالم؛ كيف حالك؟');
      expect(normalizePunctuation('سلام، دنیا。', 'fas-arab'), 'سلام، دنیا.');
      expect(normalizePunctuation('سالام，دۇنيا？', 'ug'), 'سالام، دۇنيا؟');
      expect(normalizePunctuation('سلام，دنیا。', 'urd-arab'), 'سلام، دنیا۔');
      expect(normalizePunctuation('ހެލޯ, ދުނިޔެ?', 'div-thaa'), 'ހެލޯ، ދުނިޔެ؟');
    });

    test('Indic danda, Mongolian, Tibetan, Myanmar, Khmer, Ethiopic, Armenian, Shavian', () {
      expect(normalizePunctuation('नमस्ते。3.14', 'hi'), 'नमस्ते। 3.14');
      expect(normalizePunctuation('বাংলা。', 'ben-beng'), 'বাংলা।');
      expect(normalizePunctuation('ᠮᠣᠩᠭᠣᠯ，ᠰᠠᠢᠨ。', 'mn-Mong'), 'ᠮᠣᠩᠭᠣᠯ᠂ᠰᠠᠢᠨ᠃');
      expect(mongolianUiTranslations['影视'], contains('\u1802'));
      expect(mongolianUiTranslations['影视'], isNot(contains(',')));
      expect(normalizePunctuation('བོད་ཡིག。', 'bo'), 'བོད་ཡིག།');
      expect(normalizePunctuation('မြန်မာ，စမ်းသပ်။', 'mya-mymr'), 'မြန်မာ၊စမ်းသပ်။');
      expect(normalizePunctuation('ខ្មែរ。', 'khm-khmr'), 'ខ្មែរ។');
      expect(normalizePunctuation('አማርኛ，ሰላም።', 'amh-ethi'), 'አማርኛ፣ሰላም።');
      expect(normalizePunctuation('Հայերեն。', 'hye-armn'), 'Հայերեն։');
      expect(normalizePunctuation('·𐑡𐑭𐑯，𐑣𐑩𐑤𐑴！', 'en-Shaw'), '·𐑡𐑭𐑯, 𐑣𐑩𐑤𐑴!');
    });

    test('localizedListSeparator & localizedColonSeparator cover key scripts', () {
      expect(localizedListSeparator('zh-CN'), '、');
      expect(localizedListSeparator('ja'), '、');
      expect(localizedListSeparator('ug-Latn'), ', ');
      expect(localizedListSeparator('en'), ', ');
      expect(localizedListSeparator('ar'), '، ');
      expect(localizedListSeparator('mn-Mong'), '᠂ ');
      expect(localizedListSeparator('amh-ethi'), '፣ ');
      expect(localizedListSeparator('mya-mymr'), '၊ ');

      expect(localizedColonSeparator('zh-TW'), '：');
      expect(localizedColonSeparator('ja'), '：');
      expect(localizedColonSeparator('ug-Latn'), ': ');
      expect(localizedColonSeparator('mn-Mong'), '᠄ ');
      expect(localizedColonSeparator('amh-ethi'), '፥ ');
    });
  });

  group('UiTranslateService integration (cache heal, glossary, uiListJoin)', () {
    test('loadCache auto-repairs cached ug-Latn and en punctuation in-place', () async {
      Pref.uiTranslatePromptRevision = 11;
      await GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ug-Latn');
      Pref.uiTranslateCache = <String, String>{
        'ug-Latn\u0001测试': 'Sür\u2019et，a\u2019ile。',
        'en\u0001测试2': 'Don\u2019t stop，ok！',
      };

      final svc = Get.put(UiTranslateService());
      expect(UiTranslateService.tx('测试'), "Sür'et, a'ile.");

      await GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'en');
      expect(UiTranslateService.tx('测试2'), "Don't stop, ok!");
      expect(svc, same(UiTranslateService.to));

      // Verify persisted cache was healed cleanly without losing entries.
      final persisted = Pref.uiTranslateCache;
      expect(persisted['ug-Latn\u0001测试'], "Sür'et, a'ile.");
      expect(persisted['en\u0001测试2'], "Don't stop, ok!");
    });

    test('glossary exact translation normalizes en/ko curly quotes and colons', () {
      UiTranslateService.warmGlossaryForTest();
      expect(
        UiTranslateService.glossaryTranslationForTest(
          '赤月之形',
          'en',
        ),
        isNot(contains('\u2019')),
      );
    });

    test('uiListJoin and uiColonSep adapt dynamically to active language', () {
      Get.put(UiTranslateService());
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'zh-CN');
      expect(uiListJoin(['A', 'B']), 'A、B');
      expect(uiColonSep(), '：');

      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ug-Latn');
      expect(uiListJoin(['A', 'B']), 'A, B');
      expect(uiColonSep(), ': ');

      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'ar');
      expect(uiListJoin(['A', 'B']), 'A، B');

      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'mn-Mong');
      expect(uiListJoin(['A', 'B']), 'A᠂ B');
      expect(uiColonSep(), '᠄ ');
    });
  });
}
