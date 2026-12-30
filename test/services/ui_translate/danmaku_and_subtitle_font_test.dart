import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:PiliPlus/models/common/danmaku/danmaku_font_sync_mode.dart';
import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/plugin/pl_player/utils/danmaku_options.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:canvas_danmaku/utils/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

Set<int> _readTtfCodePoints(Uint8List bytes) {
  final bd = ByteData.sublistView(bytes);
  final numTables = bd.getUint16(4);
  int? cmapOffset;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + i * 16;
    final tag = String.fromCharCodes(bytes.sublist(rec, rec + 4));
    if (tag == 'cmap') {
      cmapOffset = bd.getUint32(rec + 8);
      break;
    }
  }
  if (cmapOffset == null) throw StateError('No cmap table');
  final numSub = bd.getUint16(cmapOffset + 2);
  int? bestSubOffset;
  var bestPriority = -1;
  for (var i = 0; i < numSub; i++) {
    final rec = cmapOffset + 4 + i * 8;
    final platform = bd.getUint16(rec);
    final encoding = bd.getUint16(rec + 2);
    final subOffset = cmapOffset + bd.getUint32(rec + 4);
    final prio = (platform == 3 && encoding == 10)
        ? 3
        : (platform == 0 && encoding >= 3)
            ? 2
            : (platform == 3 && encoding == 1)
                ? 1
                : 0;
    if (prio > bestPriority) {
      bestPriority = prio;
      bestSubOffset = subOffset;
    }
  }
  final out = <int>{};
  final fmt = bd.getUint16(bestSubOffset!);
  if (fmt == 4) {
    final segCount = bd.getUint16(bestSubOffset + 6) ~/ 2;
    final endOff = bestSubOffset + 14;
    final startOff = endOff + segCount * 2 + 2;
    final deltaOff = startOff + segCount * 2;
    final rangeOff = deltaOff + segCount * 2;
    for (var s = 0; s < segCount; s++) {
      final endCode = bd.getUint16(endOff + s * 2);
      final startCode = bd.getUint16(startOff + s * 2);
      final idDelta = bd.getInt16(deltaOff + s * 2);
      final idRangeOffset = bd.getUint16(rangeOff + s * 2);
      if (startCode == 0xFFFF && endCode == 0xFFFF) break;
      for (var c = startCode; c <= endCode; c++) {
        int glyphId;
        if (idRangeOffset == 0) {
          glyphId = (c + idDelta) & 0xFFFF;
        } else {
          final ptr = rangeOff + s * 2 + idRangeOffset + (c - startCode) * 2;
          glyphId = bd.getUint16(ptr);
          if (glyphId != 0) glyphId = (glyphId + idDelta) & 0xFFFF;
        }
        if (glyphId != 0) out.add(c);
      }
    }
  } else if (fmt == 12) {
    final nGroups = bd.getUint32(bestSubOffset + 12);
    for (var g = 0; g < nGroups; g++) {
      final base = bestSubOffset + 16 + g * 12;
      final startChar = bd.getUint32(base);
      final endChar = bd.getUint32(base + 4);
      for (var c = startChar; c <= endChar; c++) {
        out.add(c);
      }
    }
  }
  return out;
}

