import 'dart:async';
import 'dart:convert' show jsonEncode;
import 'dart:io' show Directory, File, HttpClient, Platform;

import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models_new/download/audio_cache_entry.dart';
import 'package:PiliPlus/models_new/download/bili_download_entry_info.dart';
import 'package:PiliPlus/services/download/audio_cache_service.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_bridge.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_parsers.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:flutter/foundation.dart' show ValueChanged, VoidCallback;
import 'package:get/get.dart';
import 'package:path/path.dart' as path;

class OfficialCacheMigrationService {
  OfficialCacheMigrationService._();

  static Set<int> _existingCids() {
    final cids = <int>{};
    if (Get.isRegistered<DownloadService>()) {
      for (final e in Get.find<DownloadService>().downloadList) {
        cids.add(e.cid);
      }
      for (final e in Get.find<DownloadService>().waitDownloadQueue) {
        cids.add(e.cid);
      }
    }
    if (Get.isRegistered<AudioCacheService>()) {
      for (final e in Get.find<AudioCacheService>().audioList) {
        cids.add(e.cid);
      }
    }
    return cids;
  }

  /// Automatically detects official Bilibili caches and compares them against
  /// PiliBabel's existing caches (ignoring PiliBabel-only items).
  static Future<OfficialCacheAutoCompareResult> autoDetectAndCompare({
    required OfficialCacheMediaKind targetMediaKind,
    String? targetDir,
  }) async {
    final effectiveTarget = targetDir ?? downloadPath;
    final env = await OfficialCacheBridge.detectEnvironment(
      targetDir: effectiveTarget,
    );

    if (Platform.isAndroid) {
      if (!env.hasAndroidOfficialApp) {
        return OfficialCacheAutoCompareResult(
          status: OfficialCacheCompareStatus.appNotInstalled,
          targetMediaKind: targetMediaKind,
          env: env,
        );
      }

      // Attempt automatic read channels in order:
      // 1) Shizuku (request automatically if running & ungranted),
      // 2) persisted SAF tree URIs,
      // 3) legacy direct FS on Android <= 10.
      var readSucceeded = false;
      final collected = <OfficialCacheItem>[];
      var skippedDrm = 0;
      var existingVideo = 0;
      var existingAudio = 0;
      final labels = <String>[];

      try {
        var shizukuOk = env.shizukuGranted;
        if (!shizukuOk && env.shizukuRunning) {
          shizukuOk = await OfficialCacheBridge.requestShizukuPermission();
        }
        if (shizukuOk) {
          for (final pkg in env.androidInstalledPackages) {
            final res = await scanViaShizuku(pkg, targetDir: effectiveTarget);
            readSucceeded = true;
            collected.addAll(res.items);
            skippedDrm += res.skippedDrmCount;
            existingVideo += res.existingVideoCount;
            existingAudio += res.existingAudioCount;
            labels.add(pkg);
          }
        } else if (env.persistedSafUris.isNotEmpty) {
          for (final uri in env.persistedSafUris) {
            final res = await scanViaSaf(uri, targetDir: effectiveTarget);
            readSucceeded = true;
            collected.addAll(res.items);
            skippedDrm += res.skippedDrmCount;
            existingVideo += res.existingVideoCount;
            existingAudio += res.existingAudioCount;
            labels.add(uri);
          }
        } else if (env.sdkInt > 0 && env.sdkInt <= 29) {
          for (final pkg in env.androidInstalledPackages) {
            final root = '/storage/emulated/0/Android/data/$pkg/download';
            if (!Directory(root).existsSync()) continue;
            final res = await scanDirectory(
              rootRef: root,
              accessMode: OfficialCacheAccessMode.directFs,
              sourcePackage: pkg,
              targetDir: effectiveTarget,
            );
            readSucceeded = true;
            collected.addAll(res.items);
            skippedDrm += res.skippedDrmCount;
            existingVideo += res.existingVideoCount;
            existingAudio += res.existingAudioCount;
            labels.add(root);
          }
        }
      } catch (e) {
        return OfficialCacheAutoCompareResult(
          status: OfficialCacheCompareStatus.readFailed,
          targetMediaKind: targetMediaKind,
          env: env,
          errorMessage: e.toString(),
        );
      }

      if (!readSucceeded) {
        return OfficialCacheAutoCompareResult(
          status: OfficialCacheCompareStatus.readFailed,
          targetMediaKind: targetMediaKind,
          env: env,
        );
      }

      return buildCompareResult(
        allMissingItems: _dedupeByCid(collected),
        targetMediaKind: targetMediaKind,
        skippedDrmCount: skippedDrm,
        existingVideoCount: existingVideo,
        existingAudioCount: existingAudio,
        availableBytes: env.availableBytes,
        sourceLabel: labels.join(', '),
        env: env,
      );
    }

    // Windows / Linux desktop zero-permission auto-detection.
    if (!env.hasDesktopOfficialClient) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.appNotInstalled,
        targetMediaKind: targetMediaKind,
        env: env,
      );
    }
    try {
      final scan = await scanAutoDetected(targetDir: effectiveTarget);
      return buildCompareResult(
        allMissingItems: scan.items,
        targetMediaKind: targetMediaKind,
        skippedDrmCount: scan.skippedDrmCount,
        existingVideoCount: scan.existingVideoCount,
        existingAudioCount: scan.existingAudioCount,
        availableBytes: scan.availableBytes,
        sourceLabel: scan.sourceLabel,
        env: env,
      );
    } catch (e) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.readFailed,
        targetMediaKind: targetMediaKind,
        env: env,
        errorMessage: e.toString(),
      );
    }
  }

  /// Pure comparison classifier comparing official items against PiliBabel
  /// (ignoring PiliBabel-only items). Scopes missing list to [targetMediaKind].
  static OfficialCacheAutoCompareResult buildCompareResult({
    required List<OfficialCacheItem> allMissingItems,
    required OfficialCacheMediaKind targetMediaKind,
    required int skippedDrmCount,
    required int existingVideoCount,
    required int existingAudioCount,
    required int availableBytes,
    required String sourceLabel,
    OfficialCacheEnv env = const OfficialCacheEnv(),
  }) {
    final missingTarget = allMissingItems
        .where((e) => e.mediaKind == targetMediaKind)
        .map((e) => e..selected = true)
        .toList();
    final missingOtherCount =
        allMissingItems.where((e) => e.mediaKind != targetMediaKind).length;
    final totalExisting = existingVideoCount + existingAudioCount;
    final filteredScan = OfficialCacheScanResult(
      items: missingTarget,
      skippedDrmCount: skippedDrmCount,
      alreadyExistingCount: targetMediaKind == OfficialCacheMediaKind.video
          ? existingVideoCount
          : existingAudioCount,
      existingVideoCount: existingVideoCount,
      existingAudioCount: existingAudioCount,
      missingOtherKindCount: missingOtherCount,
      availableBytes: availableBytes,
      sourceLabel: sourceLabel,
    );

    if (missingTarget.isNotEmpty) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.hasMissingItems,
        targetMediaKind: targetMediaKind,
        scanResult: filteredScan,
        otherKindMissingCount: missingOtherCount,
        env: env,
      );
    }
    if (totalExisting > 0 && missingOtherCount == 0) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.allAlreadySaved,
        targetMediaKind: targetMediaKind,
        scanResult: filteredScan,
        otherKindMissingCount: missingOtherCount,
        env: env,
      );
    }
    if (targetMediaKind == OfficialCacheMediaKind.video &&
        existingVideoCount > 0) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.allAlreadySaved,
        targetMediaKind: targetMediaKind,
        scanResult: filteredScan,
        otherKindMissingCount: missingOtherCount,
        env: env,
      );
    }
    if (targetMediaKind == OfficialCacheMediaKind.audio &&
        existingAudioCount > 0) {
      return OfficialCacheAutoCompareResult(
        status: OfficialCacheCompareStatus.allAlreadySaved,
        targetMediaKind: targetMediaKind,
        scanResult: filteredScan,
        otherKindMissingCount: missingOtherCount,
        env: env,
      );
    }
    return OfficialCacheAutoCompareResult(
      status: OfficialCacheCompareStatus.noOfficialCacheFound,
      targetMediaKind: targetMediaKind,
      scanResult: filteredScan,
      otherKindMissingCount: missingOtherCount,
      env: env,
    );
  }

  /// Scans all auto-detected desktop directories (Windows / Linux).
  static Future<OfficialCacheScanResult> scanAutoDetected({
    String? targetDir,
  }) async {
    final effectiveTarget = targetDir ?? downloadPath;
    final env = await OfficialCacheBridge.detectEnvironment(
      targetDir: effectiveTarget,
    );
    final allItems = <OfficialCacheItem>[];
    var skippedDrm = 0;
    var existingCount = 0;
    var existingVideoCount = 0;
    var existingAudioCount = 0;
    final labels = <String>[];

    for (final dir in env.desktopCandidateDirs) {
      final res = await scanDirectory(
        rootRef: dir,
        accessMode: OfficialCacheAccessMode.directFs,
        targetDir: effectiveTarget,
      );
      allItems.addAll(res.items);
      skippedDrm += res.skippedDrmCount;
      existingCount += res.alreadyExistingCount;
      existingVideoCount += res.existingVideoCount;
      existingAudioCount += res.existingAudioCount;
      if (res.items.isNotEmpty || res.alreadyExistingCount > 0) labels.add(dir);
    }
    for (final dir in env.uwpCandidateDirs) {
      final res = await scanDirectory(
        rootRef: dir,
        accessMode: OfficialCacheAccessMode.directFs,
        targetDir: effectiveTarget,
      );
      allItems.addAll(res.items);
      skippedDrm += res.skippedDrmCount;
      existingCount += res.alreadyExistingCount;
      existingVideoCount += res.existingVideoCount;
      existingAudioCount += res.existingAudioCount;
      if (res.items.isNotEmpty || res.alreadyExistingCount > 0) labels.add(dir);
    }

    return OfficialCacheScanResult(
      items: _dedupeByCid(allItems),
      skippedDrmCount: skippedDrm,
      alreadyExistingCount: existingCount,
      existingVideoCount: existingVideoCount,
      existingAudioCount: existingAudioCount,
      availableBytes: env.availableBytes,
      sourceLabel: labels.join(', '),
    );
  }

  /// Scans an official Android package cache via Shizuku privileged direct-read.
  /// Checks both `Android/data/<pkg>/download` and `Android/data/<pkg>/files/download`.
  static Future<OfficialCacheScanResult> scanViaShizuku(
    String packageName, {
    String? targetDir,
  }) async {
    final roots = [
      '/storage/emulated/0/Android/data/$packageName/download',
      '/storage/emulated/0/Android/data/$packageName/files/download',
    ];
    final items = <OfficialCacheItem>[];
    var skippedDrm = 0;
    var existingCount = 0;
    var existingVideoCount = 0;
    var existingAudioCount = 0;
    var availableBytes = -1;
    final labels = <String>[];
    Object? lastError;

    for (final rootPath in roots) {
      try {
        final res = await scanDirectory(
          rootRef: rootPath,
          accessMode: OfficialCacheAccessMode.shizuku,
          sourcePackage: packageName,
          targetDir: targetDir,
        );
        items.addAll(res.items);
        skippedDrm += res.skippedDrmCount;
        existingCount += res.alreadyExistingCount;
        existingVideoCount += res.existingVideoCount;
        existingAudioCount += res.existingAudioCount;
        if (res.availableBytes >= 0) availableBytes = res.availableBytes;
        labels.add(rootPath);
      } catch (e) {
        lastError = e;
      }
    }

    if (labels.isEmpty && lastError != null) {
      throw lastError;
    }

    return OfficialCacheScanResult(
      items: _dedupeByCid(items)
        ..sort((a, b) => b.timeUpdateStamp.compareTo(a.timeUpdateStamp)),
      skippedDrmCount: skippedDrm,
      alreadyExistingCount: existingCount,
      existingVideoCount: existingVideoCount,
      existingAudioCount: existingAudioCount,
      availableBytes: availableBytes,
      sourceLabel: labels.join(', '),
    );
  }

  /// Scans a user-authorized SAF tree URI (either `Android/data/...` or public copy).
  static Future<OfficialCacheScanResult> scanViaSaf(
    String treeUri, {
    String? sourcePackage,
    String? targetDir,
  }) {
    return scanDirectory(
      rootRef: treeUri,
      accessMode: OfficialCacheAccessMode.saf,
      sourcePackage: sourcePackage,
      targetDir: targetDir,
    );
  }

  /// Scans any cache root across Direct FS, Shizuku, or SAF.
  static Future<OfficialCacheScanResult> scanDirectory({
    required String rootRef,
    required OfficialCacheAccessMode accessMode,
    String? sourcePackage,
    String? targetDir,
    Set<int>? existingCidsOverride,
  }) async {
    final tree = await OfficialCacheBridge.listTree(
      accessMode: accessMode,
      rootRef: rootRef,
      maxDepth: 5,
    );
    final byParentDir = <String, List<OfficialCacheTreeEntry>>{};
    for (final entry in tree) {
      if (entry.isDir) continue;
      final norm = entry.relativePath.replaceAll('\\', '/');
      final slash = norm.lastIndexOf('/');
      final dir = slash == -1 ? '' : norm.substring(0, slash);
      byParentDir.putIfAbsent(dir, () => <OfficialCacheTreeEntry>[]).add(entry);
    }

    List<OfficialCacheTreeEntry> filesUnderDir(String dirRel) {
      if (dirRel.isEmpty) return tree;
      final prefix = '$dirRel/';
      return tree
          .where((e) => !e.isDir && e.relativePath.replaceAll('\\', '/').startsWith(prefix))
          .toList();
    }

    final existingCids = existingCidsOverride ?? _existingCids();
    final items = <OfficialCacheItem>[];
    var skippedDrm = 0;
    var existingCount = 0;
    var existingVideoCount = 0;
    var existingAudioCount = 0;

    for (final entry in byParentDir.entries) {
      final dirRel = entry.key;
      final files = entry.value;
      final entryJson = files.where((f) => _baseName(f.relativePath) == 'entry.json').firstOrNull;
      final videoInfo = files.where((f) => _baseName(f.relativePath) == '.videoinfo').firstOrNull;
      final dviFile = files.where((f) => _baseName(f.relativePath).endsWith('.dvi')).firstOrNull;

      OfficialCacheItem? parsed;
      if (entryJson != null) {
        final text = await OfficialCacheBridge.readText(
          accessMode: accessMode,
          ref: entryJson.ref,
        );
        if (text != null) {
          parsed = parseAndroidEntryJson(
            jsonText: text,
            entryDirRel: dirRel,
            filesUnderEntry: filesUnderDir(dirRel),
            accessMode: accessMode,
            sourcePackage: sourcePackage,
          );
        }
      } else if (videoInfo != null) {
        final text = await OfficialCacheBridge.readText(
          accessMode: accessMode,
          ref: videoInfo.ref,
        );
        if (text != null) {
          final subtree = filesUnderDir(dirRel);
          final hints = <String, OfficialCacheMediaKind>{};
          for (final f in subtree) {
            if (_baseName(f.relativePath).endsWith('.m4s')) {
              final head = await OfficialCacheBridge.readHeaderBytes(
                accessMode: accessMode,
                ref: f.ref,
              );
              final kind = detectMp4TrackKind(head);
              if (kind != null) hints[f.ref] = kind;
            }
          }
          parsed = parseDesktopVideoInfoJson(
            jsonText: text,
            entryDirRel: dirRel,
            filesUnderEntry: subtree,
            accessMode: accessMode,
            m4sTrackHints: hints,
          );
        }
      } else if (dviFile != null) {
        final text = await OfficialCacheBridge.readText(
          accessMode: accessMode,
          ref: dviFile.ref,
        );
        if (text != null) {
          parsed = parseUwpDviJson(
            jsonText: text,
            entryDirRel: dirRel,
            filesUnderEntry: filesUnderDir(dirRel),
          );
        }
      }

      if (parsed == null) continue;

      // Skip already-migrated/existing entries by CID.
      if (existingCids.contains(parsed.cid)) {
        parsed.alreadyExists = true;
        existingCount++;
        if (parsed.mediaKind == OfficialCacheMediaKind.audio) {
          existingAudioCount++;
        } else {
          existingVideoCount++;
        }
        continue;
      }

      // Check DRM headers on first video/audio file.
      final probeRef = parsed.videoFiles.isNotEmpty
          ? parsed.videoFiles.first.ref
          : (parsed.audioFiles.isNotEmpty ? parsed.audioFiles.first.ref : null);
      if (probeRef != null) {
        final head = await OfficialCacheBridge.readHeaderBytes(
          accessMode: accessMode,
          ref: probeRef,
        );
        if (looksLikeDrmProtectedHeader(head)) {
          parsed.isDrmProtected = true;
          skippedDrm++;
          continue;
        }
      }

      items.add(parsed);
    }

    final available = targetDir != null
        ? await OfficialCacheBridge.getAvailableBytes(targetDir)
        : -1;
    final deduped = _dedupeByCid(items)
      ..sort((a, b) => b.timeUpdateStamp.compareTo(a.timeUpdateStamp));
    return OfficialCacheScanResult(
      items: deduped,
      skippedDrmCount: skippedDrm,
      alreadyExistingCount: existingCount,
      existingVideoCount: existingVideoCount,
      existingAudioCount: existingAudioCount,
      availableBytes: available,
      sourceLabel: rootRef,
    );
  }

  static String _baseName(String p) {
    final norm = p.replaceAll('\\', '/').toLowerCase();
    final idx = norm.lastIndexOf('/');
    return idx == -1 ? norm : norm.substring(idx + 1);
  }

  static List<OfficialCacheItem> _dedupeByCid(List<OfficialCacheItem> items) {
    final seen = <int>{};
    final out = <OfficialCacheItem>[];
    for (final item in items) {
      if (seen.add(item.cid)) out.add(item);
    }
    return out;
  }

  /// Probes whether each scanned item is still online or removed/offline,
  /// using bounded concurrency so we don't trigger rate limits.
  static Future<void> probeOnlineStatuses(
    List<OfficialCacheItem> items, {
    required VoidCallback onUpdate,
    bool Function()? isCancelled,
    int concurrency = 4,
  }) async {
    var cursor = 0;
    Future<void> worker() async {
      while (true) {
        if (isCancelled?.call() == true) return;
        final idx = cursor++;
        if (idx >= items.length) return;
        final item = items[idx];
        try {
          if (item.seasonId != null && item.seasonId!.isNotEmpty) {
            final res = await SearchHttp.pgcInfo(
              seasonId: item.seasonId,
              epId: item.epId,
            );
            if (res case Success(:final response)) {
              item
                ..onlineStatus = OfficialCacheOnlineStatus.online
                ..onlineTitle = response.title ?? response.seasonTitle
                ..onlineCoverUrl = response.cover
                ..onlineOwnerName = response.upInfo?.uname
                ..onlineOwnerId = response.upInfo?.mid
                ..onlineDanmakuCount = response.stat?.danmaku;
            } else {
              item.onlineStatus = OfficialCacheOnlineStatus.offlineRemoved;
            }
          } else if (item.bvid.isNotEmpty) {
            final res = await VideoHttp.videoIntro(bvid: item.bvid);
            if (res case Success(:final response)) {
              item
                ..onlineStatus = OfficialCacheOnlineStatus.online
                ..onlineTitle = response.title
                ..onlineCoverUrl = response.pic
                ..onlineOwnerName = response.owner?.name
                ..onlineOwnerId = response.owner?.mid
                ..onlineDurationMs =
                    response.duration != null ? response.duration! * 1000 : null
                ..onlineDanmakuCount = response.stat?.danmaku;
            } else {
              item.onlineStatus = OfficialCacheOnlineStatus.offlineRemoved;
            }
          } else {
            item.onlineStatus = OfficialCacheOnlineStatus.offlineRemoved;
          }
        } catch (_) {
          item.onlineStatus = OfficialCacheOnlineStatus.offlineRemoved;
        }
        onUpdate();
      }
    }

    final workerCount = items.length < concurrency ? items.length : concurrency;
    await Future.wait([for (var i = 0; i < workerCount; i++) worker()]);
  }

  /// Copies selected official cache items into PiliBabel's cache directory,
  /// converting danmaku XML -> PB, stripping Electron 9-byte `'0'` headers,
  /// remuxing multi-part BLV segments, and guaranteeing local `cover.jpg`.
  static Future<OfficialCacheMigrationSummary> migrateSelected(
    List<OfficialCacheItem> items, {
    String? targetDownloadPath,
    ValueChanged<OfficialCacheMigrationProgress>? onProgress,
    bool Function()? isCancelled,
    bool reloadServices = true,
  }) async {
    final basePath = targetDownloadPath ?? downloadPath;
    final total = items.length;
    var migratedVideos = 0;
    var migratedAudios = 0;
    var onlineRelinked = 0;
    var offlineArchived = 0;
    var failed = 0;
    var cancelled = false;

    for (var i = 0; i < total; i++) {
      if (isCancelled?.call() == true) {
        cancelled = true;
        break;
      }
      final item = items[i];
      onProgress?.call(
        OfficialCacheMigrationProgress(
          currentIndex: i + 1,
          totalCount: total,
          currentTitle: item.displayTitle,
          fraction: total == 0 ? 1.0 : (i / total),
        ),
      );

      try {
        if (item.mediaKind == OfficialCacheMediaKind.audio) {
          await _migrateAudioItem(item, basePath);
          migratedAudios++;
        } else {
          await _migrateVideoItem(item, basePath);
          migratedVideos++;
        }
        if (item.onlineStatus == OfficialCacheOnlineStatus.online) {
          onlineRelinked++;
        } else if (item.onlineStatus ==
            OfficialCacheOnlineStatus.offlineRemoved) {
          offlineArchived++;
        }
      } catch (_) {
        failed++;
      }

      onProgress?.call(
        OfficialCacheMigrationProgress(
          currentIndex: i + 1,
          totalCount: total,
          currentTitle: item.displayTitle,
          fraction: total == 0 ? 1.0 : ((i + 1) / total),
        ),
      );
    }

    if (reloadServices) {
      if (migratedVideos > 0 && Get.isRegistered<DownloadService>()) {
        await Get.find<DownloadService>().reloadDownloadList();
      }
      if (migratedAudios > 0 && Get.isRegistered<AudioCacheService>()) {
        await Get.find<AudioCacheService>().refresh();
      }
    }

    return OfficialCacheMigrationSummary(
      migratedVideos: migratedVideos,
      migratedAudios: migratedAudios,
      onlineRelinked: onlineRelinked,
      offlineArchived: offlineArchived,
      failed: failed,
      cancelled: cancelled,
    );
  }

  static Future<void> _migrateVideoItem(
    OfficialCacheItem item,
    String basePath,
  ) async {
    final pageId = (item.seasonId != null && item.seasonId!.isNotEmpty)
        ? item.seasonId!
        : (item.avid > 0 ? item.avid.toString() : item.bvid);
    final entryDir = Directory(
      path.join(basePath, pageId, item.cid.toString()),
    );
    final mediaDir = Directory(path.join(entryDir.path, item.typeTag));
    if (!mediaDir.existsSync()) {
      await mediaDir.create(recursive: true);
    }

    var totalWritten = 0;
    var effectiveMediaType = item.mediaType;
    var hasDashAudio = false;
    String? coverProbeVideoPath;

    if (effectiveMediaType == 2 &&
        item.videoFiles.isNotEmpty &&
        item.videoFiles.first.relativePath.toLowerCase().endsWith('.m4s')) {
      final vDst = path.join(mediaDir.path, PathUtils.videoNameType2);
      totalWritten += await OfficialCacheBridge.copyFile(
        accessMode: item.accessMode,
        srcRef: item.videoFiles.first.ref,
        dstPath: vDst,
        stripNineZeroHeader: item.videoFiles.first.stripNineZeroHeader,
      );
      coverProbeVideoPath = vDst;

      if (item.audioFiles.isNotEmpty) {
        final aDst = path.join(mediaDir.path, PathUtils.audioNameType2);
        totalWritten += await OfficialCacheBridge.copyFile(
          accessMode: item.accessMode,
          srcRef: item.audioFiles.first.ref,
          dstPath: aDst,
          stripNineZeroHeader: item.audioFiles.first.stripNineZeroHeader,
        );
        hasDashAudio = true;
      }
    } else if (item.videoFiles.length == 1) {
      final dst = path.join(mediaDir.path, PathUtils.videoNameType1);
      totalWritten += await OfficialCacheBridge.copyFile(
        accessMode: item.accessMode,
        srcRef: item.videoFiles.first.ref,
        dstPath: dst,
        stripNineZeroHeader: item.videoFiles.first.stripNineZeroHeader,
      );
      effectiveMediaType = 1;
      coverProbeVideoPath = dst;
    } else if (item.videoFiles.length > 1) {
      // Multi-part `.blv` / `.flv` concatenation via built-in FFmpeg (`-c copy`).
      final segDir = Directory(path.join(mediaDir.path, '_blv_tmp'));
      if (!segDir.existsSync()) await segDir.create(recursive: true);
      final listLines = <String>[];
      try {
        for (var idx = 0; idx < item.videoFiles.length; idx++) {
          final src = item.videoFiles[idx];
          final ext = path.extension(src.relativePath).isNotEmpty
              ? path.extension(src.relativePath)
              : '.blv';
          final localSeg = path.join(segDir.path, 'seg_$idx$ext');
          totalWritten += await OfficialCacheBridge.copyFile(
            accessMode: item.accessMode,
            srcRef: src.ref,
            dstPath: localSeg,
            stripNineZeroHeader: src.stripNineZeroHeader,
          );
          final escaped = localSeg.replaceAll("'", "'\\''");
          listLines.add("file '$escaped'");
        }
        final listFile = File(path.join(segDir.path, 'concat.txt'));
        await listFile.writeAsString(listLines.join('\n'));
        final outMp4 = path.join(mediaDir.path, PathUtils.videoNameType1);
        final session = await FFmpegKit.execute(
          '-y -f concat -safe 0 -i "${listFile.path}" -c copy "$outMp4"',
        );
        final rc = await session.getReturnCode();
        if (!ReturnCode.isSuccess(rc) || !File(outMp4).existsSync()) {
          throw StateError('FFmpeg BLV concat failed (rc=$rc)');
        }
        effectiveMediaType = 1;
        coverProbeVideoPath = outMp4;
      } finally {
        if (segDir.existsSync()) {
          try {
            await segDir.delete(recursive: true);
          } catch (_) {}
        }
      }
    } else {
      throw StateError('No video files found for ${item.cid}');
    }

    // Danmaku: prefer existing protobuf, else convert official XML -> PB.
    final dmDst = path.join(entryDir.path, PathUtils.danmakuName);
    if (item.danmakuPbRef != null) {
      await OfficialCacheBridge.copyFile(
        accessMode: item.accessMode,
        srcRef: item.danmakuPbRef!,
        dstPath: dmDst,
      );
    } else if (item.danmakuXmlRef != null) {
      final xmlText = await OfficialCacheBridge.readText(
        accessMode: item.accessMode,
        ref: item.danmakuXmlRef!,
        maxBytes: 24 * 1024 * 1024,
      );
      if (xmlText != null && xmlText.isNotEmpty) {
        final pb = convertDanmakuXmlToPb(xmlText);
        if (pb.isNotEmpty) {
          await File(dmDst).writeAsBytes(pb);
        }
      }
    }

    // Cover 3-tier guarantee: local file -> remote URL -> FFmpeg frame extraction.
    final coverDst = path.join(entryDir.path, PathUtils.coverName);
    await _ensureLocalCover(
      item: item,
      coverDst: coverDst,
      fallbackVideoPath: coverProbeVideoPath,
    );

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final isOffline =
        item.onlineStatus == OfficialCacheOnlineStatus.offlineRemoved;
    final effectiveTitle =
        (item.onlineTitle != null && item.onlineTitle!.isNotEmpty)
        ? item.onlineTitle!
        : item.title;

    final entry = BiliDownloadEntryInfo(
      mediaType: effectiveMediaType,
      hasDashAudio: hasDashAudio,
      isCompleted: true,
      totalBytes: totalWritten > 0 ? totalWritten : item.totalBytes,
      downloadedBytes: totalWritten > 0 ? totalWritten : item.totalBytes,
      title: effectiveTitle,
      typeTag: item.typeTag,
      cover: item.effectiveCoverUrl,
      videoQuality: item.videoQualityCode,
      preferedVideoQuality: item.videoQualityCode,
      preferedAudioQuality: item.audioQualityCode,
      qualityPithyDescription: item.qualityDesc,
      guessedTotalBytes: totalWritten > 0 ? totalWritten : item.totalBytes,
      totalTimeMilli: item.effectiveDurationMs,
      danmakuCount: item.effectiveDanmakuCount,
      timeUpdateStamp: item.timeUpdateStamp > 0 ? item.timeUpdateStamp : nowSec,
      timeCreateStamp: item.timeCreateStamp > 0 ? item.timeCreateStamp : nowSec,
      canPlayInAdvance: true,
      interruptTransformTempFile: false,
      avid: item.avid,
      bvid: item.bvid,
      ownerId: item.effectiveOwnerId,
      ownerName: item.effectiveOwnerName,
      seasonId: item.seasonId,
      pageData: item.seasonId == null
          ? PageInfo(
              cid: item.cid,
              page: item.pageNumber,
              part: item.partTitle,
              hasAlias: false,
              tid: 0,
              width: item.width,
              height: item.height,
              rotate: item.rotate,
              downloadTitle: '视频已缓存完成',
              downloadSubtitle: effectiveTitle,
            )
          : null,
      source: item.seasonId != null
          ? SourceInfo(avId: item.avid, cid: item.cid)
          : null,
      ep: item.seasonId != null && item.epId != null
          ? EpInfo(
              avId: item.avid,
              page: item.pageNumber,
              danmaku: item.cid,
              cover: item.effectiveCoverUrl,
              episodeId: item.epId!,
              index: item.epIndex ?? item.pageNumber.toString(),
              indexTitle: item.epIndexTitle ?? '',
              showTitle: item.epShowTitle,
              from: item.epFrom ?? 'bangumi',
              seasonType: item.epFrom == 'pugv' ? -1 : 0,
              width: item.width,
              height: item.height,
              rotate: item.rotate,
              link: '',
              bvid: item.bvid,
              sortIndex: item.pageNumber,
            )
          : null,
      migratedFromOfficial: true,
      isOfflineArchived: isOffline,
    );

    await File(path.join(entryDir.path, 'entry.json')).writeAsString(
      jsonEncode(entry.toJson()),
    );
  }

  static Future<void> _migrateAudioItem(
    OfficialCacheItem item,
    String basePath,
  ) async {
    final audioFile = item.audioFiles.first;
    final dir = Directory(
      path.join(basePath, 'audio', '${item.bvid}_${item.cid}'),
    );
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    final rawExt = path.extension(audioFile.relativePath).replaceFirst('.', '').toLowerCase();
    final ext = (rawExt.isEmpty || rawExt == 'm4s') ? 'm4a' : rawExt;
    final dstPath = path.join(dir.path, 'audio.$ext');
    final size = await OfficialCacheBridge.copyFile(
      accessMode: item.accessMode,
      srcRef: audioFile.ref,
      dstPath: dstPath,
      stripNineZeroHeader: audioFile.stripNineZeroHeader,
    );

    final coverDst = path.join(dir.path, PathUtils.coverName);
    final hasLocalCover = await _ensureLocalCover(
      item: item,
      coverDst: coverDst,
      fallbackVideoPath: null,
    );

    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final entry = AudioCacheEntry(
      avid: item.avid,
      bvid: item.bvid,
      cid: item.cid,
      title: item.displayTitle,
      cover: item.effectiveCoverUrl,
      ownerName: item.effectiveOwnerName,
      ownerId: item.effectiveOwnerId,
      durationMs: item.effectiveDurationMs,
      qualityCode: item.audioQualityCode,
      qualityDesc: item.qualityDesc,
      filePath: dstPath,
      ext: ext,
      fileSize: size,
      timeCreateStamp: item.timeCreateStamp > 0 ? item.timeCreateStamp : nowSec,
      localCoverPath: hasLocalCover ? coverDst : null,
      isOfflineArchived:
          item.onlineStatus == OfficialCacheOnlineStatus.offlineRemoved,
    );

    if (Get.isRegistered<AudioCacheService>()) {
      await Get.find<AudioCacheService>().importEntry(entry);
    } else {
      await File(path.join(dir.path, 'entry.json')).writeAsString(
        jsonEncode(entry.toJson()),
      );
    }
  }

  static Future<bool> _ensureLocalCover({
    required OfficialCacheItem item,
    required String coverDst,
    required String? fallbackVideoPath,
  }) async {
    // Tier 1: official local cover file.
    if (item.localCoverRef != null) {
      try {
        final written = await OfficialCacheBridge.copyFile(
          accessMode: item.accessMode,
          srcRef: item.localCoverRef!,
          dstPath: coverDst,
        );
        if (written > 0 && File(coverDst).existsSync()) return true;
      } catch (_) {}
    }

    // Tier 2: remote cover URL (many removed videos keep CDN covers live).
    final url = item.effectiveCoverUrl;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      HttpClient? client;
      try {
        client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
        final req = await client.getUrl(Uri.parse(url));
        final resp = await req.close().timeout(const Duration(seconds: 8));
        if (resp.statusCode == 200) {
          final file = File(coverDst);
          final sink = file.openWrite();
          await resp.pipe(sink);
          if (file.existsSync() && file.lengthSync() > 0) return true;
        }
      } catch (_) {
      } finally {
        client?.close(force: true);
      }
    }

    // Tier 3: FFmpeg first-frame capture fallback.
    if (fallbackVideoPath != null && File(fallbackVideoPath).existsSync()) {
      try {
        final session = await FFmpegKit.execute(
          '-y -ss 00:00:01 -i "$fallbackVideoPath" -frames:v 1 -q:v 2 "$coverDst"',
        );
        final rc = await session.getReturnCode();
        if (ReturnCode.isSuccess(rc) &&
            File(coverDst).existsSync() &&
            File(coverDst).lengthSync() > 0) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }
}
