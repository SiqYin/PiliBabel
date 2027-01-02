import 'dart:convert' show jsonDecode, utf8;
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:PiliPlus/grpc/bilibili/community/service/dm/v1.pb.dart'
    show DanmakuElem, DmSegMobileReply;
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:fixnum/fixnum.dart' show Int64;

/// Returns true iff [bytes] begins with 9 ASCII `'0'` bytes (`0x30 * 9`),
/// the obfuscation prefix added by official Bilibili Electron desktop clients.
bool hasNineZeroPrefix(Uint8List bytes) {
  if (bytes.length < 9) return false;
  for (var i = 0; i < 9; i++) {
    if (bytes[i] != 0x30) return false;
  }
  return true;
}

bool _containsAsciiMarker(
  Uint8List bytes,
  int start,
  int end,
  List<int> marker,
) {
  final limit = end - marker.length;
  for (var i = start; i <= limit; i++) {
    var matched = true;
    for (var j = 0; j < marker.length; j++) {
      if (bytes[i + j] != marker[j]) {
        matched = false;
        break;
      }
    }
    if (matched) return true;
  }
  return false;
}

/// Checks the initial bytes of an MP4/M4S file for common CENC / DRM box markers.
bool looksLikeDrmProtectedHeader(Uint8List rawBytes) {
  if (rawBytes.length < 16) return false;
  final start = hasNineZeroPrefix(rawBytes) ? 9 : 0;
  final end = rawBytes.length < start + 65536 ? rawBytes.length : start + 65536;
  const markers = <List<int>>[
    [0x65, 0x6E, 0x63, 0x76], // encv
    [0x65, 0x6E, 0x63, 0x61], // enca
    [0x73, 0x69, 0x6E, 0x66], // sinf
    [0x70, 0x73, 0x73, 0x68], // pssh
  ];
  for (final marker in markers) {
    if (_containsAsciiMarker(rawBytes, start, end, marker)) {
      return true;
    }
  }
  return false;
}

/// Detects whether an MP4/M4S header describes a video (`vide`) or audio (`soun`) track.
OfficialCacheMediaKind? detectMp4TrackKind(Uint8List rawBytes) {
  if (rawBytes.length < 16) return null;
  final start = hasNineZeroPrefix(rawBytes) ? 9 : 0;
  final end = rawBytes.length < start + 65536 ? rawBytes.length : start + 65536;
  final hasVide = _containsAsciiMarker(
    rawBytes,
    start,
    end,
    const [0x76, 0x69, 0x64, 0x65], // vide
  );
  final hasSoun = _containsAsciiMarker(
    rawBytes,
    start,
    end,
    const [0x73, 0x6F, 0x75, 0x6E], // soun
  );
  if (hasVide && !hasSoun) return OfficialCacheMediaKind.video;
  if (hasSoun && !hasVide) return OfficialCacheMediaKind.audio;
  if (hasVide) return OfficialCacheMediaKind.video;
  return null;
}

String _decodeXmlEntities(String input) {
  if (!input.contains('&')) return input;
  return input.replaceAllMapped(
    RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|amp|lt|gt|quot|apos);'),
    (match) {
      final token = match.group(1)!;
      switch (token) {
        case 'amp':
          return '&';
        case 'lt':
          return '<';
        case 'gt':
          return '>';
        case 'quot':
          return '"';
        case 'apos':
          return "'";
        default:
          if (token.startsWith('#x')) {
            final code = int.tryParse(token.substring(2), radix: 16);
            if (code != null && code > 0) return String.fromCharCode(code);
          } else if (token.startsWith('#')) {
            final code = int.tryParse(token.substring(1));
            if (code != null && code > 0) return String.fromCharCode(code);
          }
          return match.group(0)!;
      }
    },
  );
}

final RegExp _danmakuTagPattern = RegExp(
  r'<d\s+[^>]*p="([^"]*)"[^>]*>([\s\S]*?)</d>',
  multiLine: true,
);

