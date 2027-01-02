import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:io' show Directory, File;
import 'dart:typed_data';

import 'package:PiliPlus/grpc/bilibili/community/service/dm/v1.pb.dart'
    show DmSegMobileReply;
import 'package:PiliPlus/models_new/download/bili_download_entry_info.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_migration_service.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_parsers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;

void main() {
  test('hasNineZeroPrefix detects only exact 9 ASCII zero bytes', () {
    expect(
      hasNineZeroPrefix(Uint8List.fromList([...'000000000'.codeUnits, 1, 2, 3])),
      isTrue,
    );
    expect(
      hasNineZeroPrefix(Uint8List.fromList([...'00000000'.codeUnits, 1, 2, 3])),
      isFalse,
    );
    expect(hasNineZeroPrefix(Uint8List.fromList([0, 0, 0, 24, 102, 116, 121, 112])), isFalse);
  });

  test('looksLikeDrmProtectedHeader distinguishes CENC from clean MP4', () {
    final clean = Uint8List.fromList([
      ...'000000000'.codeUnits,
      ...'ftypiso5'.codeUnits,
      ...'hdlr'.codeUnits,
      ...'vide'.codeUnits,
    ]);
    final drm = Uint8List.fromList([
      ...'000000000'.codeUnits,
      ...'ftypiso5'.codeUnits,
      ...'pssh'.codeUnits,
      ...'sinf'.codeUnits,
    ]);
    expect(looksLikeDrmProtectedHeader(clean), isFalse);
    expect(looksLikeDrmProtectedHeader(drm), isTrue);
    expect(detectMp4TrackKind(clean), OfficialCacheMediaKind.video);

    final audioHeader = Uint8List.fromList([
      ...'ftypM4A '.codeUnits,
      ...'hdlr'.codeUnits,
      ...'soun'.codeUnits,
    ]);
    expect(detectMp4TrackKind(audioHeader), OfficialCacheMediaKind.audio);
  });

  test('convertDanmakuXmlToPb converts XML danmaku and decodes entities', () {
    const xml = '''
<?xml version="1.0" encoding="UTF-8"?><i>
<d p="12.5,1,25,16777215,1700000000,0,abc123,987654,10">Hello &amp; &lt;World&gt; &quot;Test&quot;</d>
<d p="25.0,5,25,16711680,1700000001,0,def456,987655,5">Top &#x2665;</d>
</i>''';
    final bytes = convertDanmakuXmlToPb(xml);
    expect(bytes, isNotEmpty);

    final parsed = DmSegMobileReply.fromBuffer(bytes);
    expect(parsed.elems.length, 2);
    expect(parsed.elems[0].progress, 12500);
    expect(parsed.elems[0].mode, 1);
    expect(parsed.elems[0].content, 'Hello & <World> "Test"');
    expect(parsed.elems[0].idStr, '987654');
    expect(parsed.elems[1].progress, 25000);
    expect(parsed.elems[1].mode, 5);
    expect(parsed.elems[1].content, 'Top ♥');
  });

  test('parseAndroidEntryJson tolerates legacy missing optional fields', () {
    const raw = '''
{
  "media_type": 2,
  "title": "Legacy Cached Video",
  "type_tag": "80",
  "cover": "http://i0.hdslb.com/bfs/archive/test.jpg",
  "total_time_milli": 180000,
  "avid": 170001,
  "page_data": {
    "cid": 279786,
    "page": 1,
    "part": "Part 1"
  }
}''';
    final item = parseAndroidEntryJson(
      jsonText: raw,
      entryDirRel: '170001/c_279786',
      filesUnderEntry: const [
        OfficialCacheTreeEntry(
          relativePath: '170001/c_279786/80/video.m4s',
          ref: '/tmp/video.m4s',
          isDir: false,
          sizeBytes: 4096,
        ),
        OfficialCacheTreeEntry(
          relativePath: '170001/c_279786/80/audio.m4s',
          ref: '/tmp/audio.m4s',
          isDir: false,
          sizeBytes: 1024,
        ),
        OfficialCacheTreeEntry(
          relativePath: '170001/c_279786/danmaku.xml',
          ref: '/tmp/danmaku.xml',
          isDir: false,
          sizeBytes: 512,
        ),
      ],
      accessMode: OfficialCacheAccessMode.directFs,
      sourcePackage: 'tv.danmaku.bili',
    );

    expect(item, isNotNull);
    expect(item!.bvid, isNotEmpty);
    expect(item.cid, 279786);
    expect(item.coverUrl, 'https://i0.hdslb.com/bfs/archive/test.jpg');
    expect(item.videoFiles.length, 1);
    expect(item.audioFiles.length, 1);
    expect(item.danmakuXmlRef, '/tmp/danmaku.xml');
  });

  test('parseUwpDviJson extracts video, danmaku, and cover metadata', () {
    const raw = '''
{"Aid": 123456, "Cid": 654321, "Title": "UWP Video", "UpName": "Tester", "TotalTime": 90, "Quality": 64}''';
    final item = parseUwpDviJson(
      jsonText: raw,
      entryDirRel: '123456/1',
      filesUnderEntry: const [
        OfficialCacheTreeEntry(
          relativePath: '123456/1/0.mp4',
          ref: 'C:/uwp/0.mp4',
          isDir: false,
          sizeBytes: 2048,
        ),
        OfficialCacheTreeEntry(
          relativePath: '123456/1/dm.xml',
          ref: 'C:/uwp/dm.xml',
          isDir: false,
          sizeBytes: 128,
        ),
        OfficialCacheTreeEntry(
          relativePath: '123456/1/cover.jpg',
          ref: 'C:/uwp/cover.jpg',
          isDir: false,
          sizeBytes: 64,
        ),
      ],
    );

    expect(item, isNotNull);
    expect(item!.sourceKind, OfficialCacheSourceKind.windowsUwp);
    expect(item.mediaType, 1);
    expect(item.durationMs, 90000);
    expect(item.ownerName, 'Tester');
    expect(item.localCoverRef, 'C:/uwp/cover.jpg');
  });

  test('end-to-end scan & migrate strips 9-byte desktop prefix and archives offline Android entry', () async {
    final tmp = await Directory.systemTemp.createTemp('pilibabel_migrate_test_');
    addTearDown(() async {
      if (tmp.existsSync()) await tmp.delete(recursive: true);
    });

    final srcRoot = Directory(path.join(tmp.path, 'src'));
    final dstRoot = Directory(path.join(tmp.path, 'dst'));
    await srcRoot.create(recursive: true);
    await dstRoot.create(recursive: true);

    // 1. Mock Windows Electron desktop entry with 9-byte '0' prefix.
    final deskDir = Directory(path.join(srcRoot.path, '9001'));
    await deskDir.create(recursive: true);
    await File(path.join(deskDir.path, '.videoInfo')).writeAsString(jsonEncode({
      'aid': 170001,
      'bvid': 'BV17x411w7KC',
      'cid': 9001,
      'groupTitle': 'Desktop Test Video',
      'title': 'P1',
      'duration': 42,
      'qn': 80,
      'qnDesc': '1080P',
      'uname': 'UpDesk',
      'uid': 77,
    }));
    final videoPayload = Uint8List.fromList([
      ...'000000000'.codeUnits,
      ...'ftypiso5'.codeUnits,
      ...'hdlr'.codeUnits,
      ...'vide'.codeUnits,
      ...List<int>.filled(64, 0x11),
    ]);
    final audioPayload = Uint8List.fromList([
      ...'000000000'.codeUnits,
      ...'ftypM4A '.codeUnits,
      ...'hdlr'.codeUnits,
      ...'soun'.codeUnits,
      ...List<int>.filled(32, 0x22),
    ]);
    await File(path.join(deskDir.path, '9001-1-30080.m4s')).writeAsBytes(videoPayload);
    await File(path.join(deskDir.path, '9001-1-30280.m4s')).writeAsBytes(audioPayload);
    await File(path.join(deskDir.path, 'image.jpg')).writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9]);

    // 2. Mock Android entry with danmaku.xml.
    final androidEntryDir = Directory(path.join(srcRoot.path, 'android', '100', 'c_200'));
    final androidMediaDir = Directory(path.join(androidEntryDir.path, '64'));
    await androidMediaDir.create(recursive: true);
    await File(path.join(androidEntryDir.path, 'entry.json')).writeAsString(jsonEncode({
      'media_type': 2,
      'title': 'Removed Android Video',
      'type_tag': '64',
      'cover': 'https://example.com/removed.jpg',
      'total_time_milli': 60000,
      'avid': 100,
      'bvid': 'BV1removed',
      'owner_name': 'OldAuthor',
      'page_data': {'cid': 200, 'page': 1, 'part': 'EP1'},
    }));
    await File(path.join(androidMediaDir.path, 'video.m4s')).writeAsBytes(
      Uint8List.fromList([...'ftypiso5'.codeUnits, ...'vide'.codeUnits]),
    );
    await File(path.join(androidMediaDir.path, 'audio.m4s')).writeAsBytes(
      Uint8List.fromList([...'ftypM4A '.codeUnits, ...'soun'.codeUnits]),
    );
    await File(path.join(androidEntryDir.path, 'danmaku.xml')).writeAsString(
      '<i><d p="1.5,1,25,16777215,1700000000,0,h1,1001,1">Offline DM</d></i>',
    );
    await File(path.join(androidEntryDir.path, 'cover.jpg')).writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9]);

    final scan = await OfficialCacheMigrationService.scanDirectory(
      rootRef: srcRoot.path,
      accessMode: OfficialCacheAccessMode.directFs,
      existingCidsOverride: const {},
    );
    expect(scan.items.length, 2);

    for (final item in scan.items) {
      item.onlineStatus = item.cid == 200
          ? OfficialCacheOnlineStatus.offlineRemoved
          : OfficialCacheOnlineStatus.online;
    }

    final summary = await OfficialCacheMigrationService.migrateSelected(
      scan.items,
      targetDownloadPath: dstRoot.path,
      reloadServices: false,
    );
    expect(summary.migratedVideos, 2);
    expect(summary.onlineRelinked, 1);
    expect(summary.offlineArchived, 1);
    expect(summary.failed, 0);

    // Verify 9-byte prefix stripped on desktop `.m4s`.
    final migratedDeskVideo = File(path.join(dstRoot.path, '170001', '9001', '80', 'video.m4s'));
    expect(migratedDeskVideo.existsSync(), isTrue);
    final strippedBytes = await migratedDeskVideo.readAsBytes();
    expect(hasNineZeroPrefix(strippedBytes), isFalse);
    expect(strippedBytes.length, videoPayload.length - 9);

    // Verify offline Android entry has danmaku.pb, cover.jpg, and offline archive flags.
    final migratedAndroidDir = path.join(dstRoot.path, '100', '200');
    final dmFile = File(path.join(migratedAndroidDir, 'danmaku.pb'));
    expect(dmFile.existsSync(), isTrue);
    final dm = DmSegMobileReply.fromBuffer(await dmFile.readAsBytes());
    expect(dm.elems.single.content, 'Offline DM');
    expect(File(path.join(migratedAndroidDir, 'cover.jpg')).existsSync(), isTrue);

    final entryJson = jsonDecode(
      await File(path.join(migratedAndroidDir, 'entry.json')).readAsString(),
    ) as Map<String, dynamic>;
    final entry = BiliDownloadEntryInfo.fromJson(entryJson);
    expect(entry.migratedFromOfficial, isTrue);
    expect(entry.isOfflineArchived, isTrue);
  });

  test('buildCompareResult scopes by video/audio and detects allAlreadySaved', () {
    final videoItem = OfficialCacheItem(
      id: 'v1',
      sourceKind: OfficialCacheSourceKind.desktopElectron,
      accessMode: OfficialCacheAccessMode.directFs,
      mediaKind: OfficialCacheMediaKind.video,
      avid: 1,
      bvid: 'BV1v',
      cid: 11,
      title: 'Video 1',
      coverUrl: '',
      selected: false,
    );
    final audioItem = OfficialCacheItem(
      id: 'a1',
      sourceKind: OfficialCacheSourceKind.desktopElectron,
      accessMode: OfficialCacheAccessMode.directFs,
      mediaKind: OfficialCacheMediaKind.audio,
      avid: 2,
      bvid: 'BV1a',
      cid: 22,
      title: 'Audio 1',
      coverUrl: '',
      selected: false,
    );

    final videoCmp = OfficialCacheMigrationService.buildCompareResult(
      allMissingItems: [videoItem, audioItem],
      targetMediaKind: OfficialCacheMediaKind.video,
      skippedDrmCount: 0,
      existingVideoCount: 0,
      existingAudioCount: 0,
      availableBytes: -1,
      sourceLabel: 'test',
    );
    expect(videoCmp.status, OfficialCacheCompareStatus.hasMissingItems);
    expect(videoCmp.scanResult.items.length, 1);
    expect(videoCmp.scanResult.items.single.cid, 11);
    expect(videoCmp.scanResult.items.single.selected, isTrue);
    expect(videoCmp.otherKindMissingCount, 1);

    final allSaved = OfficialCacheMigrationService.buildCompareResult(
      allMissingItems: const [],
      targetMediaKind: OfficialCacheMediaKind.video,
      skippedDrmCount: 0,
      existingVideoCount: 3,
      existingAudioCount: 2,
      availableBytes: -1,
      sourceLabel: 'test',
    );
    expect(allSaved.status, OfficialCacheCompareStatus.allAlreadySaved);
  });
}
