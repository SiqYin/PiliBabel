import 'dart:io';

import 'package:PiliPlus/pages/setting/ui_translate/language_search.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    final bytes = File(
      'packs/transliterators/v1/uey_to_uly_pack.json.gz',
    ).readAsBytesSync();
    UyghurUeyToUlyConverter.loadFromGzipBytes(bytes);
  });

  tearDown(UyghurUeyToUlyConverter.unload);

  group('Uyghur UEY -> ULY converter (pack-driven)', () {
    test('passes all 10 golden test cases with ASCII half-width apostrophes & punctuation', () {
      expect(UyghurUeyToUlyConverter.convert('سالام'), 'salam');
      expect(UyghurUeyToUlyConverter.convert('ئۇيغۇر'), 'uyghur');
      expect(UyghurUeyToUlyConverter.convert('ئائىلە'), "a'ile");
      expect(UyghurUeyToUlyConverter.convert('نغ'), "n'gh");
      expect(UyghurUeyToUlyConverter.convert('نگ'), "n'g");
      expect(UyghurUeyToUlyConverter.convert('زھ'), "z'h");
      expect(
        UyghurUeyToUlyConverter.convert('ياخشىمۇسىز؟ ئا، ب؛ س۔'),
        'yaxshimusiz? a, b; s.',
      );
      // Per embed guide §1.2/§1.3, Persian Yeh (U+06CC) normalizes to Arabic Yeh (U+064A -> 'y').
      expect(
        UyghurUeyToUlyConverter.convert('م\u0647كت\u0647پ، \u06A9\u06CCتاب، س\u064Eال\u0640ام'),
        'mektep, kytab, salam',
      );
      expect(
        UyghurUeyToUlyConverter.convert('٢٠٢٥ يىلى https://example.com'),
        '2025 yili https://example.com',
      );
      expect(
        UyghurUeyToUlyConverter.convert(
          'ئېغىر. ئۆزبەك! ئۈن؟',
          capitalizeSentences: true,
        ),
        'Éghir. Özbek! Ün?',
      );
    });

    test('normalizes leaked Chinese full-width punctuation & curly apostrophes to ASCII', () {
      expect(
        UyghurUeyToUlyConverter.convert('ئائىلە，نغ、نگ。زھ：ئۇيغۇر（تېست）？！'),
        "a'ile, n'gh, n'g. z'h: uyghur (tést)?!",
      );
      expect(
        UyghurUeyToUlyConverter.normalizeUlyPunctuation(
          'Sür\u2019et，Me\u2019shuqlar！https://example.com?a=1，2 {0}',
        ),
        "Sür'et, Me'shuqlar! https://example.com?a=1，2 {0}",
      );
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('粉丝'), "Me'shuqlar");
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('倍速'), "Sür'et");
    });

    test('preserves placeholders, URLs, and proper noun casing', () {
      expect(
        UyghurUeyToUlyConverter.convert(
          'bilibili {0} ai vip https://example.com/test?a=1 سالام',
          capitalizeSentences: true,
        ),
        'Bilibili {0} AI VIP https://example.com/test?a=1 salam',
      );
    });

    test('unload clears all rules so converter cannot transliterate', () {
      expect(UyghurUeyToUlyConverter.isLoaded, isTrue);
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('推荐'), isNotNull);
      UyghurUeyToUlyConverter.unload();
      expect(UyghurUeyToUlyConverter.isLoaded, isFalse);
      expect(UyghurUeyToUlyConverter.convert('سالام'), 'سالام');
      expect(UyghurUeyToUlyConverter.lookupOfflineUi('推荐'), isNull);
    });
  });

  group('ug-Latn language metadata & picker order', () {
    test('ug-Latn is LTR, unofficial, variant of ug, placed right after ug', () {
      final lang = appLanguageByCode('ug-Latn');
      expect(lang.code, 'ug-Latn');
      expect(lang.isRtl, isFalse);
      expect(lang.official, isFalse);
      expect(lang.uyghurLatinScriptOnly, isTrue);
      expect(lang.variantOf, 'ئۇيغۇرچە');

      final codes = pickerLanguageRows.map((e) => e.code).toList();
      final ugIdx = codes.indexOf('ug');
      final ulyIdx = codes.indexOf('ug-Latn');
      expect(ugIdx, greaterThanOrEqualTo(0));
      expect(ulyIdx, ugIdx + 1);
    });

    test('isStaleTranslation rejects leaked Arabic or Han for ug-Latn', () {
      expect(
        UiTranslateService.isStaleTranslation('首页', 'باش بەت', 'ug-Latn'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('首页', '首页', 'ug-Latn'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('首页', 'Bash bet', 'ug-Latn'),
        isFalse,
      );
      expect(containsArabicScript('باش بەت'), isTrue);
      expect(containsArabicScript('Bash bet'), isFalse);
    });

    test('search aliases match ug-Latn', () {
      for (final q in <String>['uly', 'uyghur latin', '拉丁维文']) {
        expect(
          filterAppLanguagesByQuery(appLanguages, q).map((e) => e.code),
          contains('ug-Latn'),
          reason: 'Query "$q" should match ug-Latn',
        );
      }
    });
  });
}
