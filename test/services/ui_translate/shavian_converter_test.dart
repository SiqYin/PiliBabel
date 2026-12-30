import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/pages/setting/ui_translate/language_search.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_converter.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    final zipBytes = File('packs/transliterators/v1/en_shaw_pack.zip').readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final entry = archive.files.firstWhere((f) => f.name == 'shavian_pack.json.gz');
    ShavianConverter.loadFromGzipBytes(Uint8List.fromList(entry.content as List<int>));
  });

  tearDownAll(ShavianConverter.unload);

  group('Shavian v0.2.0 §5 acceptance test vectors (exact match)', () {
    const vectors = <(String, String)>[
      ('cat', '𐑒𐑨𐑑'),
      ('Hello, world!', '𐑣𐑩𐑤𐑴, 𐑢𐑼𐑤𐑛!'),
      (
        'The quick brown fox jumps over 13 lazy dogs.',
        '𐑞𐑩 𐑒𐑢𐑦𐑒 𐑚𐑮𐑬𐑯 𐑓𐑭𐑒𐑕 𐑡𐑳𐑥𐑐𐑕 𐑴𐑝𐑼 𐑔𐑼𐑑𐑰𐑯 𐑤𐑱𐑟𐑰 𐑛𐑭𐑜𐑟.',
      ),
      (
        'I met John in New York last Friday.',
        '𐑲 𐑥𐑧𐑑 ·𐑡𐑭𐑯 𐑦𐑯 ·𐑯𐑵 ·𐑘𐑷𐑮𐑒 𐑤𐑨𐑕𐑑 ·𐑓𐑮𐑲𐑛𐑰.',
      ),
      (
        r'1st 3.14 $5.50 1,000',
        '𐑓𐑼𐑕𐑑 𐑔𐑮𐑰 𐑐𐑶𐑯𐑑 𐑢𐑳𐑯 𐑓𐑷𐑮 𐑓𐑲𐑝 𐑛𐑭𐑤𐑼𐑟 𐑩𐑯𐑛 𐑓𐑦𐑓𐑑𐑰 𐑕𐑧𐑯𐑑𐑕 𐑢𐑳𐑯 𐑔𐑬𐑟𐑩𐑯𐑛',
      ),
      ('RP and ATM', '·𐑭𐑮𐑐𐑰 𐑩𐑯𐑛 ·𐑱𐑑𐑰𐑧𐑥'),
      ('café', '𐑒𐑩𐑓𐑱'),
      ('well-known', '𐑢𐑧𐑤-𐑯𐑴𐑯'),
      ('U.S. policy', '𐑿.𐑧𐑕. 𐑐𐑭𐑤𐑩𐑕𐑰'),
    ];

    for (final (input, expected) in vectors) {
      test('"$input" -> "$expected"', () {
        final r = ShavianConverter.textToShavian(input);
        expect(r.shavian, expected);
        expect(r.segments.map((s) => s.text).join(), r.shavian);
      });
    }

    test('extra assertions: unknown empty, abbrev, and uk mode', () {
      final hello = ShavianConverter.textToShavian('Hello, world!');
      expect(hello.unknown, isEmpty);

      final abbrev = ShavianConverter.textToShavian(
        'the land of the free',
        abbrev: true,
        namerDot: false,
      );
      expect(abbrev.shavian, '𐑞 𐑤𐑨𐑯𐑛 𐑝 𐑞 𐑓𐑮𐑰');

      final uk = ShavianConverter.textToShavian(
        'book hot very hurry',
        mode: 'uk',
        namerDot: false,
      );
      expect(uk.shavian, '𐑚𐑫𐑒 𐑣𐑪𐑑 𐑝𐑧𐑮𐑰 𐑣𐑳𐑮𐑰');
    });

    test('convertUiText preserves placeholders, URLs, and emails', () {
      final out = ShavianConverter.convertUiText(
        'Hello {0}, visit https://example.com/path or mail dev@example.com',
      );
      expect(out, contains('{0}'));
      expect(out, contains('https://example.com/path'));
      expect(out, contains('dev@example.com'));
      expect(containsShavianScript(out), isTrue);
    });
  });

  group('en-Shaw language metadata, order, aliases & staleness', () {
    test('en-Shaw is unofficial, variant of English, placed right after en', () {
      final lang = appLanguageByCode('en-Shaw');
      expect(lang.code, 'en-Shaw');
      expect(lang.official, isFalse);
      expect(lang.variantOf, 'English');
      expect(lang.shavianScriptOnly, isTrue);

      final codes = pickerLanguageRows.map((e) => e.code).toList();
      final enIdx = codes.indexOf('en');
      final shawIdx = codes.indexOf('en-Shaw');
      expect(shawIdx, enIdx + 1);
    });

    test('search aliases match en-Shaw', () {
      for (final q in ['shavian', 'shaw', '肖伯纳', '萧伯纳', 'en-Shaw']) {
        expect(
          filterAppLanguagesByQuery(appLanguages, q).map((e) => e.code),
          contains('en-Shaw'),
          reason: 'Query "$q" should match en-Shaw',
        );
      }
    });

    test('isStaleTranslation rejects Han or non-Shavian outputs for en-Shaw', () {
      expect(
        UiTranslateService.isStaleTranslation('首页', 'Home', 'en-Shaw'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('首页', '首页', 'en-Shaw'),
        isTrue,
      );
      expect(
        UiTranslateService.isStaleTranslation('首页', '𐑣𐑴𐑥', 'en-Shaw'),
        isFalse,
      );
    });
  });
}
