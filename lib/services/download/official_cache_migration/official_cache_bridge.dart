import 'dart:convert' show jsonDecode;
import 'dart:io' show Directory, File, Platform, Process;
import 'dart:typed_data';

import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_parsers.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:path/path.dart' as path;

/// Unified cross-platform bridge for discovering, listing, reading, and copying
/// official Bilibili cache files across Android (Shizuku / SAF / Direct FS),
/// Windows (Electron + UWP), and Linux (native + Wine/Bottles prefixes).
class OfficialCacheBridge {
  OfficialCacheBridge._();

  static const MethodChannel _channel = MethodChannel('PiliNara');

  /// Automatically triggers a one-time Shizuku permission request on Android
  /// startup if Shizuku is running and not yet granted. Silent no-op otherwise.
  static Future<void> autoRequestShizukuOnStartup() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('officialCacheAutoRequestShizuku');
    } catch (_) {}
  }

  /// Requests Shizuku permission explicitly from the migration dialog.
  static Future<bool> requestShizukuPermission() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('officialCacheRequestShizuku') ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Launches Android's system folder picker (SAF), pre-aimed at
  /// `Android/data/<initialPackage>/download` when available.
  static Future<String?> pickSafTree({String? initialPackage}) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _channel.invokeMethod<String>(
        'officialCachePickSafTree',
        {'initialPackage': initialPackage},
      );
    } catch (_) {
      return null;
    }
  }

  /// Queries available disk space in bytes for [dirPath]. Returns `-1` if unknown.
  static Future<int> getAvailableBytes(String dirPath) async {
    if (Platform.isAndroid) {
      try {
        return await _channel.invokeMethod<int>(
              'officialCacheAvailableBytes',
              {'dirPath': dirPath},
            ) ??
            -1;
      } catch (_) {
        return -1;
      }
    }
    if (Platform.isWindows) {
      try {
        final drive = path.rootPrefix(path.absolute(dirPath));
        final letter = drive.isNotEmpty ? drive[0] : 'C';
        final proc = await Process.run(
          'powershell',
          [
            '-NoProfile',
            '-Command',
            '(Get-PSDrive -Name $letter).Free',
          ],
        ).timeout(const Duration(seconds: 4));
        final parsed = int.tryParse(proc.stdout.toString().trim());
        if (parsed != null && parsed >= 0) return parsed;
      } catch (_) {}
      return -1;
    }
    if (Platform.isLinux || Platform.isMacOS) {
      try {
        final target = Directory(dirPath).existsSync()
            ? dirPath
            : (Platform.environment['HOME'] ?? '/');
        final proc = await Process.run(
          'df',
          ['-B1', target],
        ).timeout(const Duration(seconds: 4));
        final lines = proc.stdout.toString().trim().split('\n');
        if (lines.length >= 2) {
          final cols = lines[1].trim().split(RegExp(r'\s+'));
          if (cols.length >= 4) {
            return int.tryParse(cols[3]) ?? -1;
          }
        }
      } catch (_) {}
    }
    return -1;
  }

  /// Detects installed official apps, Shizuku status, SAF grants, and desktop dirs.
  static Future<OfficialCacheEnv> detectEnvironment({String? targetDir}) async {
    if (Platform.isAndroid) {
      try {
        final raw = await _channel.invokeMapMethod<String, dynamic>(
          'officialCacheDetectEnv',
        );
        if (raw != null) {
          return OfficialCacheEnv(
            androidInstalledPackages:
                (raw['installedPackages'] as List?)?.cast<String>() ?? const [],
            sdkInt: (raw['sdkInt'] as num?)?.toInt() ?? 0,
            shizukuInstalled: raw['shizukuInstalled'] as bool? ?? false,
            shizukuRunning: raw['shizukuRunning'] as bool? ?? false,
            shizukuGranted: raw['shizukuGranted'] as bool? ?? false,
            persistedSafUris:
                (raw['persistedSafUris'] as List?)?.cast<String>() ?? const [],
            availableBytes: (raw['availableBytes'] as num?)?.toInt() ?? -1,
          );
        }
      } catch (_) {}
      return const OfficialCacheEnv();
    }

    final desktopDirs = <String>{};
    final uwpDirs = <String>{};
    var hasDesktopClient = false;

    if (Platform.isWindows) {
      final userProfile = Platform.environment['USERPROFILE'];
      final appData = Platform.environment['APPDATA'];
      final localAppData = Platform.environment['LOCALAPPDATA'];

      if (userProfile != null && userProfile.isNotEmpty) {
        final def = path.join(userProfile, 'Videos', 'bilibili');
        if (Directory(def).existsSync()) {
          desktopDirs.add(def);
          hasDesktopClient = true;
        }
      }
      if (appData != null && appData.isNotEmpty) {
        final bilibiliAppData = Directory(path.join(appData, 'bilibili'));
        if (bilibiliAppData.existsSync()) hasDesktopClient = true;
        for (final cfgName in ['config.json', 'Preferences']) {
          final cfgPath = path.join(appData, 'bilibili', cfgName);
          final custom = await _extractCustomDownloadDir(File(cfgPath));
          if (custom != null && Directory(custom).existsSync()) {
            desktopDirs.add(custom);
            hasDesktopClient = true;
          }
        }
      }
      if (localAppData != null && localAppData.isNotEmpty) {
        final pkgsDir = Directory(path.join(localAppData, 'Packages'));
        if (pkgsDir.existsSync()) {
          try {
            await for (final entity in pkgsDir.list()) {
              if (entity is Directory &&
                  path.basename(entity.path).startsWith('36699BiliBili.')) {
                hasDesktopClient = true;
                final dl = path.join(
                  entity.path,
                  'LocalCache',
                  'Downloads',
                );
                if (Directory(dl).existsSync()) uwpDirs.add(dl);
              }
            }
          } catch (_) {}
        }
      }
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        final def = path.join(home, 'Videos', 'bilibili');
        if (Directory(def).existsSync()) {
          desktopDirs.add(def);
          hasDesktopClient = true;
        }
        if (Directory(path.join(home, '.config', 'bilibili')).existsSync()) {
          hasDesktopClient = true;
        }

        for (final cfg in [
          path.join(home, '.config', 'bilibili', 'config.json'),
          path.join(home, '.config', 'bilibili', 'Preferences'),
        ]) {
          final custom = await _extractCustomDownloadDir(File(cfg));
          if (custom != null && Directory(custom).existsSync()) {
            desktopDirs.add(custom);
          }
        }

        // Wine & Deepin-Wine prefixes.
        for (final wineUsers in [
          path.join(home, '.wine', 'drive_c', 'users'),
          path.join(home, '.deepinwine'),
        ]) {
          final root = Directory(wineUsers);
          if (!root.existsSync()) continue;
          try {
            await for (final child in root.list()) {
              if (child is! Directory) continue;
              final direct = path.join(child.path, 'Videos', 'bilibili');
              if (Directory(direct).existsSync()) desktopDirs.add(direct);
              final nestedUsers = Directory(
                path.join(child.path, 'drive_c', 'users'),
              );
              if (nestedUsers.existsSync()) {
                await for (final u in nestedUsers.list()) {
                  if (u is Directory) {
                    final d = path.join(u.path, 'Videos', 'bilibili');
                    if (Directory(d).existsSync()) desktopDirs.add(d);
                  }
                }
              }
            }
          } catch (_) {}
        }
      }
    }

    final avail = targetDir != null ? await getAvailableBytes(targetDir) : -1;
    return OfficialCacheEnv(
      desktopCandidateDirs: desktopDirs.toList(),
      uwpCandidateDirs: uwpDirs.toList(),
      hasDesktopOfficialClient:
          hasDesktopClient || desktopDirs.isNotEmpty || uwpDirs.isNotEmpty,
      availableBytes: avail,
    );
  }

  static Future<String?> _extractCustomDownloadDir(File file) async {
    final text = await readFileTextSafe(file, maxBytes: 512 * 1024);
    if (text == null || text.isEmpty) return null;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map) {
        final candidates = [
          decoded['downloadPath'],
          decoded['download_path'],
          if (decoded['download'] is Map)
            (decoded['download'] as Map)['default_directory'],
          if (decoded['store'] is Map)
            (decoded['store'] as Map)['downloadPath'],
        ];
        for (final c in candidates) {
          if (c is String && c.trim().isNotEmpty) {
            return c.trim();
          }
        }
      }
    } catch (_) {}
    return null;
  }

  /// Lists directory tree entries for any supported [accessMode].
  static Future<List<OfficialCacheTreeEntry>> listTree({
    required OfficialCacheAccessMode accessMode,
    required String rootRef,
    int maxDepth = 5,
  }) async {
    if (accessMode == OfficialCacheAccessMode.directFs) {
      return _listDirectTree(Directory(rootRef), maxDepth: maxDepth);
    }
    try {
      final method = accessMode == OfficialCacheAccessMode.shizuku
          ? 'officialCacheShizukuListTree'
          : 'officialCacheSafListTree';
      final argKey = accessMode == OfficialCacheAccessMode.shizuku
          ? 'rootPath'
          : 'treeUri';
      final raw = await _channel.invokeMethod<String>(method, {
        argKey: rootRef,
        'maxDepth': maxDepth,
      });
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <OfficialCacheTreeEntry>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final ref = (item['a'] ?? item['u'] ?? '').toString();
        final rel = (item['p'] ?? '').toString();
        if (ref.isEmpty || rel.isEmpty) continue;
        out.add(
          OfficialCacheTreeEntry(
            relativePath: rel,
            ref: ref,
            isDir: item['d'] as bool? ?? false,
            sizeBytes: (item['s'] as num?)?.toInt() ?? 0,
          ),
        );
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static Future<List<OfficialCacheTreeEntry>> _listDirectTree(
    Directory root, {
    int maxDepth = 5,
  }) async {
    if (!root.existsSync()) return const [];
    final out = <OfficialCacheTreeEntry>[];
    final rootPath = root.absolute.path;

    Future<void> walk(Directory dir, int depth) async {
      if (depth > maxDepth) return;
      try {
        await for (final entity in dir.list(followLinks: false)) {
          final name = path.basename(entity.path);
          if (name.endsWith('.tmp') || name.endsWith('.part')) continue;
          final rel = path
              .relative(entity.absolute.path, from: rootPath)
              .replaceAll('\\', '/');
          if (entity is Directory) {
            out.add(
              OfficialCacheTreeEntry(
                relativePath: rel,
                ref: entity.absolute.path,
                isDir: true,
                sizeBytes: 0,
              ),
            );
            if (depth < maxDepth) {
              await walk(entity, depth + 1);
            }
          } else if (entity is File) {
            var size = 0;
            try {
              size = await entity.length();
            } catch (_) {}
            out.add(
              OfficialCacheTreeEntry(
                relativePath: rel,
                ref: entity.absolute.path,
                isDir: false,
                sizeBytes: size,
              ),
            );
          }
        }
      } catch (_) {}
    }

    await walk(root, 1);
    return out;
  }

  static Future<String?> readText({
    required OfficialCacheAccessMode accessMode,
    required String ref,
    int maxBytes = 8 * 1024 * 1024,
  }) async {
    if (accessMode == OfficialCacheAccessMode.directFs) {
      return readFileTextSafe(File(ref), maxBytes: maxBytes);
    }
    try {
      final method = accessMode == OfficialCacheAccessMode.shizuku
          ? 'officialCacheShizukuReadText'
          : 'officialCacheSafReadText';
      final argKey = accessMode == OfficialCacheAccessMode.shizuku
          ? 'path'
          : 'docUri';
      return await _channel.invokeMethod<String>(method, {
        argKey: ref,
        'maxBytes': maxBytes,
      });
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List> readHeaderBytes({
    required OfficialCacheAccessMode accessMode,
    required String ref,
    int maxBytes = 65536,
  }) async {
    if (accessMode == OfficialCacheAccessMode.directFs) {
      return readFileHeaderBytes(File(ref), maxBytes: maxBytes);
    }
    try {
      final method = accessMode == OfficialCacheAccessMode.shizuku
          ? 'officialCacheShizukuReadBytes'
          : 'officialCacheSafReadBytes';
      final argKey = accessMode == OfficialCacheAccessMode.shizuku
          ? 'path'
          : 'docUri';
      final bytes = await _channel.invokeMethod<Uint8List>(method, {
        argKey: ref,
        'maxBytes': maxBytes,
      });
      return bytes ?? Uint8List(0);
    } catch (_) {
      return Uint8List(0);
    }
  }

  static Future<int> copyFile({
    required OfficialCacheAccessMode accessMode,
    required String srcRef,
    required String dstPath,
    bool stripNineZeroHeader = false,
  }) async {
    if (accessMode == OfficialCacheAccessMode.directFs) {
      return copyFileStreamWithOptionalStrip(
        File(srcRef),
        File(dstPath),
        stripNineZeroHeader: stripNineZeroHeader,
      );
    }
    final method = accessMode == OfficialCacheAccessMode.shizuku
        ? 'officialCacheShizukuCopyFile'
        : 'officialCacheSafCopyFile';
    final argKey = accessMode == OfficialCacheAccessMode.shizuku
        ? 'srcPath'
        : 'docUri';
    return await _channel.invokeMethod<int>(method, {
          argKey: srcRef,
          'dstPath': dstPath,
          'stripNineZeroHeader': stripNineZeroHeader,
        }) ??
        0;
  }
}
