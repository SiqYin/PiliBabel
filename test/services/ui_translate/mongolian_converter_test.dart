import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_converter/mongolian_converter.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_ui_translations.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    final zipBytes = File(
      'packs/transliterators/v1/mn_mong_pack.zip',
    ).readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final entry = archive.findFile('cyrl_to_mong_lexicon.json.gz')!;
    MongolianConverter.loadFromGzipBytes(
      Uint8List.fromList(entry.content as List<int>),
    );
  });

  group('MongolianConverter (Cyrillic -> Traditional Mongolian)', () {
    test('loads compressed lexicon asset cleanly', () {
      expect(MongolianConverter.isLoaded, isTrue);
    });

    test('matches gege-converter golden oracle outputs', () {
      const golden = <(String, String)>[
        ('Монгол бичиг', 'ᠮᠣᠩᠭᠤᠯ ᠪᠢᠴᠢᠭ'),
        ('Нүүр хуудас', 'ᠨᠢᠭᠤᠷ ᠬᠠᠭᠤᠳᠠᠰᠤ'),
        ('Түүхэн тэмдэглэл', 'ᠲᠡᠦᠬᠡ ᠲᠡᠮᠳᠡᠭᠯᠡᠯ'),
        ('Ачаалж байна, түр хүлээгээрэй', 'ᠠᠴᠢᠶᠠᠯᠠᠵᠤ ᠪᠠᠢᠨ᠎ᠠ, ᠲᠦᠷ ᠬᠦᠯᠡᠭᠡᠷᠡᠢ'),
        (
          'Нэвтэрч ороогүй үед үзсэн тэмдэглэлүүдийг локал хадгалалтад хадгална.',
          'ᠨᠡᠪᠲᠡᠷᠴᠢ ᠣᠷᠤᠭ᠎ᠠ ᠦᠭᠡᠢ ᠦᠶ᠎ᠡ᠎ᠳᠦ ᠦᠵᠡᠭᠰᠡᠨ ᠲᠡᠮᠳᠡᠭᠯᠡᠯ᠎ᠦᠳ᠎ᠢ ᠯᠣᠬᠠᠯ ᠬᠠᠳᠠᠭᠠᠯᠠᠯᠲᠠ᠎ᠳᠤ ᠬᠠᠳᠠᠭᠠᠯᠠᠨ᠎ᠠ.',
        ),
        ('хотод', 'ᠬᠣᠲᠠ᠎ᠳᠤ'),
        ('хар', 'ᠬᠠᠷ᠎ᠠ'),
        ('нүдний', 'ᠨᠢᠳᠦᠨ᠎ᠦ'),
        ('хэлэнд', 'ᠬᠡᠯᠡ᠎ᠳᠦ'),
        ('далайгаар', 'ᠳᠠᠯᠠᠢ᠎ᠪᠠᠷ'),
        ('хэмжээнд', 'ᠬᠡᠮᠵᠢᠶᠡᠨ᠎ᠳᠦ'),
        ('сургуулийн', 'ᠰᠤᠷᠭᠠᠭᠤᠯᠢ᠎ᠶᠢᠨ'),
        ('хоолойн', 'ᠬᠣᠭᠤᠯᠠᠢ᠎ᠶᠢᠨ'),
        ('мэдэхгүй', 'ᠮᠡᠳᠡᠬᠦ ᠦᠭᠡᠢ'),
        ('монголруу', 'ᠮᠣᠩᠭᠤᠯ ᠤᠷᠤᠭᠤ'),
        ('гэрлүү', 'ᠭᠡᠷ ᠤᠷᠤᠭᠤ'),
        ('нуурлуу', 'ᠨᠠᠭᠤᠷ ᠤᠷᠤᠭᠤ'),
        ('бодож ч чадахгүй', 'ᠪᠣᠳᠤᠵᠤ᠎ᠴᠤ ᠴᠠᠳᠠᠬᠤ ᠦᠭᠡᠢ'),
        ('багш нар', 'ᠪᠠᠭᠰᠢ᠎ᠨᠠᠷ'),
        ('Бат нар ирлээ', 'ᠪᠠᠲᠤ᠎ᠨᠠᠷ ᠢᠷᠡᠯ᠎ᠡ'),
        ('ажил аа', 'ᠠᠵᠢᠯ ᠠ'),
        ('ажлаас', 'ᠠᠵᠢᠯ᠎ᠠᠴᠠ'),
        ('боллоо', 'ᠪᠣᠯᠤᠯ᠎ᠠ'),
        ('нэгдүгээр', 'ᠨᠢᠭᠡᠳᠦᠭᠡᠷ'),
        ('гуравдугаарт', 'ᠭᠤᠷᠪᠠᠳᠤᠭᠠᠷ᠎ᠲᠤ'),
        ('ахтай', 'ᠠᠬᠠᠲᠠᠢ'),
        ('хэлнэ', 'ᠬᠡᠯᠡᠨ᠎ᠡ'),
        ('бичсэн', 'ᠪᠢᠴᠢᠭᠰᠡᠨ'),
        (
          'Сайн байна уу? Version 3.10.17 {0}!',
          'ᠰᠠᠢᠨ ᠪᠠᠢᠨ᠎ᠠ ᠤᠤ? Version 3.10.17 {0}!',
        ),
        (
          'Видеоны тайлбар: 2026 оны шинэ мэдээ.',
          'ᠸᠢᠳᠡᠤᠨᠢ ᠲᠠᠢᠯᠪᠤᠷᠢ: 2026 ᠣᠨ᠎ᠤ ᠰᠢᠨ᠎ᠡ ᠮᠡᠳᠡᠭᠡ.',
        ),
      ];

      for (final (cyrl, expected) in golden) {
        final actual = MongolianConverter.convert(cyrl);
        expect(actual, expected, reason: 'Mismatch for "$cyrl"');
        expect(containsCyrillic(actual), isFalse);
      }
    });

    test('leaves zero Cyrillic characters across full Mongolian alphabet & edge cases', () {
      const alphabet = 'абвгдеёжзийклмнопрстуүфхцчшщъыьэюяө';
      final converted = MongolianConverter.convert(alphabet);
      expect(containsCyrillic(converted), isFalse);
      expect(containsMongolianScript(converted), isTrue);

      for (final ch in alphabet.split('')) {
        final upper = MongolianConverter.convert(ch.toUpperCase());
        final lower = MongolianConverter.convert(ch);
        expect(containsCyrillic(upper), isFalse, reason: 'Leftover Cyrillic for $ch');
        expect(containsCyrillic(lower), isFalse, reason: 'Leftover Cyrillic for $ch');
      }

      // Mixed existing Traditional Mongolian + leaked Cyrillic + placeholder
      const mixed = 'ᠮᠣᠩᠭᠣᠯ видео {0}';
      final fixed = MongolianConverter.convert(mixed);
      expect(containsCyrillic(fixed), isFalse);
      expect(fixed.startsWith('ᠮᠣᠩᠭᠣᠯ '), isTrue);
      expect(fixed.endsWith(' {0}'), isTrue);
    });

    test('offline UI dictionary has valid pure Traditional Mongolian entries', () {
      expect(mongolianUiTranslations.length, greaterThanOrEqualTo(80));
      expect(UiTranslateService.txOffline('首页', 'mn-Mong'), isNotNull);
      for (final entry in mongolianUiTranslations.entries) {
        expect(containsMongolianScript(entry.value), isTrue, reason: entry.key);
        expect(containsCyrillic(entry.value), isFalse, reason: entry.key);
        expect(containsHan(entry.value), isFalse, reason: entry.key);
      }
    });
  });
}
