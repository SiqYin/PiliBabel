import 'dart:async';
import 'dart:io' show File, Platform;

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_bridge.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_migration_service.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

String formatMigrationBytes(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var idx = 0;
  while (size >= 1024 && idx < units.length - 1) {
    size /= 1024;
    idx++;
  }
  return '${size.toStringAsFixed(size >= 100 || idx == 0 ? 0 : 1)} ${units[idx]}';
}

Future<void> _showReadingDialog(BuildContext context) {
  return showExpressiveDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text(uiTx('正在读取')),
      content: Row(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(uiTx('正在检测哔哩哔哩官方客户端缓存并与 PiliBabel 比对...')),
          ),
        ],
      ),
    ),
  );
}

Future<void> showOfficialCacheInfoDialog(
  BuildContext context, {
  required String message,
  String? title,
}) {
  return showExpressiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: title != null ? Text(title) : null,
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
}

/// Orchestrates the exact cache migration flow:
/// - Manual top-right button: immediately shows "正在读取", auto-detects official
///   Bilibili caches, compares against PiliBabel (scoped by [targetMediaKind]),
///   shows exact status messages, opens checkable preview (all checked by default)
///   when missing items exist, and falls back to the 3-method manual selector ONLY
///   when automatic reading fails.
/// - Auto-prompt on entering `DownloadPage`: silently checks availability before
///   asking the user.
Future<void> launchOfficialCacheMigrationFlow(
  BuildContext context, {
  OfficialCacheMediaKind targetMediaKind = OfficialCacheMediaKind.video,
  bool isAutoPrompt = false,
}) async {
  if (isAutoPrompt) {
    final env = await OfficialCacheBridge.detectEnvironment();
    if (!context.mounted) return;
    if (Platform.isAndroid) {
      if (!env.hasAndroidOfficialApp && env.persistedSafUris.isEmpty) return;
      final proceed = await showOfficialCacheAutoPromptDialog(
        context,
        subtitle: uiTx(
          '检测到本机已安装哔哩哔哩官方客户端，是否检测并比对可迁移到 PiliBabel 的缓存？（不会删除官方原缓存）',
        ),
        confirmLabel: uiTx('确定'),
      );
      if (!proceed || !context.mounted) return;
    } else {
      if (!env.hasDesktopOfficialClient) return;
      final compare = await OfficialCacheMigrationService.autoDetectAndCompare(
        targetMediaKind: targetMediaKind,
      );
      if (!context.mounted) return;
      if (compare.status != OfficialCacheCompareStatus.hasMissingItems) return;
      final proceed = await showOfficialCacheAutoPromptDialog(
        context,
        subtitle: uiTxP(
          '检测到 {0} 条官方缓存尚未在 PiliBabel 保存（约 {1}），是否打开清单选择迁移？（不会删除官方原缓存）',
          [
            compare.scanResult.items.length,
            formatMigrationBytes(compare.scanResult.totalBytes),
          ],
        ),
        confirmLabel: uiTx('确定'),
      );
      if (!proceed || !context.mounted) return;
      await showOfficialCachePreviewDialog(
        context,
        initialScan: compare.scanResult,
        targetMediaKind: targetMediaKind,
        onChangeFolder: () => _manualPickAndScan(
          context,
          compare.env,
          targetMediaKind: targetMediaKind,
        ),
      );
      return;
    }
  }

  // Manual top-right button flow: always show "正在读取" and auto-compare first.
  unawaited(_showReadingDialog(context));
  OfficialCacheAutoCompareResult compare;
  try {
    compare = await OfficialCacheMigrationService.autoDetectAndCompare(
      targetMediaKind: targetMediaKind,
    );
  } finally {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
  if (!context.mounted) return;

  await _handleCompareResult(
    context,
    compare: compare,
    targetMediaKind: targetMediaKind,
  );
}

Future<void> _handleCompareResult(
  BuildContext context, {
  required OfficialCacheAutoCompareResult compare,
  required OfficialCacheMediaKind targetMediaKind,
}) async {
  switch (compare.status) {
    case OfficialCacheCompareStatus.appNotInstalled:
      await showOfficialCacheInfoDialog(
        context,
        title: uiTx('官方缓存检测'),
        message: uiTx('未检测到本机安装哔哩哔哩官方APP。'),
      );
    case OfficialCacheCompareStatus.allAlreadySaved:
      await showOfficialCacheInfoDialog(
        context,
        title: uiTx('官方缓存检测'),
        message: uiTx('官方APP的所有缓存视频、音频均在Pilibabel应用内保存了。'),
      );
    case OfficialCacheCompareStatus.noOfficialCacheFound:
      final msg = compare.otherKindMissingCount > 0
          ? (targetMediaKind == OfficialCacheMediaKind.video
                ? uiTx('当前仅检测缓存视频；未发现未保存的视频缓存。如需迁移缓存音频，请前往「缓存音频」界面。')
                : uiTx('当前仅检测缓存音频；未发现未保存的音频缓存。如需迁移缓存视频，请前往「缓存视频」界面。'))
          : uiTx('未在哔哩哔哩官方APP中检测到可迁移的缓存内容。');
      await showOfficialCacheInfoDialog(
        context,
        title: uiTx('官方缓存检测'),
        message: msg,
      );
    case OfficialCacheCompareStatus.hasMissingItems:
      await showOfficialCachePreviewDialog(
        context,
        initialScan: compare.scanResult,
        targetMediaKind: targetMediaKind,
        onChangeFolder: () => _manualPickAndScan(
          context,
          compare.env,
          targetMediaKind: targetMediaKind,
        ),
      );
    case OfficialCacheCompareStatus.readFailed:
      // ONLY when automatic reading fails, present manual channel selection.
      final fallbackScan = await _manualPickAndScan(
        context,
        compare.env,
        targetMediaKind: targetMediaKind,
      );
      if (fallbackScan == null || !context.mounted) return;
      final reCompared = OfficialCacheMigrationService.buildCompareResult(
        allMissingItems: fallbackScan.items,
        targetMediaKind: targetMediaKind,
        skippedDrmCount: fallbackScan.skippedDrmCount,
        existingVideoCount: fallbackScan.existingVideoCount,
        existingAudioCount: fallbackScan.existingAudioCount,
        availableBytes: fallbackScan.availableBytes,
        sourceLabel: fallbackScan.sourceLabel,
        env: compare.env,
      );
      await _handleCompareResult(
        context,
        compare: reCompared,
        targetMediaKind: targetMediaKind,
      );
  }
}

Future<OfficialCacheScanResult?> _manualPickAndScan(
  BuildContext context,
  OfficialCacheEnv env, {
  required OfficialCacheMediaKind targetMediaKind,
}) async {
  if (!Platform.isAndroid) {
    final picked = await FilePicker.getDirectoryPath();
    if (picked == null || picked.isEmpty || !context.mounted) return null;
    unawaited(_showReadingDialog(context));
    try {
      return await OfficialCacheMigrationService.scanDirectory(
        rootRef: picked,
        accessMode: OfficialCacheAccessMode.directFs,
      );
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  final channel = await showAndroidAccessChannelDialog(context, env: env);
  if (channel == null || !context.mounted) return null;

  if (channel == AndroidAccessChoice.shizuku) {
    final granted = env.shizukuGranted
        ? true
        : await OfficialCacheBridge.requestShizukuPermission();
    if (!granted) {
      SmartDialog.showToast(uiTx('未获得 Shizuku 授权，请改用 SAF 或公共目录导入'));
      return null;
    }
    final pkg = env.androidInstalledPackages.isNotEmpty
        ? env.androidInstalledPackages.first
        : 'tv.danmaku.bili';
    if (!context.mounted) return null;
    unawaited(_showReadingDialog(context));
    try {
      return await OfficialCacheMigrationService.scanViaShizuku(pkg);
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  final initialPkg = channel == AndroidAccessChoice.safOfficial &&
          env.androidInstalledPackages.isNotEmpty
      ? env.androidInstalledPackages.first
      : null;
  final uri = await OfficialCacheBridge.pickSafTree(initialPackage: initialPkg);
  if (uri == null || uri.isEmpty || !context.mounted) return null;
  unawaited(_showReadingDialog(context));
  try {
    return await OfficialCacheMigrationService.scanViaSaf(
      uri,
      sourcePackage: initialPkg,
    );
  } finally {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
}

Future<bool> showOfficialCacheAutoPromptDialog(
  BuildContext context, {
  required String subtitle,
  required String confirmLabel,
}) async {
  final res = await showExpressiveDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.drive_file_move_outline),
      title: Text(uiTx('检测到哔哩哔哩官方缓存')),
      content: Text(subtitle),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                unawaited(Pref.setOfficialCacheMigrationPromptDismissed(true));
                Navigator.of(ctx).pop('dismiss');
              },
              child: Text(uiTx('不再提示')),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('later'),
              child: Text(uiTx('取消')),
            ),
          ],
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop('go'),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return res == 'go';
}

enum AndroidAccessChoice { shizuku, safOfficial, safPublic }

Future<AndroidAccessChoice?> showAndroidAccessChannelDialog(
  BuildContext context, {
  required OfficialCacheEnv env,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  final shizukuStatusText = env.shizukuGranted
      ? uiTx('已授权 · 可直接读取 Android/data')
      : env.shizukuRunning
      ? uiTx('运行中 · 点击申请授权并直读')
      : env.shizukuInstalled
      ? uiTx('已安装但未启动，请先在 Shizuku 中启动服务')
      : uiTx('未安装 Shizuku（可选进阶通道）');

  return showExpressiveDialog<AndroidAccessChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(uiTx('读取失败，请选择手动读取方式')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.bolt_rounded,
                color: env.shizukuGranted
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text(uiTx('使用 Shizuku 直接读取')),
              subtitle: Text(shizukuStatusText),
              enabled: env.shizukuRunning || env.shizukuGranted,
              onTap: () => Navigator.of(ctx).pop(AndroidAccessChoice.shizuku),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.folder_open_rounded),
              title: Text(uiTx('授权官方缓存目录（SAF）')),
              subtitle: Text(
                uiTx('尝试直接跳转到 Android/data/官方包名/download 授权读取'),
              ),
              onTap: () =>
                  Navigator.of(ctx).pop(AndroidAccessChoice.safOfficial),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.create_new_folder_outlined),
              title: Text(uiTx('从公共目录 / 自定义文件夹导入')),
              subtitle: Text(
                uiTx(
                  'Android 13–16 若系统拦截 Android/data，可先用文件管理器把官方 download 文件夹复制到 Download 目录再在此选中',
                ),
              ),
              onTap: () =>
                  Navigator.of(ctx).pop(AndroidAccessChoice.safPublic),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.start,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(uiTx('取消')),
        ),
      ],
    ),
  );
}

