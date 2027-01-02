import 'package:PiliPlus/pages/download/widgets/official_cache_migration_dialog.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'preview dialog supports top-left select all, bottom-left cancel, bottom-right confirm, tab reminder, and selective migration',
    (tester) async {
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
          OfficialCacheMediaFile(
            ref: 'a',
            relativePath: 'a.m4s',
            sizeBytes: 600 * 1024 * 1024,
          ),
        ],
      );
      final itemOffline = OfficialCacheItem(
        id: '2',
        sourceKind: OfficialCacheSourceKind.androidEntry,
        accessMode: OfficialCacheAccessMode.shizuku,
        mediaKind: OfficialCacheMediaKind.video,
        avid: 2,
        bvid: 'BV1offline',
        cid: 202,
        title: 'Removed Video',
        coverUrl: '',
        ownerName: 'Author B',
        onlineStatus: OfficialCacheOnlineStatus.offlineRemoved,
        videoFiles: const [
          OfficialCacheMediaFile(
            ref: 'b',
            relativePath: 'b.m4s',
            sizeBytes: 100 * 1024 * 1024,
          ),
        ],
      );

      final scan = OfficialCacheScanResult(
        items: [itemOnline, itemOffline],
        skippedDrmCount: 1,
        alreadyExistingCount: 2,
        availableBytes: 500 * 1024 * 1024,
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
                    targetMediaKind: OfficialCacheMediaKind.video,
                    autoProbeOnline: false,
                    onMigrateOverride: (selected, onProgress, isCancelled) async {
                      migrated = selected;
                      return OfficialCacheMigrationSummary(
                        migratedVideos: selected.length,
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

      expect(find.text('可迁移的官方缓存视频'), findsOneWidget);
      expect(find.textContaining('如需迁移缓存音频，请前往「缓存音频」界面'), findsOneWidget);
      expect(find.text('在线 · 重建关联'), findsOneWidget);
      expect(find.text('已下架 · 离线归档'), findsOneWidget);
      expect(find.textContaining('已跳过 1 项受 DRM 保护内容'), findsOneWidget);
      expect(find.textContaining('已跳过 2 项重复缓存'), findsOneWidget);
      expect(find.textContaining('当前可用空间不足'), findsOneWidget);

      // Verify bottom-left Cancel and bottom-right Confirm positions.
      final cancelRect = tester.getRect(find.text('取消'));
      final confirmRect = tester.getRect(find.text('确定'));
      expect(cancelRect.left, lessThan(confirmRect.left));

      // Verify top-left Select All checkbox starts checked.
      final selectAll = tester.widget<Checkbox>(
        find.byKey(const ValueKey('official_cache_select_all')),
      );
      expect(selectAll.value, isTrue);

      // Uncheck Select All -> Confirm disabled; re-check -> both checked again.
      await tester.tap(find.byKey(const ValueKey('official_cache_select_all')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Checkbox>(
          find.byKey(const ValueKey('official_cache_select_all')),
        ).value,
        isFalse,
      );
      await tester.tap(find.byKey(const ValueKey('official_cache_select_all')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Checkbox>(
          find.byKey(const ValueKey('official_cache_select_all')),
        ).value,
        isTrue,
      );

      // Uncheck first item -> only second item remains selected (100 MB <= 500 MB).
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('当前可用空间不足'), findsNothing);

      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();

      expect(migrated, isNotNull);
      expect(migrated!.length, 1);
      expect(migrated!.single.cid, 202);
      expect(find.text('迁移完成'), findsOneWidget);
      expect(find.textContaining('已迁移视频：1 项'), findsOneWidget);
    },
  );

  testWidgets('info dialog displays exact status texts', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () => showOfficialCacheInfoDialog(
                    context,
                    message: '未检测到本机安装哔哩哔哩官方APP。',
                  ),
                  child: const Text('NotInstalled'),
                ),
                ElevatedButton(
                  onPressed: () => showOfficialCacheInfoDialog(
                    context,
                    message: '官方APP的所有缓存视频、音频均在Pilibabel应用内保存了。',
                  ),
                  child: const Text('AllSaved'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('NotInstalled'));
    await tester.pumpAndSettle();
    expect(find.text('未检测到本机安装哔哩哔哩官方APP。'), findsOneWidget);
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('AllSaved'));
    await tester.pumpAndSettle();
    expect(find.text('官方APP的所有缓存视频、音频均在Pilibabel应用内保存了。'), findsOneWidget);
  });
}
