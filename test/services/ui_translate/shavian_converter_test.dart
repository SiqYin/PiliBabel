import 'dart:convert';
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
    final zipBytes = File(
      'packs/transliterators/v1/en_shaw_pack.zip',
    ).readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final entry = archive.files.firstWhere(
      (f) => f.name == 'shavian_pack.json.gz',
    );
    ShavianConverter.loadFromGzipBytes(
      Uint8List.fromList(entry.content as List<int>),
    );
  });

  tearDownAll(ShavianConverter.unload);
  tearDown(() => ShavianConverter.standard = ShavianConverter.standardReadlex);

  group('Shavian v1.0.0 ReadLex standard (default) vectors', () {
    const vectors = <(String, String)>[
      ('cat', '𐑒𐑨𐑑'),
      ('Hello, world!', '𐑣𐑧𐑤𐑴, 𐑢𐑻𐑤𐑛!'),
      (
        'The quick brown fox jumps over 13 lazy dogs.',
        '𐑞 𐑒𐑢𐑦𐑒 𐑚𐑮𐑬𐑯 𐑓𐑪𐑒𐑕 𐑡𐑳𐑥𐑐𐑕 𐑴𐑝𐑼 𐑔𐑻𐑑𐑰𐑯 𐑤𐑱𐑟𐑦 𐑛𐑪𐑜𐑟.',
      ),
      (
        'I met John in New York last Friday.',
        '𐑲 𐑥𐑧𐑑 ·𐑡𐑪𐑯 𐑦𐑯 ·𐑯𐑿 ·𐑘𐑹𐑒 𐑤𐑨𐑕𐑑 ·𐑓𐑮𐑲𐑛𐑱.',
      ),
      (
        '1st 3.14 \$5.50 1,000',
        '𐑓𐑻𐑕𐑑 𐑔𐑮𐑰 𐑐𐑶𐑯𐑑 𐑢𐑳𐑯 𐑓𐑹 𐑓𐑲𐑝 𐑛𐑪𐑤𐑼𐑟 𐑯 𐑓𐑦𐑓𐑑𐑦 𐑕𐑧𐑯𐑑𐑕 𐑢𐑳𐑯 𐑔𐑬𐑟𐑩𐑯𐑛',
      ),
      ('RP and ATM', '·𐑸𐑐𐑰 𐑯 ·𐑱𐑑𐑦𐑧𐑥'),
      ('café', '𐑒𐑨𐑓𐑱'),
      ('well-known', '𐑢𐑧𐑤-𐑯𐑴𐑯'),
      ('U.S. policy', '𐑿.𐑧𐑕. 𐑐𐑪𐑤𐑩𐑕𐑦'),
      ('the land of the free', '𐑞 𐑤𐑨𐑯𐑛 𐑝 𐑞 𐑓𐑮𐑰'),
      ('book hot very hurry', '𐑚𐑫𐑒 𐑣𐑪𐑑 𐑝𐑧𐑮𐑦 𐑣𐑳𐑮𐑦'),
    ];

    for (final (input, expected) in vectors) {
      test('"$input" -> "$expected"', () {
        final r = ShavianConverter.textToShavian(input);
        expect(r.shavian, expected);
        expect(r.segments.map((s) => s.text).join(), r.shavian);
      });
    }

    test('ReadLex is the default standard; legacy codes normalise', () {
      const w = 'Hello, world!';
      final def = ShavianConverter.textToShavian(w).shavian;
      expect(ShavianConverter.normalizeStandard(null), 'readlex');
      expect(ShavianConverter.normalizeStandard('readlex'), 'readlex');
      expect(ShavianConverter.normalizeStandard('uk'), 'readlex');
      expect(ShavianConverter.textToShavian(w, mode: 'readlex').shavian, def);
      expect(ShavianConverter.textToShavian(w, mode: 'uk').shavian, def);
      expect(ShavianConverter.normalizeStandard('ga'), 'ga');
      expect(ShavianConverter.normalizeStandard('us'), 'ga');
    });
  });

  group('Shavian v1.0.0 General American standard vectors', () {
    // Words that are spelled the same in both standards.
    for (final (word, want) in const [
      ('car', '𐑒𐑸'),
      ('north', '𐑯𐑹𐑔'),
      ('air', '𐑺'),
      ('here', '𐑣𐑽'),
      ('hot', '𐑣𐑪𐑑'),
      ('not', '𐑯𐑪𐑑'),
      ('father', '𐑓𐑭𐑞𐑼'),
      ('bird', '𐑚𐑻𐑛'),
      ('happy', '𐑣𐑨𐑐𐑦'),
      ('about', '𐑩𐑚𐑬𐑑'),
      ('idea', '𐑲𐑛𐑾'),
      ('was', '𐑢𐑪𐑟'),
      ('sure', '𐑖𐑫𐑼'),
      ('company', '𐑒𐑳𐑥𐑐𐑩𐑯𐑦'),
      ('an', '𐑩𐑯'),
      ('water', '𐑢𐑷𐑑𐑼'),
      ('colour', '𐑒𐑳𐑤𐑼'),
    ]) {
      test('$word -> $want in both standards', () {
        expect(
          ShavianConverter.textToShavian(word, mode: 'readlex').shavian,
          want,
          reason: '$word ReadLex',
        );
        expect(
          ShavianConverter.textToShavian(word, mode: 'ga').shavian,
          want,
          reason: '$word General American',
        );
      });
    }

    // Words whose spellings genuinely differ between the two standards.
    for (final (word, readlex, american) in const [
      ('new', '𐑯𐑿', '𐑯𐑵'),
      ('schedule', '𐑖𐑧𐑡𐑵𐑤', '𐑕𐑒𐑧𐑡𐑫𐑤'),
      ('tomato', '𐑑𐑩𐑥𐑭𐑑𐑴', '𐑑𐑩𐑥𐑱𐑑𐑴'),
      ('been', '𐑚𐑰𐑯', '𐑚𐑦𐑯'),
      ('yeah', '𐑘𐑧𐑩', '𐑘𐑨'),
    ]) {
      test('$word differs: ReadLex $readlex / GA $american', () {
        expect(
          ShavianConverter.textToShavian(word, mode: 'readlex').shavian,
          readlex,
          reason: '$word ReadLex',
        );
        expect(
          ShavianConverter.textToShavian(word, mode: 'ga').shavian,
          american,
          reason: '$word General American',
        );
      });
    }

    test('hello: ReadLex 𐑣𐑧𐑤𐑴 vs GA 𐑣𐑩𐑤𐑴', () {
      expect(
        ShavianConverter.textToShavian('Hello, world!', mode: 'readlex').shavian,
        '𐑣𐑧𐑤𐑴, 𐑢𐑻𐑤𐑛!',
      );
      expect(
        ShavianConverter.textToShavian('Hello, world!', mode: 'ga').shavian,
        '𐑣𐑩𐑤𐑴, 𐑢𐑻𐑤𐑛!',
      );
    });

    test('r-coloured ligatures and LOT vowel are fixed in GA', () {
      final car = ShavianConverter.textToShavian('car', mode: 'ga').shavian;
      expect(car, '𐑒𐑸');
      expect(car.contains('𐑮'), isFalse);
      final hot = ShavianConverter.textToShavian('hot', mode: 'ga').shavian;
      expect(hot, '𐑣𐑪𐑑');
      expect(hot.contains('𐑭'), isFalse);
    });
  });

  group('Shavian v1.0.0 abbreviations, initialisms and fallbacks', () {
    test('five word signs are on by default; and is 𐑯 (not 𐑟)', () {
      for (final mode in const ['readlex', 'ga']) {
        expect(
          ShavianConverter.textToShavian(
            'the and of to for',
            mode: mode,
          ).shavian,
          '𐑞 𐑯 𐑝 𐑑 𐑓',
          reason: mode,
        );
        expect(
          ShavianConverter.textToShavian(
            'the land of the free',
            mode: mode,
          ).shavian,
          '𐑞 𐑤𐑨𐑯𐑛 𐑝 𐑞 𐑓𐑮𐑰',
          reason: mode,
        );
      }
      final andSign = ShavianConverter.textToShavian('and').shavian;
      expect(andSign, '\u{1046F}'); // Nun
      expect(andSign, isNot('\u{1045F}')); // old wrong Zoo sign
    });

    test('abbrev:false spells words out in full', () {
      const full = <String, String>{
        'the': '𐑞𐑩',
        'and': '𐑩𐑯𐑛',
        'of': '𐑳𐑝',
        'to': '𐑑𐑵',
        'for': '𐑓𐑹',
      };
      for (final mode in const ['readlex', 'ga']) {
        full.forEach((word, expected) {
          expect(
            ShavianConverter.textToShavian(
              word,
              mode: mode,
              abbrev: false,
            ).shavian,
            expected,
            reason: '$mode $word',
          );
        });
      }
    });

    test('z letter name: ReadLex zed, General American zee', () {
      expect(
        ShavianConverter.textToShavian(
          'Z',
          mode: 'readlex',
          namerDot: false,
        ).shavian,
        '𐑟𐑧𐑛',
      );
      expect(
        ShavianConverter.textToShavian('Z', mode: 'ga', namerDot: false).shavian,
        '𐑟𐑰',
      );
      expect(
        ShavianConverter.textToShavian(
          'ZZZ',
          mode: 'readlex',
          namerDot: false,
        ).shavian,
        '𐑟𐑧𐑛𐑟𐑧𐑛𐑟𐑧𐑛',
      );
      expect(
        ShavianConverter.textToShavian(
          'ZZZ',
          mode: 'ga',
          namerDot: false,
        ).shavian,
        '𐑟𐑰𐑟𐑦𐑟𐑰',
      );
    });

    test('words missing from ReadLex fall back to CMUdict in GA spelling', () {
      // "podcasting" exists in CMUdict but not in ReadLex.
      final rl = ShavianConverter.textToShavian(
        'podcasting',
        mode: 'readlex',
        namerDot: false,
      );
      final ga = ShavianConverter.textToShavian(
        'podcasting',
        mode: 'ga',
        namerDot: false,
      );
      expect(rl.shavian, '𐑐𐑷𐑛𐑒𐑨𐑕𐑑𐑦𐑙');
      expect(rl.shavian, ga.shavian);
    });

    test('OOV words still use the LTS fallback in both standards', () {
      for (final mode in const ['readlex', 'ga']) {
        final r = ShavianConverter.textToShavian(
          'Zorblax',
          mode: mode,
          namerDot: false,
        );
        expect(r.unknown, ['zorblax']);
        expect(r.shavian, isNotEmpty);
        expect(
          r.shavian.runes.every((c) => c >= 0x10450 && c <= 0x1047F),
          isTrue,
        );
      }
    });
  });

  group('Shavian v1.0.0 convertUiText', () {
    test('preserves placeholders, URLs, and emails', () {
      final out = ShavianConverter.convertUiText(
        'Hello {0}, visit https://example.com/path or mail dev@example.com',
      );
      expect(out, contains('{0}'));
      expect(out, contains('https://example.com/path'));
      expect(out, contains('dev@example.com'));
      expect(containsShavianScript(out), isTrue);
    });

    test('uses ShavianConverter.standard and honours explicit standard', () {
      ShavianConverter.standard = 'readlex';
      expect(ShavianConverter.convertUiText('new'), '𐑯𐑿');
      expect(ShavianConverter.convertUiText('new', standard: 'ga'), '𐑯𐑵');
      ShavianConverter.standard = 'ga';
      expect(ShavianConverter.convertUiText('new'), '𐑯𐑵');
      expect(ShavianConverter.convertUiText('new', standard: 'readlex'), '𐑯𐑿');
    });
  });

  group('Outdated pack rejection', () {
    test('payload without ReadLex data (v0.2.0 pack) is rejected', () {
      final oldPayload = jsonEncode(<String, dynamic>{
        'version': 1,
        'id': 'en_to_shaw',
        'tables': <String, dynamic>{},
        'lts': <String, dynamic>{'rules': <dynamic>[]},
        'data': <String, dynamic>{},
      });
      final gz = gzip.encode(utf8.encode(oldPayload));
      expect(
        () => ShavianConverter.loadFromGzipBytes(Uint8List.fromList(gz)),
        throwsFormatException,
      );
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