enum _PreviewStage { preview, migrating, done }

/// Checkable scan preview dialog with tab-scoped reminder, top-left Select All
/// checkbox (checked by default), bottom-left Cancel, bottom-right Confirm,
/// live online/offline probing, disk-space warnings, and frosted-glass motion.
Future<OfficialCacheMigrationSummary?> showOfficialCachePreviewDialog(
  BuildContext context, {
  required OfficialCacheScanResult initialScan,
  OfficialCacheMediaKind targetMediaKind = OfficialCacheMediaKind.video,
  Future<OfficialCacheScanResult?> Function()? onChangeFolder,
  Future<OfficialCacheMigrationSummary> Function(
    List<OfficialCacheItem> selected,
    ValueChanged<OfficialCacheMigrationProgress> onProgress,
    bool Function() isCancelled,
  )?
  onMigrateOverride,
  bool autoProbeOnline = true,
}) {
  return showExpressiveDialog<OfficialCacheMigrationSummary>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OfficialCachePreviewDialog(
      initialScan: initialScan,
      targetMediaKind: targetMediaKind,
      onChangeFolder: onChangeFolder,
      onMigrateOverride: onMigrateOverride,
      autoProbeOnline: autoProbeOnline,
    ),
  );
}

class _OfficialCachePreviewDialog extends StatefulWidget {
  const _OfficialCachePreviewDialog({
    required this.initialScan,
    required this.targetMediaKind,
    this.onChangeFolder,
    this.onMigrateOverride,
    this.autoProbeOnline = true,
  });