/// Converts official Bilibili `danmaku.xml` text into protobuf `danmaku.pb` bytes
/// compatible with PiliBabel's offline player & density trend bar.
Uint8List convertDanmakuXmlToPb(String xml) {
  final reply = DmSegMobileReply();
  for (final match in _danmakuTagPattern.allMatches(xml)) {
    final attr = match.group(1) ?? '';
    final rawText = match.group(2) ?? '';
    final parts = attr.split(',');
    if (parts.length < 4) continue;

    final timeSec = double.tryParse(parts[0]) ?? 0.0;
    final mode = int.tryParse(parts[1]) ?? 1;
    final fontsize = int.tryParse(parts[2]) ?? 25;
    final color = int.tryParse(parts[3]) ?? 0xFFFFFF;
    final ctime = parts.length > 4 ? (int.tryParse(parts[4]) ?? 0) : 0;
    final pool = parts.length > 5 ? (int.tryParse(parts[5]) ?? 0) : 0;
    final midHash = parts.length > 6 ? parts[6] : '';
    final idStr = parts.length > 7 ? parts[7] : '';
    final idVal = int.tryParse(idStr) ?? 0;
    final weight = parts.length > 8 ? (int.tryParse(parts[8]) ?? 0) : 0;
    final content = _decodeXmlEntities(rawText);

    reply.elems.add(
      DanmakuElem(
        id: Int64(idVal),
        idStr: idStr,
        progress: (timeSec * 1000).round().clamp(0, 0x7FFFFFFF),
        mode: mode,
        fontsize: fontsize,
        color: color,
        ctime: Int64(ctime),
        pool: pool,
        midHash: midHash,
        content: content,
        weight: weight,
      ),
    );
  }
  return reply.writeToBuffer();
}

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? fallback;
  return fallback;
}

int? _asNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

String _asString(dynamic v, [String fallback = '']) {
  if (v is String) return v;
  if (v == null) return fallback;
  return v.toString();
}

String _normalizeCoverUrl(String url) {
  if (url.isEmpty) return '';
  if (url.startsWith('http://')) return 'https://${url.substring(7)}';
  if (url.startsWith('//')) return 'https:$url';
  return url;
}

