import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/services/ui_translate/mongolian_converter/lexicon_store.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_converter.dart';
import 'package:PiliPlus/services/ui_translate/uyghur_converter/uyghur_uey_to_uly_converter.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show FontLoader;
import 'package:get/get.dart';
import 'package:path/path.dart' as p;

/// 按需下载的离线转写器数据包标识。
enum TransliteratorPackId {
  ueyToUly(
    dirName: 'uey_to_uly',
    fileName: 'uey_to_uly_pack.json.gz',
    languageCode: 'ug-Latn',
    expectedBytes: 1630,
    expectedSha256:
        'b0f5786a5429d46220fb8d0c52ca4fd9a413e1aa67223401b5911e2a4ff25ac2',
    title: '传统维文 → 拉丁维文转写器',
  ),
  cyrlToMong(
    dirName: 'cyrl_to_mong',
    fileName: 'mn_mong_pack.zip',
    languageCode: 'mn-Mong',
    expectedBytes: 469114,
    expectedSha256:
        'be4a5036610e44464b3145559711e2dc2e7db796088c9578ad6aeb0d33caa77c',
    title: '西里尔蒙文 → 传统蒙文转写器',
  ),
  enToShaw(
    dirName: 'en_to_shaw',
    fileName: 'en_shaw_pack.zip',
    languageCode: 'en-Shaw',
    expectedBytes: 1705239,
    expectedSha256:
        '2bfe0bbc05958e6724639867865c32612df2e0eb4cc838ce31f4e97ec85ed86a',
    title: '英文 → 肖伯纳字母转写器',
  );

  const TransliteratorPackId({
    required this.dirName,
    required this.fileName,
    required this.languageCode,
    required this.expectedBytes,
    required this.expectedSha256,
    required this.title,
  });

  final String dirName;
  final String fileName;
  final String languageCode;
  final int expectedBytes;
  final String expectedSha256;
  final String title;
}

typedef TransliteratorFontRegistrar =
    Future<void> Function(String family, Uint8List ttfBytes);

/// 离线转写器按需下载、校验、动态加载与删除管理器。
///
/// 设计原则：
/// - 安装包内不预装转写映射表、蒙文词典或 `Noto Sans Mongolian` 字体；
/// - 全部数据包存放在 `<appSupportDir>/transliterators/<dirName>/`；
/// - 下载走多源镜像回退 + SHA-256 校验 + `.tmp` 原子落盘；
/// - 删除时仅按显式已知文件路径逐个删除，绝不做递归目录清空；
/// - 当前应用语言正使用某转写器时拒绝删除，切换至其他语言后方可删除。
abstract final class TransliteratorPackManager {
  static const String _packVersion = 'v1';

  static const List<String> _mongolianExtractFiles = <String>[
    'cyrl_to_mong_lexicon.json.gz',
    'NotoSansMongolian-Regular.ttf',
    'GEGE-LICENSE.txt',
    'NotoSansMongolian-OFL.txt',
  ];

  static const List<String> _shavianExtractFiles = <String>[
    'shavian_pack.json.gz',
    'NotoSansShavian-Regular.ttf',
    'LICENSE.txt',
    'THIRD_PARTY_NOTICES.md',
    'CMUdict-LICENSE.txt',
    'CC-BY-SA-4.0.txt',
    'OFL-1.1.txt',
    'ReadLex-LICENSE.txt',
  ];

  static const List<String> _defaultMirrorTemplates = <String>[
    'https://cdn.jsdelivr.net/gh/SiqYin/PiliBabel@main/packs/transliterators/$_packVersion/{file}',
    'https://fastly.jsdelivr.net/gh/SiqYin/PiliBabel@main/packs/transliterators/$_packVersion/{file}',
    'https://gh-proxy.com/https://raw.githubusercontent.com/SiqYin/PiliBabel/main/packs/transliterators/$_packVersion/{file}',
    'https://raw.githubusercontent.com/SiqYin/PiliBabel/main/packs/transliterators/$_packVersion/{file}',
  ];

  /// 每次下载/删除/加载状态变更时递增，供管理卡片响应式刷新。
  static final RxInt stateRevision = 0.obs;

  static bool _mongolianFontRegistered = false;
  static bool _shavianFontRegistered = false;
  static Future<bool>? _inflightUey;
  static Future<bool>? _inflightMong;
  static Future<bool>? _inflightShaw;

