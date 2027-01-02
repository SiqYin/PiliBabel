import 'package:PiliPlus/pages/download/widgets/official_cache_migration_dialog.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('preview dialog supports checking, low-space warning, DRM notice, and selective migration', (
    tester,
  ) async {
    final itemOnline = OfficialCacheItem(
      id: '1',
      sourceKind: OfficialCacheSourceKind.desktopElectron,
      accessMode: OfficialCacheAccessMode.directFs,
      mediaKind: OfficialCacheMediaKind.video,
      avid: 1,
      bvid: 'BV1online',
      cid: 101,
      title: 'Online Video',
      coverUrl: '',
      ownerName: 'Author A',
      onlineStatus: OfficialCacheOnlineStatus.online,
      videoFiles: const [
        OfficialCacheMediaFile(ref: 'a', relativePath: 'a.m4s', sizeBytes: 600 * 1024 * 1024),
      ],
    );
    final itemOffline = OfficialCacheItem(
      id: '2',
      sourceKind: OfficialCacheSourceKind.androidEntry,
      accessMode: OfficialCacheAccessMode.shizuku,
      mediaKind: OfficialCacheMediaKind.audio,
      avid: 2,
      bvid: 'BV1offline',
      cid: 202,
      title: 'Removed Audio',
      coverUrl: '',
      ownerName: 'Author B',
      onlineStatus: OfficialCacheOnlineStatus.offlineRemoved,
      audioFiles: const [
        OfficialCacheMediaFile(ref: 'b', relativePath: 'b.m4s', sizeBytes: 100 * 1024 * 1024),
      ],
    );

    final scan = OfficialCacheScanResult(
      items: [itemOnline, itemOffline],
      skippedDrmCount: 1,
      alreadyExistingCount: 2,
      availableBytes: 500 * 1024 * 1024, // smaller than 700 MB -> triggers warning
    );

    List<OfficialCacheItem>? migrated;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                showOfficialCachePreviewDialog(
                  context,
                  initialScan: scan,
                  autoProbeOnline: false,
                  onMigrateOverride: (selected, onProgress, isCancelled) async {
                    migrated = selected;
                    return OfficialCacheMigrationSummary(
                      migratedAudios: selected.length,
                      offlineArchived: 1,
                    );
                  },
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('官方缓存迁移预览'), findsOneWidget);
    expect(find.text('在线 · 重建关联'), findsOneWidget);
    expect(find.text('已下架 · 离线归档'), findsOneWidget);
    expect(find.textContaining('已跳过 1 项受 DRM 保护内容'), findsOneWidget);
    expect(find.textContaining('已跳过 2 项重复缓存'), findsOneWidget);
    expect(find.textContaining('当前可用空间不足'), findsOneWidget);
    expect(find.text('开始迁移 (2)'), findsOneWidget);

    // Uncheck first item -> only second item remains selected.
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('开始迁移 (1)'), findsOneWidget);

    // Low space warning clears now (100 MB <= 500 MB).
    expect(find.textContaining('当前可用空间不足'), findsNothing);

    await tester.tap(find.text('开始迁移 (1)'));
    await tester.pumpAndSettle();

    expect(migrated, isNotNull);
    expect(migrated!.length, 1);
    expect(migrated!.single.cid, 202);
    expect(find.text('迁移完成'), findsOneWidget);
    expect(find.textContaining('已迁移音频：1 项'), findsOneWidget);
  });
}