/// Tolerant parser for official Android Bilibili `entry.json`.
OfficialCacheItem? parseAndroidEntryJson({
  required String jsonText,
  required String entryDirRel,
  required List<OfficialCacheTreeEntry> filesUnderEntry,
  required OfficialCacheAccessMode accessMode,
  String? sourcePackage,
}) {
  final Map<String, dynamic> map;
  try {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map) return null;
    map = Map<String, dynamic>.from(decoded);
  } catch (_) {
    return null;
  }

  final pageData = map['page_data'] is Map
      ? Map<String, dynamic>.from(map['page_data'] as Map)
      : null;
  final source = map['source'] is Map
      ? Map<String, dynamic>.from(map['source'] as Map)
      : null;
  final ep = map['ep'] is Map
      ? Map<String, dynamic>.from(map['ep'] as Map)
      : null;

  final avid =
      _asInt(map['avid']) != 0
          ? _asInt(map['avid'])
          : (_asInt(source?['av_id']) != 0
                ? _asInt(source?['av_id'])
                : _asInt(ep?['av_id']));
  var bvid = _asString(map['bvid']);
  if (bvid.isEmpty) bvid = _asString(ep?['bvid']);
  if (bvid.isEmpty && avid > 0) {
    try {
      bvid = IdUtils.av2bv(avid);
    } catch (_) {}
  }

  final cid =
      _asInt(source?['cid']) != 0
          ? _asInt(source?['cid'])
          : _asInt(pageData?['cid']);
  if (cid <= 0) return null;

  final title = _asString(map['title']).trim().isNotEmpty
      ? _asString(map['title']).trim()
      : (_asString(pageData?['part']).trim().isNotEmpty
            ? _asString(pageData?['part']).trim()
            : 'BV$bvid');
  final rawTypeTag = _asString(map['type_tag']);
  final qualityCode =
      _asNullableInt(map['prefered_video_quality']) ??
      _asNullableInt(map['video_quality']) ??
      int.tryParse(rawTypeTag) ??
      64;
  final typeTag = rawTypeTag.isNotEmpty ? rawTypeTag : qualityCode.toString();

  final videos = <OfficialCacheMediaFile>[];
  final audios = <OfficialCacheMediaFile>[];
  String? danmakuXmlRef;
  String? danmakuPbRef;
  String? localCoverRef;

  for (final f in filesUnderEntry) {
    if (f.isDir) continue;
    final lower = f.relativePath.toLowerCase();
    final base = lower.split('/').last;
    if (base == 'danmaku.pb') {
      danmakuPbRef ??= f.ref;
    } else if (base == 'danmaku.xml') {
      danmakuXmlRef ??= f.ref;
    } else if (base == 'cover.jpg' ||
        base == 'cover.png' ||
        base == 'cover.webp') {
      localCoverRef ??= f.ref;
    } else if (base == 'video.m4s') {
      videos.add(
        OfficialCacheMediaFile(
          ref: f.ref,
          relativePath: f.relativePath,
          sizeBytes: f.sizeBytes,
        ),
      );
    } else if (base == 'audio.m4s') {
      audios.add(
        OfficialCacheMediaFile(
          ref: f.ref,
          relativePath: f.relativePath,
          sizeBytes: f.sizeBytes,
        ),
      );
    } else if (base.endsWith('.mp4') ||
        base.endsWith('.blv') ||
        base.endsWith('.flv')) {
      videos.add(
        OfficialCacheMediaFile(
          ref: f.ref,
          relativePath: f.relativePath,
          sizeBytes: f.sizeBytes,
        ),
      );
    }
  }

  videos.sort((a, b) => a.relativePath.compareTo(b.relativePath));
  if (videos.isEmpty && audios.isEmpty) return null;

  final isAudioOnly = videos.isEmpty && audios.isNotEmpty;
  final declaredMediaType = _asInt(map['media_type'], 2);
  final mediaType =
      videos.any((v) => v.relativePath.toLowerCase().endsWith('.m4s'))
      ? 2
      : (declaredMediaType == 1 || videos.isNotEmpty ? 1 : 2);

  final coverUrl = _normalizeCoverUrl(
    _asString(map['cover']).isNotEmpty
        ? _asString(map['cover'])
        : _asString(ep?['cover']),
  );

  return OfficialCacheItem(
    id: 'android_${sourcePackage ?? 'local'}_${entryDirRel}_$cid',
    sourceKind: OfficialCacheSourceKind.androidEntry,
    accessMode: accessMode,
    mediaKind: isAudioOnly
        ? OfficialCacheMediaKind.audio
        : OfficialCacheMediaKind.video,
    avid: avid,
    bvid: bvid,
    cid: cid,
    title: title,
    partTitle: _asString(pageData?['part']).trim().isEmpty
        ? null
        : _asString(pageData?['part']).trim(),
    coverUrl: coverUrl,
    localCoverRef: localCoverRef,
    ownerId: _asNullableInt(map['owner_id']),
    ownerName: _asString(map['owner_name']).trim().isEmpty
        ? null
        : _asString(map['owner_name']).trim(),
    seasonId: map['season_id']?.toString(),
    epId: _asNullableInt(ep?['episode_id']),
    epIndex: ep?['index']?.toString(),
    epIndexTitle: ep?['index_title']?.toString(),
    epShowTitle: ep?['show_title']?.toString(),
    epFrom: ep?['from']?.toString(),
    pageNumber: _asInt(pageData?['page'], 1),
    width: _asInt(ep?['width'], _asInt(pageData?['width'])),
    height: _asInt(ep?['height'], _asInt(pageData?['height'])),
    rotate: _asInt(ep?['rotate'], _asInt(pageData?['rotate'])),
    durationMs: _asInt(map['total_time_milli']),
    danmakuCount: _asInt(map['danmaku_count']),
    videoQualityCode: qualityCode,
    audioQualityCode: _asNullableInt(map['prefered_audio_quality']) ?? 30280,
    qualityDesc: _asString(map['quality_pithy_description']),
    typeTag: typeTag,
    mediaType: mediaType,
    timeCreateStamp: _asInt(map['time_create_stamp']),
    timeUpdateStamp: _asInt(map['time_update_stamp']),
    sourcePackage: sourcePackage,
    videoFiles: videos,
    audioFiles: audios,
    danmakuXmlRef: danmakuXmlRef,
    danmakuPbRef: danmakuPbRef,
  );
}