  final OfficialCacheScanResult initialScan;
  final OfficialCacheMediaKind targetMediaKind;
  final Future<OfficialCacheScanResult?> Function()? onChangeFolder;
  final Future<OfficialCacheMigrationSummary> Function(
    List<OfficialCacheItem> selected,
    ValueChanged<OfficialCacheMigrationProgress> onProgress,
    bool Function() isCancelled,
  )?
  onMigrateOverride;
  final bool autoProbeOnline;

  @override
  State<_OfficialCachePreviewDialog> createState() =>
      _OfficialCachePreviewDialogState();
}

class _OfficialCachePreviewDialogState
    extends State<_OfficialCachePreviewDialog> {
  late OfficialCacheScanResult _scan;
  _PreviewStage _stage = _PreviewStage.preview;
  bool _cancelled = false;
  OfficialCacheMigrationProgress? _progress;
  OfficialCacheMigrationSummary? _summary;

  @override
  void initState() {
    super.initState();
    // Ensure every missing official entry starts checked by default.
    _scan = widget.initialScan;
    if (widget.autoProbeOnline && _scan.items.isNotEmpty) {
      unawaited(
        OfficialCacheMigrationService.probeOnlineStatuses(
          _scan.items,
          onUpdate: () {
            if (mounted && _stage == _PreviewStage.preview) {
              setState(() {});
            }
          },
          isCancelled: () => !mounted || _stage != _PreviewStage.preview,
        ),
      );
    }
  }

  List<OfficialCacheItem> get _selectedItems =>
      _scan.items.where((e) => e.selected).toList();

  int get _selectedBytes {
    var sum = 0;
    for (final item in _scan.items) {
      if (item.selected) sum += item.totalBytes;
    }
    return sum;
  }

  bool? get _selectAllValue {
    if (_scan.items.isEmpty) return false;
    final count = _selectedItems.length;
    if (count == 0) return false;
    if (count == _scan.items.length) return true;
    return null;
  }

  Future<void> _startMigration() async {
    final selected = _selectedItems;
    if (selected.isEmpty) return;
    setState(() {
      _stage = _PreviewStage.migrating;
      _cancelled = false;
      _progress = OfficialCacheMigrationProgress(
        currentIndex: 1,
        totalCount: selected.length,
        currentTitle: selected.first.displayTitle,
        fraction: 0,
      );
    });

    void handleProgress(OfficialCacheMigrationProgress p) {
      if (mounted) setState(() => _progress = p);
    }

    final summary = widget.onMigrateOverride != null
        ? await widget.onMigrateOverride!(
            selected,
            handleProgress,
            () => _cancelled,
          )
        : await OfficialCacheMigrationService.migrateSelected(
            selected,
            onProgress: handleProgress,
            isCancelled: () => _cancelled,
          );

    if (!mounted) return;
    setState(() {
      _summary = summary;
      _stage = _PreviewStage.done;
    });
  }

  Future<void> _changeFolder() async {
    if (widget.onChangeFolder == null) return;
    final next = await widget.onChangeFolder!();
    if (!mounted || next == null) return;
    setState(() => _scan = next);
    if (widget.autoProbeOnline && _scan.items.isNotEmpty) {
      unawaited(
        OfficialCacheMigrationService.probeOnlineStatuses(
          _scan.items,
          onUpdate: () {
            if (mounted && _stage == _PreviewStage.preview) {
              setState(() {});
            }
          },
          isCancelled: () => !mounted || _stage != _PreviewStage.preview,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_stage) {
      _PreviewStage.preview => _buildPreview(context),
      _PreviewStage.migrating => _buildProgress(context),
      _PreviewStage.done => _buildDone(context),
    };
  }

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final selectedCount = _selectedItems.length;
    final selectedBytes = _selectedBytes;
    final lowSpace =
        _scan.availableBytes > 0 && selectedBytes > _scan.availableBytes;
    final isAudio = widget.targetMediaKind == OfficialCacheMediaKind.audio;
    final reminderText = isAudio
        ? uiTx('当前仅检测缓存音频；如需迁移缓存视频，请前往「缓存视频」界面。')
        : uiTx('当前仅检测缓存视频；如需迁移缓存音频，请前往「缓存音频」界面。');

    return AlertDialog(
      title: Text(
        isAudio ? uiTx('可迁移的官方缓存音频') : uiTx('可迁移的官方缓存视频'),
      ),
      contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      content: SizedBox(
        width: 520,
        height: 450,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: cs.onSecondaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      reminderText,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  uiTxP('已选 {0}/{1} 项', [selectedCount, _scan.items.length]),
                  style: theme.textTheme.labelLarge,
                ),
                Text(
                  uiTxP('预计占用 {0}', [formatMigrationBytes(selectedBytes)]),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: lowSpace ? cs.error : cs.onSurfaceVariant,
                  ),
                ),
                if (_scan.availableBytes >= 0)
                  Text(
                    uiTxP('可用空间 {0}', [
                      formatMigrationBytes(_scan.availableBytes),
                    ]),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: lowSpace ? cs.error : cs.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (lowSpace) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: cs.onErrorContainer,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        uiTx('当前可用空间不足，建议减少勾选项后分批迁移'),
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_scan.skippedDrmCount > 0 || _scan.alreadyExistingCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                [
                  if (_scan.alreadyExistingCount > 0)
                    uiTxP('已跳过 {0} 项重复缓存', [_scan.alreadyExistingCount]),
                  if (_scan.skippedDrmCount > 0)
                    uiTxP('已跳过 {0} 项受 DRM 保护内容', [_scan.skippedDrmCount]),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: cs.outline),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _scan.items.isEmpty
                      ? null
                      : () => setState(() {
                          final nextChecked = _selectedItems.length < _scan.items.length;
                          for (final item in _scan.items) {
                            item.selected = nextChecked;
                          }
                        }),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        key: const ValueKey('official_cache_select_all'),
                        tristate: true,
                        value: _selectAllValue,
                        visualDensity: VisualDensity.compact,
                        onChanged: _scan.items.isEmpty
                            ? null
                            : (_) => setState(() {
                                final nextChecked =
                                    _selectedItems.length < _scan.items.length;
                                for (final item in _scan.items) {
                                  item.selected = nextChecked;
                                }
                              }),
                      ),
                      Text(
                        uiTx('全选'),
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.onChangeFolder != null)
                  TextButton.icon(
                    onPressed: _changeFolder,
                    icon: const Icon(Icons.folder_open_rounded, size: 16),
                    label: Text(uiTx('更换目录')),
                  ),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: _scan.items.isEmpty
                  ? Center(
                      child: Text(
                        uiTx('没有可迁移的新增缓存条目'),
                        style: TextStyle(color: cs.outline),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _scan.items.length,
                      itemBuilder: (ctx, i) =>
                          _buildItemRow(ctx, _scan.items[i]),
                    ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(uiTx('取消')),
        ),
        FilledButton(
          onPressed: selectedCount == 0 ? null : _startMigration,
          child: Text(uiTx('确定')),
        ),
      ],
    );
  }

  Widget _buildItemRow(BuildContext context, OfficialCacheItem item) {
    final cs = Theme.of(context).colorScheme;
    final statusChip = switch (item.onlineStatus) {
      OfficialCacheOnlineStatus.checking => (
        label: uiTx('检测中...'),
        bg: cs.surfaceContainerHighest,
        fg: cs.onSurfaceVariant,
      ),
      OfficialCacheOnlineStatus.online => (
        label: uiTx('在线 · 重建关联'),
        bg: cs.primaryContainer,
        fg: cs.onPrimaryContainer,
      ),
      OfficialCacheOnlineStatus.offlineRemoved => (
        label: uiTx('已下架 · 离线归档'),
        bg: cs.tertiaryContainer,
        fg: cs.onTertiaryContainer,
      ),
    };

    Widget thumb;
    if (item.localCoverRef != null &&
        item.accessMode == OfficialCacheAccessMode.directFs &&
        File(item.localCoverRef!).existsSync()) {
      thumb = Image.file(
        File(item.localCoverRef!),
        width: 72,
        height: 45,
        fit: BoxFit.cover,
      );
    } else if (item.effectiveCoverUrl.isNotEmpty) {
      thumb = NetworkImgLayer(
        src: item.effectiveCoverUrl,
        width: 72,
        height: 45,
      );
    } else {
      thumb = Container(
        width: 72,
        height: 45,
        color: cs.surfaceContainerHighest,
        child: Icon(
          item.mediaKind == OfficialCacheMediaKind.audio
              ? Icons.audiotrack_rounded
              : Icons.movie_outlined,
          size: 20,
          color: cs.outline,
        ),
      );
    }

    return CheckboxListTile(
      value: item.selected,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      onChanged: (v) => setState(() => item.selected = v ?? false),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(5), child: thumb),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.displayTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, height: 1.25),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: statusChip.bg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusChip.label,
                        style: TextStyle(fontSize: 10, color: statusChip.fg),
                      ),
                    ),
                    Text(
                      item.mediaKind == OfficialCacheMediaKind.audio
                          ? uiTx('音频')
                          : uiTx('视频'),
                      style: TextStyle(fontSize: 11, color: cs.outline),
                    ),
                    Text(
                      formatMigrationBytes(item.totalBytes),
                      style: TextStyle(fontSize: 11, color: cs.outline),
                    ),
                    if (item.effectiveOwnerName != null)
                      Text(
                        item.effectiveOwnerName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: cs.outline),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgress(BuildContext context) {
    final p = _progress;
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(uiTx('正在迁移官方缓存')),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (p != null) ...[
              Text(
                uiTxP('正在迁移 ({0}/{1})', [p.currentIndex, p.totalCount]),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                p.currentTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(value: p.fraction, minHeight: 5),
              const SizedBox(height: 6),
              Text(
                '${(p.fraction * 100).round()}%',
                style: TextStyle(fontSize: 12, color: cs.outline),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.start,
      actions: [
        TextButton(
          onPressed: () => setState(() => _cancelled = true),
          child: Text(uiTx('取消')),
        ),
      ],
    );
  }

  Widget _buildDone(BuildContext context) {
    final s = _summary ?? const OfficialCacheMigrationSummary();
    return AlertDialog(
      icon: Icon(
        s.failed > 0 ? Icons.info_outline : Icons.check_circle_outline,
      ),
      title: Text(s.cancelled ? uiTx('迁移已停止') : uiTx('迁移完成')),
      content: Text(
        [
          uiTxP('已迁移视频：{0} 项', [s.migratedVideos]),
          uiTxP('已迁移音频：{0} 项', [s.migratedAudios]),
          if (s.onlineRelinked > 0)
            uiTxP('在线重建关联：{0} 项', [s.onlineRelinked]),
          if (s.offlineArchived > 0)
            uiTxP('已下架离线归档：{0} 项', [s.offlineArchived]),
          if (s.failed > 0) uiTxP('失败：{0} 项', [s.failed]),
        ].join('\n'),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(s),
          child: Text(uiTx('确定')),
        ),
      ],
    );
  }
}