  static String? _testRootDir;
  static List<String>? _testMirrorTemplates;
  static TransliteratorFontRegistrar? _testFontRegistrar;

  @visibleForTesting
  static void overrideForTest({
    String? rootDir,
    List<String>? mirrorTemplates,
    TransliteratorFontRegistrar? fontRegistrar,
  }) {
    _testRootDir = rootDir;
    _testMirrorTemplates = mirrorTemplates;
    _testFontRegistrar = fontRegistrar;
    _mongolianFontRegistered = false;
    _shavianFontRegistered = false;
  }

  @visibleForTesting
  static void resetTestOverrides() {
    _testRootDir = null;
    _testMirrorTemplates = null;
    _testFontRegistrar = null;
    _mongolianFontRegistered = false;
    _shavianFontRegistered = false;
  }

  static TransliteratorPackId? packForLanguage(String langCode) =>
      switch (langCode) {
        'ug-Latn' => TransliteratorPackId.ueyToUly,
        'mn-Mong' => TransliteratorPackId.cyrlToMong,
        'en-Shaw' => TransliteratorPackId.enToShaw,
        _ => null,
      };

  static bool isMongolianFontRegistered() => _mongolianFontRegistered;

  static bool isShavianFontRegistered() => _shavianFontRegistered;

  static String _rootDir() {
    if (_testRootDir != null) return _testRootDir!;
    return p.join(appSupportDirPath, 'transliterators');
  }

  static String _packDir(TransliteratorPackId id) =>
      p.join(_rootDir(), id.dirName);

  static String _archiveFilePath(TransliteratorPackId id) =>
      p.join(_packDir(id), id.fileName);

  static String _mongLexiconPath() => p.join(
    _packDir(TransliteratorPackId.cyrlToMong),
    'cyrl_to_mong_lexicon.json.gz',
  );

  static String _mongFontPath() => p.join(
    _packDir(TransliteratorPackId.cyrlToMong),
    'NotoSansMongolian-Regular.ttf',
  );

  static String _shavianDataPath() => p.join(
    _packDir(TransliteratorPackId.enToShaw),
    'shavian_pack.json.gz',
  );

  static String _shavianFontPath() => p.join(
    _packDir(TransliteratorPackId.enToShaw),
    'NotoSansShavian-Regular.ttf',
  );

  static String _tmpFilePath(TransliteratorPackId id) =>
      p.join(_packDir(id), '${id.fileName}.tmp');

  static List<String> mirrorUrlsFor(TransliteratorPackId id) {
    final templates = _testMirrorTemplates ?? _defaultMirrorTemplates;
    return [for (final t in templates) t.replaceAll('{file}', id.fileName)];
  }

  static List<String> _knownFilesFor(TransliteratorPackId id) => switch (id) {
    TransliteratorPackId.ueyToUly => <String>[
      _archiveFilePath(id),
      _tmpFilePath(id),
    ],
    TransliteratorPackId.cyrlToMong => <String>[
      _archiveFilePath(id),
      _tmpFilePath(id),
      for (final name in _mongolianExtractFiles) p.join(_packDir(id), name),
    ],
    TransliteratorPackId.enToShaw => <String>[
      _archiveFilePath(id),
      _tmpFilePath(id),
      for (final name in _shavianExtractFiles) p.join(_packDir(id), name),
    ],
  };

  /// 检查数据包是否完整安装到本地磁盘（未损坏）。
  static bool isInstalled(TransliteratorPackId id) {
    try {
      return switch (id) {
        TransliteratorPackId.ueyToUly =>
          File(_archiveFilePath(id)).existsSync() &&
              File(_archiveFilePath(id)).lengthSync() > 0,
        TransliteratorPackId.cyrlToMong =>
          File(_mongLexiconPath()).existsSync() &&
              File(_mongLexiconPath()).lengthSync() > 0 &&
              File(_mongFontPath()).existsSync() &&
              File(_mongFontPath()).lengthSync() > 0,
        TransliteratorPackId.enToShaw =>
          File(_shavianDataPath()).existsSync() &&
              File(_shavianDataPath()).lengthSync() > 0 &&
              File(_shavianFontPath()).existsSync() &&
              File(_shavianFontPath()).lengthSync() > 0,
      };
    } catch (_) {
      return false;
    }
  }

