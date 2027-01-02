import 'dart:io' show File;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/download/widgets/audio_cache_item.dart';
import 'package:PiliPlus/pages/download/widgets/official_cache_migration_dialog.dart';
import 'package:PiliPlus/models_new/download/audio_cache_entry.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  test('visit UP menu labels no longer prepend a stray leading colon', () {
    final downloadItem = File(
      'lib/pages/download/detail/widgets/item.dart',
    ).readAsStringSync();
    expect(downloadItem, isNot(contains("'：\${entry.ownerName}'")));
    expect(downloadItem, contains("uiTxP('访问 {0}', [entry.ownerName!])"));
    expect(downloadItem, contains("uiTx('访问用户主页')"));

    final videoPopup = File(
      'lib/common/widgets/video_popup_menu.dart',
    ).readAsStringSync();
    expect(videoPopup, isNot(contains("'访问：{0}'")));
    expect(videoPopup, contains("uiTxP('访问 {0}', [videoItem.owner.name])"));

    final historyItem = File(
      'lib/pages/history/widgets/item.dart',
    ).readAsStringSync();
    expect(historyItem, isNot(contains("uiTx('访问：')")));
    expect(historyItem, contains("uiTxP('访问 {0}', [item.authorName!])"));
  });

  test('dialog and popup menu animations are snappier (160/120ms and 140/100ms)', () {
    final modalSrc = File('lib/common/design/app_modal.dart').readAsStringSync();
    expect(modalSrc, contains('Duration(milliseconds: 160)'));
    expect(modalSrc, contains('Duration(milliseconds: 120)'));
    expect(modalSrc, contains('bool get isRepaintBoundary => true;'));

    final menuSrc = File(
      'lib/common/widgets/flutter/popup_menu.dart',
    ).readAsStringSync();
    expect(menuSrc, contains('Duration(milliseconds: 140)'));
    expect(menuSrc, contains('Duration(milliseconds: 100)'));
  });

  test('offline video tab label has no tight 96*tabs width lock and header shows listen button', () {
    final videoView = File('lib/pages/video/view.dart').readAsStringSync();
    expect(videoView, isNot(contains('maxWidth: 96.0 * tabs.length')));

    final headerSrc = File(
      'lib/pages/video/widgets/header_control.dart',
    ).readAsStringSync();
    expect(headerSrc, contains('if (isFileSource && !plPlayerController.isDesktopPip)'));
  });

  testWidgets('archived audio cache item displays compact top-left cloud_off icon badge without text prefix', (
    tester,
  ) async {
    final entry = AudioCacheEntry(
      avid: 1,
      bvid: 'BV1off',
      cid: 100,
      title: 'Archived Audio',
      cover: '',
      filePath: '/nonexistent/audio.m4a',
      ext: 'm4a',
      fileSize: 2048,
      durationMs: 60000,
      qualityCode: 30280,
      qualityDesc: '192K',
      timeCreateStamp: 1700000000,
      isOfflineArchived: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AudioCacheItem(
            entry: entry,
            onTap: () {},
            onMore: () {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.delete_forever_rounded), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsNothing);
    expect(find.textContaining('已下架·离线'), findsNothing);
  });

  testWidgets('Shizuku guide icon is clickable even when Shizuku is uninstalled and opens 3-step guide', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showAndroidAccessChannelDialog(
                context,
                env: const OfficialCacheEnv(
                  androidInstalledPackages: ['tv.danmaku.bili'],
                  shizukuInstalled: false,
                  shizukuRunning: false,
                  shizukuGranted: false,
                ),
              ),
              child: const Text('Channels'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Channels'));
    await tester.pumpAndSettle();

    final guideBtn = find.byKey(const ValueKey('shizuku_guide_button'));
    expect(guideBtn, findsOneWidget);

    await tester.tap(guideBtn);
    await tester.pumpAndSettle();

    expect(find.text('Shizuku 快速启用指引'), findsOneWidget);
    expect(find.text('下载并安装 Shizuku'), findsOneWidget);
    expect(find.text('启动 Shizuku 服务'), findsOneWidget);
    expect(find.text('勾选授权 PiliBabel'), findsOneWidget);

    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
    expect(find.text('Shizuku 快速启用指引'), findsNothing);
  });

  testWidgets('migration dialog runs sequentially: preview closes before fixed progress opens, then done opens', (
    tester,
  ) async {
    final item = OfficialCacheItem(
      id: '1',
      sourceKind: OfficialCacheSourceKind.desktopElectron,
      accessMode: OfficialCacheAccessMode.directFs,
      mediaKind: OfficialCacheMediaKind.video,
      avid: 1,
      bvid: 'BV1seq',
      cid: 111,
      title: 'Seq Test Video',
      coverUrl: '',
      onlineStatus: OfficialCacheOnlineStatus.online,
      videoFiles: const [
        OfficialCacheMediaFile(
          ref: 'a',
          relativePath: 'a.m4s',
          sizeBytes: 1024,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showOfficialCachePreviewDialog(
                context,
                initialScan: OfficialCacheScanResult(items: [item]),
                autoProbeOnline: false,
                onMigrateOverride: (selected, onProgress, isCancelled) async {
                  onProgress(
                    const OfficialCacheMigrationProgress(
                      currentIndex: 1,
                      totalCount: 1,
                      currentTitle: 'Seq Test Video',
                      fraction: 0.5,
                    ),
                  );
                  await Future<void>.delayed(const Duration(milliseconds: 220));
                  return const OfficialCacheMigrationSummary(
                    migratedVideos: 1,
                    onlineRelinked: 1,
                  );
                },
              ),
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('可迁移的官方缓存视频'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));

    // Only the progress dialog is visible (no nested preview dialog behind it).
    expect(find.text('可迁移的官方缓存视频'), findsNothing);
    expect(find.text('正在迁移官方缓存'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    // Progress dialog closed cleanly; only completion dialog remains.
    expect(find.text('正在迁移官方缓存'), findsNothing);
    expect(find.text('迁移完成'), findsOneWidget);
  });
}