/// Parser for official Windows / Linux Electron `.videoInfo` JSON entries.
OfficialCacheItem? parseDesktopVideoInfoJson({
  required String jsonText,
  required String entryDirRel,
  required List<OfficialCacheTreeEntry> filesUnderEntry,
  required OfficialCacheAccessMode accessMode,
  Map<String, OfficialCacheMediaKind> m4sTrackHints = const {},
}) {
  final Map<String, dynamic> map;
  try {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map) return null;
    map = Map<String, dynamic>.from(decoded);
  } catch (_) {
    return null;
  }

  final cid = _asInt(map['cid']);
  if (cid <= 0) return null;
  final avid = _asInt(map['aid'], _asInt(map['avid']));
  var bvid = _asString(map['bvid']);
  if (bvid.isEmpty && avid > 0) {
    try {
      bvid = IdUtils.av2bv(avid);
    } catch (_) {}
  }

  final groupTitle = _asString(map['groupTitle']).trim();
  final rawTitle = _asString(map['title']).trim();
  final title = rawTitle.isNotEmpty
      ? rawTitle
      : (groupTitle.isNotEmpty ? groupTitle : 'BV$bvid');
  final durationRaw = _asInt(map['duration']);
  // Electron desktop stores duration in seconds in most versions; normalize to ms.
  final durationMs = durationRaw > 100000 ? durationRaw : durationRaw * 1000;
  final qualityCode = _asInt(map['qn'], 64);

  final videos = <OfficialCacheMediaFile>[];
  final audios = <OfficialCacheMediaFile>[];
  String? localCoverRef;
  String? danmakuXmlRef;
  String? danmakuPbRef;

  final m4sFiles = <OfficialCacheTreeEntry>[];
  for (final f in filesUnderEntry) {
    if (f.isDir) continue;
    final lower = f.relativePath.toLowerCase();
    final base = lower.split('/').last;
    if (base == 'danmaku.pb') {
      danmakuPbRef ??= f.ref;
    } else if (base.endsWith('.xml')) {
      danmakuXmlRef ??= f.ref;
    } else if (base == 'image.jpg' ||
        base == 'group.jpg' ||
        base == 'cover.jpg' ||
        base == 'image.png' ||
        base == 'group.png') {
      localCoverRef ??= f.ref;
    } else if (base.endsWith('.m4s')) {
      m4sFiles.add(f);
    }
  }

  // Classify desktop `.m4s` files using hdlr hint first, then naming convention
  // (`<cid>-1-302xx.m4s` is audio; otherwise larger file is video).
  final unclassified = <OfficialCacheTreeEntry>[];
  for (final f in m4sFiles) {
    final hint = m4sTrackHints[f.ref];
    final base = f.relativePath.toLowerCase().split('/').last;
    final mediaFile = OfficialCacheMediaFile(
      ref: f.ref,
      relativePath: f.relativePath,
      sizeBytes: f.sizeBytes,
      stripNineZeroHeader: true,
    );
    if (hint == OfficialCacheMediaKind.audio ||
        RegExp(r'-302\d+\.m4s$').hasMatch(base)) {
      audios.add(mediaFile);
    } else if (hint == OfficialCacheMediaKind.video ||
        RegExp(r'-300\d+\.m4s$|-301\d+\.m4s$').hasMatch(base)) {
      videos.add(mediaFile);
    } else {
      unclassified.add(f);
    }
  }
  if (unclassified.isNotEmpty) {
    unclassified.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    for (var i = 0; i < unclassified.length; i++) {
      final f = unclassified[i];
      final mf = OfficialCacheMediaFile(
        ref: f.ref,
        relativePath: f.relativePath,
        sizeBytes: f.sizeBytes,
        stripNineZeroHeader: true,
      );
      if (i == 0 && videos.isEmpty) {
        videos.add(mf);
      } else {
        audios.add(mf);
      }
    }
  }

  if (videos.isEmpty && audios.isEmpty) return null;
  final isAudioOnly = videos.isEmpty && audios.isNotEmpty;
  final coverUrl = _normalizeCoverUrl(
    _asString(map['coverPath']).startsWith('http')
        ? _asString(map['coverPath'])
        : _asString(map['coverUrl']),
  );

  return OfficialCacheItem(
    id: 'desktop_${entryDirRel}_$cid',
    sourceKind: OfficialCacheSourceKind.desktopElectron,
    accessMode: accessMode,
    mediaKind: isAudioOnly
        ? OfficialCacheMediaKind.audio
        : OfficialCacheMediaKind.video,
    avid: avid,
    bvid: bvid,
    cid: cid,
    title: groupTitle.isNotEmpty ? groupTitle : title,
    partTitle: groupTitle.isNotEmpty && title != groupTitle ? title : null,
    coverUrl: coverUrl,
    localCoverRef: localCoverRef,
    ownerId: _asNullableInt(map['uid']),
    ownerName: _asString(map['uname']).trim().isEmpty
        ? null
        : _asString(map['uname']).trim(),
    seasonId: map['seasonId']?.toString(),
    epId: _asNullableInt(map['epId']),
    pageNumber: _asInt(map['p'], 1),
    durationMs: durationMs,
    videoQualityCode: qualityCode,
    qualityDesc: _asString(map['qnDesc']),
    typeTag: qualityCode.toString(),
    mediaType: 2,
    timeCreateStamp: _asInt(map['createTime']) ~/ 1000,
    timeUpdateStamp: _asInt(map['updateTime']) ~/ 1000,
    videoFiles: videos,
    audioFiles: audios,
    danmakuXmlRef: danmakuXmlRef,
    danmakuPbRef: danmakuPbRef,
  );
}

