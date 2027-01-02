import 'dart:async';
import 'dart:io' show File, Platform;

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_bridge.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_migration_service.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_models.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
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

/// Orchestrates the manual official cache detection & migration flow
/// (triggered strictly by tapping the top-right import button):
/// 1) immediately shows "正在读取",
/// 2) auto-detects official Bilibili caches and compares against PiliBabel
///    (scoped by [targetMediaKind], ignoring PiliBabel-only items),
/// 3) shows exact status messages or a checkable preview list (all checked by
///    default, with Cancel/Confirm),
/// 4) falls back to the 3-method manual selector ONLY when reading fails.
Future<void> launchOfficialCacheMigrationFlow(
  BuildContext context, {
  OfficialCacheMediaKind targetMediaKind = OfficialCacheMediaKind.video,
}) async {
  // Always show "正在读取" and auto-compare first.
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
    final liveEnv = await OfficialCacheBridge.detectEnvironment();
    if (!context.mounted) return null;
    if (!liveEnv.shizukuRunning && !liveEnv.shizukuGranted) {
      SmartDialog.showToast(
        uiTx('未检测到运行中的 Shizuku 服务，请先在 Shizuku 中启动服务后重试'),
      );
      return null;
    }
    final granted = liveEnv.shizukuGranted
        ? true
        : await OfficialCacheBridge.requestShizukuPermission();
    if (!granted) {
      SmartDialog.showToast(uiTx('未获得 Shizuku 授权，请改用 SAF 或公共目录导入'));
      return null;
    }
    final pkgs = liveEnv.androidInstalledPackages.isNotEmpty
        ? liveEnv.androidInstalledPackages
        : const ['tv.danmaku.bili'];
    if (!context.mounted) return null;
    unawaited(_showReadingDialog(context));
    try {
      final mergedItems = <OfficialCacheItem>[];
      var skippedDrm = 0;
      var existingCount = 0;
      var existingVideoCount = 0;
      var existingAudioCount = 0;
      var availableBytes = liveEnv.availableBytes;
      final labels = <String>[];
      Object? lastError;

      for (final pkg in pkgs) {
        try {
          final res = await OfficialCacheMigrationService.scanViaShizuku(pkg);
          mergedItems.addAll(res.items);
          skippedDrm += res.skippedDrmCount;
          existingCount += res.alreadyExistingCount;
          existingVideoCount += res.existingVideoCount;
          existingAudioCount += res.existingAudioCount;
          if (res.availableBytes >= 0) availableBytes = res.availableBytes;
          labels.add(pkg);
        } catch (e) {
          lastError = e;
        }
      }
      if (labels.isEmpty && lastError != null) {
        SmartDialog.showToast(uiTxP('Shizuku 读取失败：{0}', [lastError]));
        return null;
      }
      final seenCids = <int>{};
      final deduped = mergedItems.where((e) => seenCids.add(e.cid)).toList()
        ..sort((a, b) => b.timeUpdateStamp.compareTo(a.timeUpdateStamp));
      return OfficialCacheScanResult(
        items: deduped,
        skippedDrmCount: skippedDrm,
        alreadyExistingCount: existingCount,
        existingVideoCount: existingVideoCount,
        existingAudioCount: existingAudioCount,
        availableBytes: availableBytes,
        sourceLabel: labels.join(', '),
      );
    } catch (e) {
      SmartDialog.showToast(uiTxP('Shizuku 读取失败：{0}', [e]));
      return null;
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

enum AndroidAccessChoice { shizuku, safOfficial, safPublic }

Future<void> showShizukuSetupGuideDialog(BuildContext context) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final steps = [
    (
      title: uiTx('下载并安装 Shizuku'),
      desc: uiTx('安装 Shizuku 应用，用于授权读取官方缓存目录。'),
      icon: Icons.download_rounded,
    ),
    (
      title: uiTx('启动 Shizuku 服务'),
      desc: uiTx('打开 Shizuku 并按应用内提示完成启动。'),
      icon: Icons.play_circle_outline_rounded,
    ),
    (
      title: uiTx('勾选授权 PiliBabel'),
      desc: uiTx('在 Shizuku 的「已授权应用」中勾选 PiliBabel，返回重试即可。'),
      icon: Icons.check_circle_outline_rounded,
    ),
  ];

  return showExpressiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.bolt_rounded, color: cs.primary),
      title: Text(uiTx('Shizuku 快速启用指引')),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < steps.length; i++)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 220 + i * 90),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - value)),
                    child: child,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 10),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(steps[i].icon, size: 15, color: cs.primary),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      steps[i].title,
                                      style: theme.textTheme.labelLarge,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                steps[i].desc,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(uiTx('知道了')),
        ),
      ],
    ),
  );
}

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
      ? uiTx('未检测到运行中的 Shizuku 服务，点击重新检测')
      : uiTx('未安装 Shizuku（可选进阶通道）');

  return showExpressiveDialog<AndroidAccessChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(uiTx('读取失败，请选择手动读取方式')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.bolt_rounded,
                      color: env.shizukuGranted || env.shizukuRunning
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    title: Text(uiTx('使用 Shizuku 直接读取')),
                    subtitle: Text(shizukuStatusText),
                    enabled:
                        env.shizukuInstalled ||
                        env.shizukuRunning ||
                        env.shizukuGranted,
                    onTap: () =>
                        Navigator.of(ctx).pop(AndroidAccessChoice.shizuku),
                  ),
                ),
                IconButton(
                  key: const ValueKey('shizuku_guide_button'),
                  tooltip: uiTx('Shizuku 使用指引'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => showShizukuSetupGuideDialog(ctx),
                  icon: Icon(
                    Icons.help_outline_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
              ],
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

/// Checkable scan preview dialog with tab-scoped reminder, top-left Select All
/// checkbox (checked by default), bottom-left Cancel, bottom-right Confirm,
/// live online/offline probing, disk-space warnings, and sequential frosted-glass
/// dialogs (preview -> fixed-size progress -> done) so dialogs never nest or stack.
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
}) async {
  // Stage 1: Preview dialog. Tapping Confirm closes it completely and returns selected items.
  final selected = await showExpressiveDialog<List<OfficialCacheItem>>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OfficialCachePreviewDialog(
      initialScan: initialScan,
      targetMediaKind: targetMediaKind,
      onChangeFolder: onChangeFolder,
      autoProbeOnline: autoProbeOnline,
    ),
  );
  if (selected == null || selected.isEmpty || !context.mounted) {
    return null;
  }

  // Stage 2: Single fixed-size progress dialog driven by ValueNotifier (never spawns per-item dialogs).
  // Migration starts from inside the dialog's post-frame callback so the route is guaranteed
  // mounted before it can pop itself, preventing scope==null assertions or stacked dialogs.
  final summary = await showExpressiveDialog<OfficialCacheMigrationSummary>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _OfficialCacheProgressDialog(
      selected: selected,
      onMigrateOverride: onMigrateOverride,
    ),
  );

  if (summary == null || !context.mounted) return summary;

  // Stage 3: Clean completion summary dialog.
  await showExpressiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        summary.failed > 0 ? Icons.info_outline : Icons.check_circle_outline,
      ),
      title: Text(summary.cancelled ? uiTx('迁移已停止') : uiTx('迁移完成')),
      content: Text(
        [
          uiTxP('已迁移视频：{0} 项', [summary.migratedVideos]),
          uiTxP('已迁移音频：{0} 项', [summary.migratedAudios]),
          if (summary.onlineRelinked > 0)
            uiTxP('在线重建关联：{0} 项', [summary.onlineRelinked]),
          if (summary.offlineArchived > 0)
            uiTxP('已下架离线归档：{0} 项', [summary.offlineArchived]),
          if (summary.failed > 0) uiTxP('失败：{0} 项', [summary.failed]),
        ].join('\n'),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(uiTx('确定')),
        ),
      ],
    ),
  );
  return summary;
}

