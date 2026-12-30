import 'dart:io';

import 'package:PiliPlus/services/ui_translate/mongolian_converter/mongolian_converter.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_ui_translations.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_converter.dart';
import 'package:PiliPlus/services/ui_translate/transliterator_pack_manager.dart';
import 'package:PiliPlus/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late HttpServer server;
  late List<int> ueyBytes;
  late List<int> mongBytes;
  late List<int> shawBytes;
  var serveBadOnFirst = false;
  var ueyRequests = 0;

  setUpAll(() async {
    ueyBytes = File(
      'packs/transliterators/v1/uey_to_uly_pack.json.gz',
    ).readAsBytesSync();
    mongBytes = File(
      'packs/transliterators/v1/mn_mong_pack.zip',
    ).readAsBytesSync();
    shawBytes = File(
      'packs/transliterators/v1/en_shaw_pack.zip',
    ).readAsBytesSync();

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final path = req.uri.path;
      if (path.endsWith('/bad/uey_to_uly_pack.json.gz')) {
        ueyRequests++;
        req.response.statusCode = HttpStatus.ok;
        req.response.add(serveBadOnFirst ? <int>[1, 2, 3, 4] : ueyBytes);
      } else if (path.endsWith('/good/uey_to_uly_pack.json.gz')) {
        ueyRequests++;
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentLength = ueyBytes.length;
        req.response.add(ueyBytes);
      } else if (path.endsWith('/good/mn_mong_pack.zip')) {
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentLength = mongBytes.length;
        req.response.add(mongBytes);
      } else if (path.endsWith('/good/en_shaw_pack.zip')) {
        req.response.statusCode = HttpStatus.ok;
        req.response.headers.contentLength = shawBytes.length;
        req.response.add(shawBytes);
      } else {
        req.response.statusCode = HttpStatus.notFound;
      }
      await req.response.close();
    });
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pilibabel-pack-test-');
    UyghurUeyToUlyConverter.unload();
    MongolianConverter.unload();
    serveBadOnFirst = false;
    ueyRequests = 0;
  });

  tearDown(() async {
    TransliteratorPackManager.resetTestOverrides();
    UyghurUeyToUlyConverter.unload();
    MongolianConverter.unload();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  test('downloads Uyghur pack with mirror fallback on bad SHA-256 and enforces delete guard', () async {
    serveBadOnFirst = true;
    final base = 'http://${server.address.host}:${server.port}';
    TransliteratorPackManager.overrideForTest(
      rootDir: tempDir.path,
      mirrorTemplates: [
        '$base/bad/{file}',
        '$base/good/{file}',
      ],
    );

    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.ueyToUly),
      isFalse,
    );

    final progressEvents = <double>[];
    await TransliteratorPackManager.downloadPack(
      TransliteratorPackId.ueyToUly,
      onProgress: progressEvents.add,
    );

    expect(ueyRequests, 2);
    expect(progressEvents.last, 1.0);
    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.ueyToUly),
      isTrue,
    );
    expect(UyghurUeyToUlyConverter.isLoaded, isTrue);
    expect(UyghurUeyToUlyConverter.convert('ئۇيغۇر'), 'uyghur');

    // Cannot delete while ug-Latn is active.
    final refused = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.ueyToUly,
      activeLanguageCode: 'ug-Latn',
    );
    expect(refused, isFalse);
    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.ueyToUly),
      isTrue,
    );

    // Can delete after switching to another language.
    final deleted = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.ueyToUly,
      activeLanguageCode: 'zh-CN',
    );
    expect(deleted, isTrue);
    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.ueyToUly),
      isFalse,
    );
    expect(UyghurUeyToUlyConverter.isLoaded, isFalse);
    expect(UyghurUeyToUlyConverter.convert('سالام'), 'سالام');
  });

  test('downloads Mongolian zip pack, registers font dynamically, and unloads cleanly on delete', () async {
    String? registeredFamily;
    int registeredFontBytes = 0;
    final base = 'http://${server.address.host}:${server.port}';

    TransliteratorPackManager.overrideForTest(
      rootDir: tempDir.path,
      mirrorTemplates: ['$base/good/{file}'],
      fontRegistrar: (family, bytes) async {
        registeredFamily = family;
        registeredFontBytes = bytes.length;
      },
    );

    expect(mongolianUiTranslation('首页'), isNull);

    await TransliteratorPackManager.downloadPack(
      TransliteratorPackId.cyrlToMong,
    );

    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.cyrlToMong),
      isTrue,
    );
    expect(MongolianConverter.isLoaded, isTrue);
    expect(registeredFamily, 'Noto Sans Mongolian');
    expect(registeredFontBytes, 335932);
    expect(mongolianUiTranslation('首页'), isNotNull);

    final refused = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.cyrlToMong,
      activeLanguageCode: 'mn-Mong',
    );
    expect(refused, isFalse);

    final deleted = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.cyrlToMong,
      activeLanguageCode: 'en',
    );
    expect(deleted, isTrue);
    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.cyrlToMong),
      isFalse,
    );
    expect(MongolianConverter.isLoaded, isFalse);
    expect(mongolianUiTranslation('首页'), isNull);
  });

  test('downloads Shavian zip pack, registers font dynamically, and unloads cleanly on delete', () async {
    String? registeredFamily;
    int registeredFontBytes = 0;
    final base = 'http://${server.address.host}:${server.port}';

    TransliteratorPackManager.overrideForTest(
      rootDir: tempDir.path,
      mirrorTemplates: ['$base/good/{file}'],
      fontRegistrar: (family, bytes) async {
        registeredFamily = family;
        registeredFontBytes = bytes.length;
      },
    );

    expect(ShavianConverter.isLoaded, isFalse);

    await TransliteratorPackManager.downloadPack(
      TransliteratorPackId.enToShaw,
    );

    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.enToShaw),
      isTrue,
    );
    expect(ShavianConverter.isLoaded, isTrue);
    expect(registeredFamily, 'Noto Sans Shavian');
    expect(registeredFontBytes, 12484);
    expect(ShavianConverter.textToShavian('cat').shavian, '𐑒𐑨𐑑');

    final refused = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.enToShaw,
      activeLanguageCode: 'en-Shaw',
    );
    expect(refused, isFalse);

    final deleted = await TransliteratorPackManager.deletePack(
      TransliteratorPackId.enToShaw,
      activeLanguageCode: 'en',
    );
    expect(deleted, isTrue);
    expect(
      TransliteratorPackManager.isInstalled(TransliteratorPackId.enToShaw),
      isFalse,
    );
    expect(ShavianConverter.isLoaded, isFalse);
    expect(ShavianConverter.textToShavian('cat').shavian, 'cat');
  });
}