/// Parser for legacy Windows UWP `.dvi` metadata files.
OfficialCacheItem? parseUwpDviJson({
  required String jsonText,
  required String entryDirRel,
  required List<OfficialCacheTreeEntry> filesUnderEntry,
}) {
  final Map<String, dynamic> map;
  try {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map) return null;
    map = Map<String, dynamic>.from(decoded);
  } catch (_) {
    return null;
  }

  final avid = _asInt(map['Aid'], _asInt(map['aid']));
  final cid = _asInt(map['Cid'], _asInt(map['cid']));
  if (cid <= 0) return null;
  var bvid = _asString(map['Bvid']);
  if (bvid.isEmpty && avid > 0) {
    try {
      bvid = IdUtils.av2bv(avid);
    } catch (_) {}
  }

  final title = _asString(map['Title'], _asString(map['title'], 'BV$bvid'));
  final partTitle = _asString(map['PartTitle'], _asString(map['EpisodeTitle']));
  final videos = <OfficialCacheMediaFile>[];
  String? danmakuXmlRef;
  String? localCoverRef;

  for (final f in filesUnderEntry) {
    if (f.isDir) continue;
    final lower = f.relativePath.toLowerCase();
    final base = lower.split('/').last;
    if (base.endsWith('.mp4') ||
        base.endsWith('.flv') ||
        base.endsWith('.blv')) {
      videos.add(
        OfficialCacheMediaFile(
          ref: f.ref,
          relativePath: f.relativePath,
          sizeBytes: f.sizeBytes,
        ),
      );
    } else if (base.endsWith('.xml')) {
      danmakuXmlRef ??= f.ref;
    } else if (base.endsWith('.jpg') || base.endsWith('.png')) {
      localCoverRef ??= f.ref;
    }
  }
  if (videos.isEmpty) return null;

  return OfficialCacheItem(
    id: 'uwp_${entryDirRel}_$cid',
    sourceKind: OfficialCacheSourceKind.windowsUwp,
    accessMode: OfficialCacheAccessMode.directFs,
    mediaKind: OfficialCacheMediaKind.video,
    avid: avid,
    bvid: bvid,
    cid: cid,
    title: title,
    partTitle: partTitle.isEmpty ? null : partTitle,
    coverUrl: _normalizeCoverUrl(_asString(map['Cover'])),
    localCoverRef: localCoverRef,
    ownerName: _asString(map['UpName']).isEmpty ? null : _asString(map['UpName']),
    durationMs: _asInt(map['TotalTime']) * 1000,
    videoQualityCode: _asInt(map['Quality'], 64),
    typeTag: _asInt(map['Quality'], 64).toString(),
    mediaType: 1,
    videoFiles: videos,
    danmakuXmlRef: danmakuXmlRef,
  );
}