class _OfficialCachePreviewDialog extends StatefulWidget {
  const _OfficialCachePreviewDialog({
    required this.initialScan,
    required this.targetMediaKind,
    this.onChangeFolder,
    this.autoProbeOnline = true,
  });

  final OfficialCacheScanResult initialScan;
  final OfficialCacheMediaKind targetMediaKind;
  final Future<OfficialCacheScanResult?> Function()? onChangeFolder;
  final bool autoProbeOnline;

  @override
  State<_OfficialCachePreviewDialog> createState() =>
      _OfficialCachePreviewDialogState();
}

class _OfficialCachePreviewDialogState
    extends State<_OfficialCachePreviewDialog> {
  late OfficialCacheScanResult _scan;
  bool _probingActive = true;

  @override
  void initState() {
    super.initState();
    _scan = widget.initialScan;
    if (widget.autoProbeOnline && _scan.items.isNotEmpty) {
      unawaited(
        OfficialCacheMigrationService.probeOnlineStatuses(
          _scan.items,
          onUpdate: () {
            if (mounted && _probingActive) {
              setState(() {});
            }
          },
          isCancelled: () => !mounted || !_probingActive,
        ),
      );
    }
  }

  @override
  void dispose() {
    _probingActive = false;
    super.dispose();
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

  void _confirmSelection() {
    final selected = _selectedItems;
    if (selected.isEmpty) return;
    _probingActive = false;
    Navigator.of(context).pop(selected);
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
            if (mounted && _probingActive) {
              setState(() {});
            }
          },
          isCancelled: () => !mounted || !_probingActive,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<UiTranslateService>()) {
      return _buildPreview(context);
    }
    return Obx(() {
      UiTranslateService.to.revision.value;
      return _buildPreview(context);
    });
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
          onPressed: () {
            _probingActive = false;
            Navigator.of(context).pop();
          },
          child: Text(uiTx('取消')),
        ),
        FilledButton(
          onPressed: selectedCount == 0 ? null : _confirmSelection,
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

}