Future<void> _loadFontFile(String family, String path) async {
  final loader = FontLoader(family);
  final bytes = await File(path).readAsBytes();
  loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Uint8List mongolianFontBytes;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pilibabel-font-test-');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting');
    await _loadFontFile(AppFont.bundledFamily, 'assets/fonts/LXGWWenKai-Regular.ttf');
    final zipBytes = File(
      'packs/transliterators/v1/mn_mong_pack.zip',
    ).readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(zipBytes);
    mongolianFontBytes = Uint8List.fromList(
      archive.findFile('NotoSansMongolian-Regular.ttf')!.content as List<int>,
    );
    final loader = FontLoader(AppFont.bundledMongolianFamily)
      ..addFont(Future<ByteData>.value(ByteData.sublistView(mongolianFontBytes)));
    await loader.load();
  });

  tearDown(() async {
    await GStorage.setting.clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('弹幕与全应用字体回归校验', () {
    test('NotoSansMongolian 仅包含蒙文相关码位，不含 ASCII/拉丁/CJK 标点，且未预装进 pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('NotoSansMongolian-Regular.ttf'), isFalse);
      expect(pubspec.contains('cyrl_to_mong_lexicon.json.gz'), isFalse);
      final cps = _readTtfCodePoints(mongolianFontBytes);
      expect(cps, contains(0x1820));
      expect(cps, contains(0x180E));
      expect(cps, contains(0x202F));
      for (var c = 0x20; c <= 0x7E; c++) {
        expect(cps.contains(c), isFalse, reason: 'Unexpected ASCII U+${c.toRadixString(16)}');
      }
      for (final c in <int>[0x3001, 0x3002, 0xFF01, 0xFF0C, 0xFF1A, 0xFF1F]) {
        expect(cps.contains(c), isFalse, reason: 'Unexpected CJK punct U+${c.toRadixString(16)}');
      }
    });

    test('DanmakuOptions 默认继承内置霞鹜文楷，并响应自定义与显式系统默认', () {
      expect(Pref.enableCustomDanmakuFont, isTrue);
      expect(Pref.danmakuFontSyncMode, DanmakuFontSyncMode.global);
      expect(DanmakuOptions.get(notFullscreen: true).fontFamily, AppFont.bundledFamily);

      GStorage.setting.put(SettingBoxKey.appFont, 'CustomSerif');
      expect(DanmakuOptions.get(notFullscreen: true).fontFamily, 'CustomSerif');

      GStorage.setting.put(SettingBoxKey.enableCustomDanmakuFont, false);
      GStorage.setting.put(
        SettingBoxKey.danmakuFontSyncMode,
        DanmakuFontSyncMode.system.index,
      );
      expect(DanmakuOptions.get(notFullscreen: true).fontFamily, isNull);
    });

    test('DmUtils 对非蒙文弹幕彻底忽略 fontFamilyFallback 且渲染像素零差异', () async {
      final content = DanmakuContentItem<void>('前方高能反应 666！');
      final pLxgwNoFb = DmUtils.generateParagraph(
        content: content,
        fontSize: 15,
        fontWeight: 4,
        fontFamily: AppFont.bundledFamily,
        fontFamilyFallback: null,
      );
      final pLxgwWithFb = DmUtils.generateParagraph(
        content: content,
        fontSize: 15,
        fontWeight: 4,
        fontFamily: AppFont.bundledFamily,
        fontFamilyFallback: AppFont.bundledFontFallback,
      );
      final pNullNoFb = DmUtils.generateParagraph(
        content: content,
        fontSize: 15,
        fontWeight: 4,
        fontFamily: null,
        fontFamilyFallback: null,
      );
      final pNullWithFb = DmUtils.generateParagraph(
        content: content,
        fontSize: 15,
        fontWeight: 4,
        fontFamily: null,
        fontFamilyFallback: AppFont.bundledFontFallback,
      );

      expect(pLxgwWithFb.maxIntrinsicWidth, pLxgwNoFb.maxIntrinsicWidth);
      expect(pLxgwWithFb.height, pLxgwNoFb.height);
      expect(pNullWithFb.maxIntrinsicWidth, pNullNoFb.maxIntrinsicWidth);
      expect(pNullWithFb.height, pNullNoFb.height);

      Future<Uint8List> raster(ui.Paragraph p) async {
        final rec = ui.PictureRecorder();
        final c = ui.Canvas(rec);
        c.drawParagraph(p, Offset.zero);
        final pic = rec.endRecording();
        final img = await pic.toImage(250, 40);
        final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
        pic.dispose();
        img.dispose();
        return bd!.buffer.asUint8List();
      }

      expect(await raster(pLxgwWithFb), orderedEquals(await raster(pLxgwNoFb)));
      expect(await raster(pNullWithFb), orderedEquals(await raster(pNullNoFb)));

      final pMong = DmUtils.generateParagraph(
        content: DanmakuContentItem<void>('ᠮᠣᠩᠭᠣᠯ ᠪᠢᠴᠢᠭ'),
        fontSize: 15,
        fontWeight: 4,
        fontFamily: AppFont.bundledFamily,
        fontFamilyFallback: AppFont.bundledFontFallback,
      );
      expect(pMong.maxIntrinsicWidth, greaterThan(0));
    });

    test('ThemeUtils 在默认/自定义字体挂回退字体，在系统默认+非蒙文不挂回退', () {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.blue);

      final tBundled = ThemeUtils.getThemeData(
        colorScheme: scheme,
        isDynamic: false,
      );
      expect(tBundled.textTheme.bodyMedium?.fontFamily, AppFont.bundledFamily);
      expect(
        tBundled.textTheme.bodyMedium?.fontFamilyFallback,
        AppFont.bundledFontFallback,
      );

      GStorage.setting.put(SettingBoxKey.appFont, AppFont.systemSentinel);
      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'zh-CN');
      final tSystem = ThemeUtils.getThemeData(
        colorScheme: scheme,
        isDynamic: false,
      );
      expect(tSystem.textTheme.bodyMedium?.fontFamilyFallback, isNull);

      GStorage.setting.put(SettingBoxKey.uiTranslateLang, 'mn-Mong');
      final tSystemMong = ThemeUtils.getThemeData(
        colorScheme: scheme,
        isDynamic: false,
      );
      expect(
        tSystemMong.textTheme.bodyMedium?.fontFamilyFallback,
        AppFont.bundledFontFallback,
      );
    });
  });
}