  /// 当前已安装文件在磁盘上占用的总字节数。
  static int installedBytes(TransliteratorPackId id) {
    var total = 0;
    for (final filePath in _knownFilesFor(id)) {
      if (filePath.endsWith('.tmp')) continue;
      try {
        final f = File(filePath);
        if (f.existsSync()) {
          total += f.lengthSync();
        }
      } catch (_) {}
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// 若当前目标语言已安装对应转写包，则在内存中加载（含动态注册蒙文字体）。
  static Future<bool> ensureLoadedIfInstalled(TransliteratorPackId id) {
    if (id == TransliteratorPackId.ueyToUly) {
      if (UyghurUeyToUlyConverter.isLoaded) return Future.value(true);
      return _inflightUey ??= _loadInstalled(id).whenComplete(() {
        _inflightUey = null;
      });
    }
    if (id == TransliteratorPackId.enToShaw) {
      if (ShavianConverter.isLoaded && _shavianFontRegistered) {
        return Future.value(true);
      }
      return _inflightShaw ??= _loadInstalled(id).whenComplete(() {
        _inflightShaw = null;
      });
    }
    if (MongolianLexiconStore.isLoaded && _mongolianFontRegistered) {
      return Future.value(true);
    }
    return _inflightMong ??= _loadInstalled(id).whenComplete(() {
      _inflightMong = null;
    });
  }

  static Future<bool> _loadInstalled(TransliteratorPackId id) async {
    if (!isInstalled(id)) return false;
    try {
      if (id == TransliteratorPackId.ueyToUly) {
        final bytes = await File(_archiveFilePath(id)).readAsBytes();
        UyghurUeyToUlyConverter.loadFromGzipBytes(bytes);
        stateRevision.value++;
        return true;
      } else if (id == TransliteratorPackId.enToShaw) {
        if (!ShavianConverter.isLoaded) {
          final dataBytes = await File(_shavianDataPath()).readAsBytes();
          ShavianConverter.loadFromGzipBytes(dataBytes);
        }
        if (!_shavianFontRegistered) {
          final fontBytes = await File(_shavianFontPath()).readAsBytes();
          await _registerShavianFont(fontBytes);
        }
        try {
          ShavianConverter.standard = ShavianConverter.normalizeStandard(
            Pref.uiTranslateShavianStandard,
          );
        } catch (_) {}
        stateRevision.value++;
        return true;
      } else {
        if (!MongolianLexiconStore.isLoaded) {
          final lexBytes = await File(_mongLexiconPath()).readAsBytes();
          MongolianLexiconStore.loadFromGzipBytes(lexBytes);
        }
        if (!_mongolianFontRegistered) {
          final fontBytes = await File(_mongFontPath()).readAsBytes();
          await _registerMongolianFont(fontBytes);
        }
        stateRevision.value++;
        return true;
      }
    } catch (_) {
      return false;
    }
  }

  static Future<void> _registerMongolianFont(Uint8List ttfBytes) async {
    if (_mongolianFontRegistered) return;
    if (_testFontRegistrar != null) {
      await _testFontRegistrar!(AppFont.bundledMongolianFamily, ttfBytes);
      _mongolianFontRegistered = true;
      return;
    }
    final loader = FontLoader(AppFont.bundledMongolianFamily)
      ..addFont(Future<ByteData>.value(ByteData.sublistView(ttfBytes)));
    await loader.load();
    _mongolianFontRegistered = true;
  }

  static Future<void> _registerShavianFont(Uint8List ttfBytes) async {
    if (_shavianFontRegistered) return;
    if (_testFontRegistrar != null) {
      await _testFontRegistrar!(AppFont.bundledShavianFamily, ttfBytes);
      _shavianFontRegistered = true;
      return;
    }
    final loader = FontLoader(AppFont.bundledShavianFamily)
      ..addFont(Future<ByteData>.value(ByteData.sublistView(ttfBytes)));
    await loader.load();
    _shavianFontRegistered = true;
  }

  /// 多源回退下载转写包，完成 SHA-256 校验、原子落盘（与解压）并加载到内存。
  static Future<void> downloadPack(
    TransliteratorPackId id, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
    Dio? dio,
  }) async {
    final ownsDio = dio == null;
    final client =
        dio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 30),
            responseType: ResponseType.bytes,
            followRedirects: true,
          ),
        );

    final dir = Directory(_packDir(id));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final tmpFile = File(_tmpFilePath(id));
    Object? lastError;

    try {
      for (final url in mirrorUrlsFor(id)) {
        if (cancelToken?.isCancelled ?? false) {
          throw DioException.requestCancelled(
            requestOptions: RequestOptions(path: url),
            reason: 'cancelled',
          );
        }
        try {
          onProgress?.call(0.02);
          final response = await client.get<List<int>>(
            url,
            cancelToken: cancelToken,
            onReceiveProgress: (received, total) {
              if (total > 0) {
                final ratio = (received / total).clamp(0.0, 0.92);
                onProgress?.call(ratio);
              } else if (id.expectedBytes > 0) {
                final ratio = (received / id.expectedBytes).clamp(0.0, 0.90);
                onProgress?.call(ratio);
              }
            },
          );
          final rawData = response.data;
          if (rawData == null || rawData.isEmpty) {
            throw const FormatException('Empty transliterator pack response');
          }
          final bytes = rawData is Uint8List
              ? rawData
              : Uint8List.fromList(rawData);

          final actualSha = sha256.convert(bytes).toString();
          if (actualSha != id.expectedSha256) {
            throw FormatException(
              'SHA-256 mismatch for ${id.fileName}: $actualSha',
            );
          }

          onProgress?.call(0.95);
          await tmpFile.writeAsBytes(bytes, flush: true);

          if (id == TransliteratorPackId.cyrlToMong ||
              id == TransliteratorPackId.enToShaw) {
            final requiredFiles = id == TransliteratorPackId.cyrlToMong
                ? _mongolianExtractFiles
                : _shavianExtractFiles;
            final archive = ZipDecoder().decodeBytes(bytes);
            final byName = <String, ArchiveFile>{
              for (final entry in archive.files)
                if (entry.isFile) entry.name: entry,
            };
            for (final requiredName in requiredFiles) {
              final entry = byName[requiredName];
              if (entry == null) {
                throw FormatException(
                  '${id.name} pack missing entry: $requiredName',
                );
              }
              final content = entry.content as List<int>;
              final destTmp = File(p.join(_packDir(id), '$requiredName.tmp'));
              final dest = File(p.join(_packDir(id), requiredName));
              await destTmp.writeAsBytes(content, flush: true);
              if (await dest.exists()) await dest.delete();
              await destTmp.rename(dest.path);
            }
          }

          final finalArchive = File(_archiveFilePath(id));
          if (await finalArchive.exists()) await finalArchive.delete();
          await tmpFile.rename(finalArchive.path);

          final loaded = await _loadInstalled(id);
          if (!loaded) {
            throw StateError('Failed to load transliterator pack ${id.name}');
          }
          onProgress?.call(1.0);
          return;
        } on DioException catch (e) {
          lastError = e;
          if (CancelToken.isCancel(e)) rethrow;
          continue;
        } catch (e) {
          lastError = e;
          continue;
        }
      }
      throw lastError ?? StateError('All download mirrors failed for ${id.name}');
    } finally {
      try {
        if (await tmpFile.exists()) {
          await tmpFile.delete();
        }
      } catch (_) {}
      if (ownsDio) {
        client.close(force: true);
      }
    }
  }

  /// 当前指定语言是否正在占用该转写器（占用时禁止删除）。
  static bool isInUse(
    TransliteratorPackId id, {
    String? activeLanguageCode,
  }) {
    String current = activeLanguageCode ?? '';
    if (activeLanguageCode == null) {
      try {
        current = Pref.uiTranslateLang;
      } catch (_) {
        current = '';
      }
    }
    return current == id.languageCode;
  }

  /// 删除指定转写器的本地数据文件并卸载内存规则/词典。
  ///
  /// 若当前正在使用对应语言则拒绝删除并返回 `false`。
  static Future<bool> deletePack(
    TransliteratorPackId id, {
    String? activeLanguageCode,
  }) async {
    if (isInUse(id, activeLanguageCode: activeLanguageCode)) {
      return false;
    }

    for (final filePath in _knownFilesFor(id)) {
      final file = File(filePath);
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    if (id == TransliteratorPackId.ueyToUly) {
      UyghurUeyToUlyConverter.unload();
    } else if (id == TransliteratorPackId.enToShaw) {
      ShavianConverter.unload();
    } else {
      MongolianLexiconStore.unload();
    }
    stateRevision.value++;
    return true;
  }
}
