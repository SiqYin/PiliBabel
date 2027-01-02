/// Data models for cross-platform official Bilibili cache detection & migration.
enum OfficialCacheSourceKind {
  androidEntry,
  desktopElectron,
  windowsUwp,
}

enum OfficialCacheAccessMode {
  directFs,
  shizuku,
  saf,
}

enum OfficialCacheMediaKind {
  video,
  audio,
}

enum OfficialCacheOnlineStatus {
  checking,
  online,
  offlineRemoved,
}

class OfficialCacheMediaFile {
  const OfficialCacheMediaFile({
    required this.ref,
    required this.relativePath,
    required this.sizeBytes,
    this.stripNineZeroHeader = false,
  });

  /// Absolute path (directFs / shizuku) or content URI (saf).
  final String ref;
  final String relativePath;
  final int sizeBytes;
  final bool stripNineZeroHeader;
}

class OfficialCacheItem {
  OfficialCacheItem({
    required this.id,
    required this.sourceKind,
    required this.accessMode,
    required this.mediaKind,
    required this.avid,
    required this.bvid,
    required this.cid,
    required this.title,
    this.partTitle,
    required this.coverUrl,
    this.localCoverRef,
    this.ownerId,
    this.ownerName,
    this.seasonId,
    this.epId,
    this.epIndex,
    this.epIndexTitle,
    this.epShowTitle,
    this.epFrom,
    this.pageNumber = 1,
    this.width = 0,
    this.height = 0,
    this.rotate = 0,
    this.durationMs = 0,
    this.danmakuCount = 0,
    this.videoQualityCode = 64,
    this.audioQualityCode = 30280,
    this.qualityDesc = '',
    this.typeTag = '64',
    this.mediaType = 2,
    this.timeCreateStamp = 0,
    this.timeUpdateStamp = 0,
    this.sourcePackage,
    this.videoFiles = const [],
    this.audioFiles = const [],
    this.danmakuXmlRef,
    this.danmakuPbRef,
    this.isDrmProtected = false,
    this.alreadyExists = false,
    this.selected = true,
    this.onlineStatus = OfficialCacheOnlineStatus.checking,
    this.onlineTitle,
    this.onlineOwnerName,
    this.onlineOwnerId,
    this.onlineCoverUrl,
    this.onlineDurationMs,
    this.onlineDanmakuCount,
  });

  final String id;
  final OfficialCacheSourceKind sourceKind;
  final OfficialCacheAccessMode accessMode;
  final OfficialCacheMediaKind mediaKind;

  final int avid;
  final String bvid;
  final int cid;
  final String title;
  final String? partTitle;
  final String coverUrl;
  final String? localCoverRef;
  final int? ownerId;
  final String? ownerName;
  final String? seasonId;
  final int? epId;
  final String? epIndex;
  final String? epIndexTitle;
  final String? epShowTitle;
  final String? epFrom;
  final int pageNumber;
  final int width;
  final int height;
  final int rotate;
  final int durationMs;
  final int danmakuCount;
  final int videoQualityCode;
  final int audioQualityCode;
  final String qualityDesc;
  final String typeTag;

  /// Matches `BiliDownloadEntryInfo.mediaType`: 1 = single MP4/BLV, 2 = DASH m4s.
  final int mediaType;
  final int timeCreateStamp;
  final int timeUpdateStamp;
  final String? sourcePackage;

  final List<OfficialCacheMediaFile> videoFiles;
  final List<OfficialCacheMediaFile> audioFiles;
  final String? danmakuXmlRef;
  final String? danmakuPbRef;

  bool isDrmProtected;
  bool alreadyExists;
  bool selected;
  OfficialCacheOnlineStatus onlineStatus;

  // Online-refreshed metadata (used when rebuilding links without re-downloading).
  String? onlineTitle;
  String? onlineOwnerName;
  int? onlineOwnerId;
  String? onlineCoverUrl;
  int? onlineDurationMs;
  int? onlineDanmakuCount;

  int get totalBytes {
    var sum = 0;
    for (final f in videoFiles) {
      sum += f.sizeBytes;
    }
    for (final f in audioFiles) {
      sum += f.sizeBytes;
    }
    return sum;
  }

  String get displayTitle {
    final t = (onlineTitle != null && onlineTitle!.isNotEmpty)
        ? onlineTitle!
        : title;
    if (partTitle != null && partTitle!.isNotEmpty && partTitle != t) {
      return '$t - $partTitle';
    }
    if (epShowTitle != null && epShowTitle!.isNotEmpty && epShowTitle != t) {
      return '$t - $epShowTitle';
    }
    return t;
  }