class _OfficialCacheProgressDialog extends StatefulWidget {
  const _OfficialCacheProgressDialog({
    required this.selected,
    this.onMigrateOverride,
  });

  final List<OfficialCacheItem> selected;
  final Future<OfficialCacheMigrationSummary> Function(
    List<OfficialCacheItem> selected,
    ValueChanged<OfficialCacheMigrationProgress> onProgress,
    bool Function() isCancelled,
  )?
  onMigrateOverride;

  @override
  State<_OfficialCacheProgressDialog> createState() =>
      _OfficialCacheProgressDialogState();
}

class _OfficialCacheProgressDialogState
    extends State<_OfficialCacheProgressDialog> {
  late final ValueNotifier<OfficialCacheMigrationProgress> _progressNotifier =
      ValueNotifier<OfficialCacheMigrationProgress>(
        OfficialCacheMigrationProgress(
          currentIndex: 1,
          totalCount: widget.selected.length,
          currentTitle: widget.selected.first.displayTitle,
          fraction: 0,
        ),
      );
  bool _started = false;
  bool _cancelled = false;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_started) {
        _started = true;
        unawaited(_runMigration());
      }
    });
  }

  Future<void> _runMigration() async {
    OfficialCacheMigrationSummary summary;
    try {
      summary = widget.onMigrateOverride != null
          ? await widget.onMigrateOverride!(
              widget.selected,
              (p) {
                if (mounted) _progressNotifier.value = p;
              },
              () => _cancelled,
            )
          : await OfficialCacheMigrationService.migrateSelected(
              widget.selected,
              onProgress: (p) {
                if (mounted) _progressNotifier.value = p;
              },
              isCancelled: () => _cancelled,
            );
    } catch (_) {
      summary = OfficialCacheMigrationSummary(
        failed: widget.selected.length,
        cancelled: _cancelled,
      );
    }
    if (mounted) {
      Navigator.of(context).pop(summary);
    }
  }

  @override
  void dispose() {
    _progressNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(uiTx('正在迁移官方缓存')),
      content: SizedBox(
        width: 340,
        child: ValueListenableBuilder<OfficialCacheMigrationProgress>(
          valueListenable: _progressNotifier,
          builder: (_, p, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                uiTxP('正在迁移 ({0}/{1})', [p.currentIndex, p.totalCount]),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 40,
                child: Text(
                  p.currentTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: p.fraction, minHeight: 5),
              const SizedBox(height: 6),
              Text(
                '${(p.fraction * 100).round()}%',
                style: TextStyle(fontSize: 12, color: cs.outline),
              ),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.start,
      actions: [
        TextButton(
          onPressed: _cancelling
              ? null
              : () {
                  setState(() {
                    _cancelling = true;
                    _cancelled = true;
                  });
                },
          child: Text(uiTx('取消')),
        ),
      ],
    );
  }
}