/// Streams [src] to [dst] in 128 KB chunks, stripping a leading 9-byte `'0'`
/// prefix ONLY when requested and verified present.
Future<int> copyFileStreamWithOptionalStrip(
  File src,
  File dst, {
  bool stripNineZeroHeader = false,
}) async {
  final parent = dst.parent;
  if (!parent.existsSync()) {
    await parent.create(recursive: true);
  }
  final sink = dst.openWrite();
  var written = 0;
  var firstChunk = true;
  var pendingHeader = <int>[];
  try {
    await for (final chunk in src.openRead()) {
      if (firstChunk && stripNineZeroHeader) {
        if (pendingHeader.length + chunk.length < 9) {
          pendingHeader.addAll(chunk);
          continue;
        }
        final combined = pendingHeader.isEmpty
            ? Uint8List.fromList(chunk)
            : Uint8List.fromList([...pendingHeader, ...chunk]);
        pendingHeader.clear();
        firstChunk = false;
        final offset = hasNineZeroPrefix(combined) ? 9 : 0;
        final slice = offset == 0 ? combined : combined.sublist(offset);
        if (slice.isNotEmpty) {
          sink.add(slice);
          written += slice.length;
        }
        continue;
      }
      firstChunk = false;
      sink.add(chunk);
      written += chunk.length;
    }
    if (pendingHeader.isNotEmpty) {
      sink.add(pendingHeader);
      written += pendingHeader.length;
    }
    await sink.flush();
  } finally {
    await sink.close();
  }
  return written;
}

/// Reads up to [maxBytes] from [file] for header inspection.
Future<Uint8List> readFileHeaderBytes(File file, {int maxBytes = 65536}) async {
  if (!file.existsSync()) return Uint8List(0);
  final raf = await file.open();
  try {
    final len = await raf.length();
    final toRead = len < maxBytes ? len : maxBytes;
    return await raf.read(toRead);
  } finally {
    await raf.close();
  }
}

/// Safe UTF-8 read wrapper for local metadata files.
Future<String?> readFileTextSafe(File file, {int maxBytes = 8 * 1024 * 1024}) async {
  try {
    if (!file.existsSync()) return null;
    final len = await file.length();
    if (len > maxBytes) {
      final bytes = await readFileHeaderBytes(file, maxBytes: maxBytes);
      return utf8.decode(bytes, allowMalformed: true);
    }
    return await file.readAsString();
  } catch (_) {
    return null;
  }
}