  String get effectiveCoverUrl =>
      (onlineCoverUrl != null && onlineCoverUrl!.isNotEmpty)
      ? onlineCoverUrl!
      : coverUrl;

  String? get effectiveOwnerName =>
      (onlineOwnerName != null && onlineOwnerName!.isNotEmpty)
      ? onlineOwnerName
      : ownerName;

  int? get effectiveOwnerId => onlineOwnerId ?? ownerId;

  int get effectiveDurationMs =>
      (onlineDurationMs != null && onlineDurationMs! > 0)
      ? onlineDurationMs!
      : durationMs;

  int get effectiveDanmakuCount => onlineDanmakuCount ?? danmakuCount;
}

class OfficialCacheEnv {
  const OfficialCacheEnv({
    this.androidInstalledPackages = const [],
    this.sdkInt = 0,
    this.shizukuInstalled = false,
    this.shizukuRunning = false,
    this.shizukuGranted = false,
    this.persistedSafUris = const [],
    this.desktopCandidateDirs = const [],
    this.uwpCandidateDirs = const [],
    this.hasDesktopOfficialClient = false,
    this.availableBytes = -1,
  });

  final List<String> androidInstalledPackages;
  final int sdkInt;
  final bool shizukuInstalled;
  final bool shizukuRunning;
  final bool shizukuGranted;
  final List<String> persistedSafUris;
  final List<String> desktopCandidateDirs;
  final List<String> uwpCandidateDirs;
  final bool hasDesktopOfficialClient;
  final int availableBytes;

  bool get hasAndroidOfficialApp => androidInstalledPackages.isNotEmpty;
  bool get hasDesktopCandidates =>
      desktopCandidateDirs.isNotEmpty || uwpCandidateDirs.isNotEmpty;
}

enum OfficialCacheCompareStatus {
  appNotInstalled,
  allAlreadySaved,
  hasMissingItems,
  readFailed,
  noOfficialCacheFound,
}

class OfficialCacheAutoCompareResult {
  const OfficialCacheAutoCompareResult({
    required this.status,
    required this.targetMediaKind,
    this.scanResult = const OfficialCacheScanResult(),
    this.otherKindMissingCount = 0,
    this.env = const OfficialCacheEnv(),
    this.errorMessage,
  });

  final OfficialCacheCompareStatus status;
  final OfficialCacheMediaKind targetMediaKind;
  final OfficialCacheScanResult scanResult;
  final int otherKindMissingCount;
  final OfficialCacheEnv env;
  final String? errorMessage;
}

class OfficialCacheScanResult {
  const OfficialCacheScanResult({
    this.items = const [],
    this.skippedDrmCount = 0,
    this.alreadyExistingCount = 0,
    this.existingVideoCount = 0,
    this.existingAudioCount = 0,
    this.missingOtherKindCount = 0,
    this.availableBytes = -1,
    this.sourceLabel = '',
  });

  final List<OfficialCacheItem> items;
  final int skippedDrmCount;
  final int alreadyExistingCount;
  final int existingVideoCount;
  final int existingAudioCount;
  final int missingOtherKindCount;
  final int availableBytes;
  final String sourceLabel;

  int get totalBytes {
    var sum = 0;
    for (final item in items) {
      sum += item.totalBytes;
    }
    return sum;
  }
}

class OfficialCacheMigrationProgress {
  const OfficialCacheMigrationProgress({
    required this.currentIndex,
    required this.totalCount,
    required this.currentTitle,
    required this.fraction,
  });

  final int currentIndex;
  final int totalCount;
  final String currentTitle;
  final double fraction;
}

class OfficialCacheMigrationSummary {
  const OfficialCacheMigrationSummary({
    this.migratedVideos = 0,
    this.migratedAudios = 0,
    this.onlineRelinked = 0,
    this.offlineArchived = 0,
    this.skipped = 0,
    this.failed = 0,
    this.cancelled = false,
  });

  final int migratedVideos;
  final int migratedAudios;
  final int onlineRelinked;
  final int offlineArchived;
  final int skipped;
  final int failed;
  final bool cancelled;

  int get totalMigrated => migratedVideos + migratedAudios;
}

class OfficialCacheTreeEntry {
  const OfficialCacheTreeEntry({
    required this.relativePath,
    required this.ref,
    required this.isDir,
    required this.sizeBytes,
  });

  final String relativePath;
  final String ref;
  final bool isDir;
  final int sizeBytes;
}
