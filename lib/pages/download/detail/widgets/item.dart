import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/common/widgets/cover_translate_button.dart';
import 'dart:io';

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/progress_bar/video_progress_indicator.dart';
import 'package:PiliPlus/common/widgets/select_mask.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/common/video/video_quality.dart';
import 'package:PiliPlus/models_new/download/bili_download_entry_info.dart';
import 'package:PiliPlus/models_new/download/download_collection.dart';
import 'package:PiliPlus/pages/common/multi_select/base.dart';
import 'package:PiliPlus/pages/download/downloading/view.dart';
import 'package:PiliPlus/pages/download/utils/open_download_entry.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;

class DetailItem extends StatelessWidget {
  const DetailItem({
    super.key,
    required this.entry,
    this.progress,
    required this.downloadService,
    this.onDelete,
    this.onDeleteRequested,
    required this.showTitle,
    this.isCurr = false,
    this.playContext,
    this.onPlayReturned,
    this.deleteLabel = '删除',
    this.deleteConfirmText,
    this.customOnLongPress,
    this.extraMoreItemsBuilder,
    this.enableTap = true,
    this.showMoreButton = true,
    //
    required this.controller,
    this.checked,
    this.onSelect,
  });

  final BiliDownloadEntryInfo entry;
  final ChangeNotifier? progress;
  final DownloadService downloadService;
  final VoidCallback? onDelete;
  final Future<void> Function(BuildContext context)? onDeleteRequested;
  final bool showTitle;
  final bool isCurr;
  final DownloadVideoPlayContext? playContext;
  final Future<void> Function()? onPlayReturned;
  final String deleteLabel;
  final String? deleteConfirmText;
  final VoidCallback? customOnLongPress;
  final List<PopupMenuEntry<void>> Function(BuildContext context)?
  extraMoreItemsBuilder;
  final bool enableTap;
  final bool showMoreButton;
  //
  final MultiSelectBase controller;

  /// 缓存失败（下载 / 音频 / 弹幕 / 取播放地址四种失败状态）。
  ///
  /// 放在类级别而不是 build 里：右上角菜单的方法也要用同一个判断，
  /// 之前在 build 内定义局部变量，菜单方法里引用不到会编译报错。
  bool get isFailed =>
      entry.status == DownloadStatus.failDownload ||
      entry.status == DownloadStatus.failDownloadAudio ||
      entry.status == DownloadStatus.failDanmaku ||
      entry.status == DownloadStatus.failPlayUrl;
  final bool? checked;
  final ValueChanged<BiliDownloadEntryInfo>? onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outline;
    final cid = entry.source?.cid ?? entry.pageData?.cid;
    final canActInPlace = entry.isCompleted || onDelete != null;
    final enableMultiSelect = controller.enableMultiSelect.value;
    void onLongPress() {
      if (enableMultiSelect) {
        return;
      }
      customOnLongPress?.call();
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: enableTap
            ? () async {
                // 缓存失败的条目：点击直接重试，而不是跳到「正在缓存」页 ——
                // 那个页面只显示排队中的任务，失败项在那里什么也做不了，
                // 用户会以为「点了没反应、也没有重新下载按钮」。
                if (isFailed) {
                  if (enableMultiSelect) {
                    (onSelect ?? controller.onSelect).call(entry);
                    return;
                  }
                  downloadService.startDownload(entry);
                  return;
                }
                if (!canActInPlace) {
                  Get.to(const DownloadingPage());
                  return;
                }
                if (enableMultiSelect) {
                  (onSelect ?? controller.onSelect).call(entry);
                  return;
                }
                if (entry.isCompleted) {
                  await openDownloadEntry(
                    entry: entry,
                    playContext: playContext,
                  );
                  await Future.delayed(const Duration(milliseconds: 400));
                  if (!context.mounted) {
                    return;
                  }
                  // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                  progress?.notifyListeners();
                  await onPlayReturned?.call();
                } else {
                  final curDownload = downloadService.curDownload.value;
                  if (curDownload != null &&
                      curDownload.cid == cid &&
                      curDownload.status.isDownloading) {
                    downloadService.cancelDownload(
                      isDelete: false,
                      downloadNext: false,
                    );
                  } else {
                    downloadService.startDownload(entry);
                  }
                }
              }
            : null,
        onLongPress: enableTap && customOnLongPress != null
            ? onLongPress
            : null,
        onSecondaryTap:
            !enableTap || PlatformUtils.isMobile || customOnLongPress == null
            ? null
            : onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Style.safeSpace,
            vertical: 5,
          ),
          child: Row(
            spacing: 10,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // 封面高度**必须**自己钉死，理由：
                  // 本 widget 同时被两种网格使用 ——「缓存视频 / 文件夹」是硬编码
                  // mainAxisExtent: 100，而「正在缓存 / 下载搜索」走 GridMixin，
                  // 后者会随「标题完全显示」加高到 148。横向卡片里封面是 AspectRatio，
                  // 在 Row 中按可用高度反推宽度，所以只要不固定，在 GridMixin 那两页
                  // 封面就会变大（这就是「改了又大回来」的原因）。
                  // 取值必须按**最矮**的容器算：100 - 上下内边距各 5 = 90。
                  SizedBox(
                    height: Style.cardHCoverHeightCompact,
                    child: AspectRatio(
                      aspectRatio: Style.aspectRatio,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                        final cover = File(
                          path.join(entry.entryDirPath, PathUtils.coverName),
                        );
                        final maxWidth = constraints.maxWidth;
                        final maxHeight = constraints.maxHeight;
                        int? cacheWidth, cacheHeight;
                        if (entry.pageData?.cacheWidth ?? false) {
                          cacheWidth = maxWidth.cacheSize(context);
                        } else {
                          cacheHeight = maxHeight.cacheSize(context);
                        }
                        return cover.existsSync()
                            ? ClipRRect(
                                borderRadius: Style.mdRadius,
                                child: Image.file(
                                  cover,
                                  width: maxWidth,
                                  height: maxHeight,
                                  fit: BoxFit.cover,
                                  cacheWidth: cacheWidth,
                                  cacheHeight: cacheHeight,
                                  colorBlendMode: NetworkImgLayer.reduce
                                      ? BlendMode.modulate
                                      : null,
                                  color: NetworkImgLayer.reduce
                                      ? NetworkImgLayer.reduceLuxColor
                                      : null,
                                ),
                              )
                            : Stack(children: [
NetworkImgLayer(
                                src: entry.cover,
                                width: maxWidth,
                                height: maxHeight,
                                cacheWidth: entry.pageData?.cacheWidth,
                              ),
CoverTranslateButton(cover: entry.cover),
]);
                      },
                    ),
                  ),
                  ),
                  if (entry.isOfflineArchived)
                    Positioned(
                      left: 5.0,
                      top: 5.0,
                      child: Tooltip(
                        message: uiTx('原作者已删除 · 离线保存'),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.68),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.delete_forever_rounded,
                            size: 13,
                            color: Color(0xFFFFDAD6),
                          ),
                        ),
                      ),
                    ),
                  if (entry.videoQuality case final videoQuality?)
                    PBadge(
                      text: VideoQuality.fromCode(videoQuality).shortDesc,
                      right: 6.0,
                      top: 6.0,
                      type: PBadgeType.gray,
                    ),
                  // 失败时在封面上直接放一个可见的「重试」按钮：
                  // 之前失败只有藏在右上角菜单里的「重新缓存」，用户根本发现不了，
                  // 反馈就是「没有重新下载的按钮」。
                  if (isFailed)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Material(
                        color: Colors.black54,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(6),
                        ),
                        child: InkWell(
                          onTap: () => downloadService.startDownload(entry),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.refresh,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  uiTx('重新缓存'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (progress != null)
                    ListenableBuilder(
                      listenable: progress!,
                      builder: (_, _) {
                        final progress = GStorage.watchProgress.get(
                          cid.toString(),
                        );
                        if (progress != null) {
                          return Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Column(
                              crossAxisAlignment: .end,
                              children: [
                                Padding(
                                  padding: const .only(right: 6, bottom: 3),
                                  child: PBadge(
                                    isStack: false,
                                    text: progress >= entry.totalTimeMilli - 400
                                        ? uiTx('已看完')
                                        : '${DurationUtils.formatDuration(
                                                progress ~/ 1000,
                                              )}/'
                                              '${DurationUtils.formatDuration(
                                                entry.totalTimeMilli ~/ 1000,
                                              )}',
                                    type: .gray,
                                  ),
                                ),
                                VideoProgressIndicator(
                                  color: theme.colorScheme.primary,
                                  backgroundColor:
                                      theme.colorScheme.secondaryContainer,
                                  progress: progress / entry.totalTimeMilli,
                                ),
                              ],
                            ),
                          );
                        }
                        return PBadge(
                          text: DurationUtils.formatDuration(
                            entry.totalTimeMilli ~/ 1000,
                          ),
                          right: 6.0,
                          bottom: 7.0,
                          type: PBadgeType.gray,
                        );
                      },
                    )
                  else if (entry.totalTimeMilli != 0)
                    PBadge(
                      text: DurationUtils.formatDuration(
                        entry.totalTimeMilli ~/ 1000,
                      ),
                      right: 6,
                      bottom: 7,
                      type: PBadgeType.gray,
                    ),
                  Positioned.fill(
                    child: selectMask(
                      theme.colorScheme,
                      checked ?? entry.checked,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      spacing: 5,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(
                          () => Text(
                            showTitle
                                ? uiTxTight(entry.title)
                                : uiTxTight(entry.showTitle),
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              fontSize: theme.textTheme.bodyMedium!.fontSize,
                              height: 1.42,
                              letterSpacing: 0.3,
                            ),
                            maxLines: showTitle
                                ? entry.ep != null
                                      ? 1
                                      : 2
                                : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (showTitle) ...[
                          if (entry.pageData?.part case final part?)
                            if (part != entry.title)
                              Obx(
                                () => Text(
                                  uiTx(part),
                                  maxLines: Pref.videoTitleFull ? 2 : 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          if (entry.ep?.showTitle case final showTitle?)
                            Obx(
                              () => Text(
                                uiTx(showTitle),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                    if (entry.isCompleted) ...[
                      Positioned(
                        left: 0,
                        right: showMoreButton ? 29 : 0,
                        bottom: 0,
                        child: Obx(
                          () {
                            // 先在局部捕获 ownerName：直接内联在字符串里做 != null 判断不会提升
                            // getter 类型（String?），uiTx 需要 String，这里显式绑定一次。
                            final owner = entry.ownerName;
                            return Text(
                              '${CacheManager.formatSize(entry.totalBytes)}${owner != null ? '  ${uiTx(owner)}' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: outline,
                              ),
                            );
                          },
                        ),
                      ),
                      if (showMoreButton)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: _buildMoreBtn(context, theme),
                        ),
                    ] else
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: isCurr
                            ? RepaintBoundary(
                                child: Obx(
                                  () {
                                    final curDownload =
                                        downloadService.curDownload.value;
                                    if (curDownload != null) {
                                      final status = curDownload.status;
                                      final color =
                                          status != DownloadStatus.pause
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.outline;
                                      return progressWidget(
                                        statusMsg: status.message,
                                        progressStr:
                                            status ==
                                                    DownloadStatus
                                                        .downloading ||
                                                status ==
                                                    DownloadStatus
                                                        .audioDownloading ||
                                                status == DownloadStatus.pause
                                            ? '${CacheManager.formatSize(curDownload.downloadedBytes)}/${CacheManager.formatSize(curDownload.totalBytes)}'
                                            : '',
                                        progress: curDownload.totalBytes == 0
                                            ? 0
                                            : curDownload.downloadedBytes /
                                                  curDownload.totalBytes,
                                        color: color,
                                        highlightColor: theme.highlightColor,
                                      );
                                    }
                                    return entryProgress(theme);
                                  },
                                ),
                              )
                            : entryProgress(theme),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget entryProgress(ThemeData theme) => progressWidget(
    statusMsg: entry.status.message,
    progressStr: entry.totalBytes == 0
        ? ''
        : '${CacheManager.formatSize(entry.downloadedBytes)}/${CacheManager.formatSize(entry.totalBytes)}',
    progress: entry.totalBytes == 0
        ? 0
        : entry.downloadedBytes / entry.totalBytes,
    color: theme.colorScheme.outline,
    highlightColor: theme.highlightColor,
  );

  Widget progressWidget({
    required String statusMsg,
    required String progressStr,
    required double progress,
    required Color color,
    required Color highlightColor,
  }) {
    return Column(
      spacing: 6,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 状态文案接 AI 翻译：包在 Obx 里读 revision，译文异步回落后自动刷新。
            Obx(() => Text(
              uiTx(statusMsg),
              style: TextStyle(
                fontSize: 12,
                height: 1,
                color: color,
              ),
            )),
            Text(
              progressStr,
              style: TextStyle(
                fontSize: 12,
                height: 1,
                color: color,
              ),
            ),
          ],
        ),
        LinearProgressIndicator(
          // ignore: deprecated_member_use
          year2023: true,
          minHeight: 2.5,
          borderRadius: Style.mdRadius,
          color: color,
          backgroundColor: highlightColor,
          value: progress,
        ),
      ],
    );
  }

  Widget _buildMoreBtn(BuildContext context, ThemeData theme) {
    final canDel = onDelete != null || onDeleteRequested != null;
    return SizedBox(
      width: 29,
      height: 29,
      child: Builder(
        builder: (menuContext) => IconButton(
          constraints: const BoxConstraints.tightFor(width: 29, height: 29),
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.more_vert_outlined,
            color: theme.colorScheme.outline,
            size: 18,
          ),
          onPressed: () {
            showStaticPositionMenu<void>(
              context: menuContext,
              items: [
                if (isFailed)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Text(
                      uiTx('重新缓存'),
                      style: const TextStyle(fontSize: 13),
                    ),
                    onTap: () => downloadService.startDownload(entry),
                  ),
                CustomPopupMenuItem<void>(
                  height: 38,
                  child: Text(uiTx('查看详情页'), style: const TextStyle(fontSize: 13)),
                  onTap: () {
                    if (entry.ep case final ep?) {
                      if (ep.from == VideoType.pugv.name) {
                        PageUtils.viewPugv(
                          seasonId: entry.seasonId,
                          epId: ep.episodeId,
                        );
                      } else {
                        PageUtils.viewPgc(
                          seasonId: entry.seasonId,
                          epId: ep.episodeId,
                        );
                      }
                      return;
                    }
                    PageUtils.toVideoPage(
                      aid: entry.avid,
                      bvid: entry.bvid,
                      cid: entry.cid,
                      epId: entry.ep?.episodeId,
                      title: entry.title,
                      cover: entry.cover,
                      dimension: null,
                    );
                  },
                ),
                if (PlatformUtils.isDesktop)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Text(uiTx('打开本地文件夹'),
                      style: const TextStyle(fontSize: 13),
                    ),
                    onTap: () => PathUtils.openDir(entry.entryDirPath),
                  ),
                if (entry.ownerId case final mid?)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Text(
                      entry.ownerName != null
                          ? uiTxP('访问 {0}', [entry.ownerName!])
                          : uiTx('访问用户主页'),
                      style: const TextStyle(fontSize: 13),
                    ),
                    onTap: () => Get.toNamed('/member?mid=$mid'),
                  ),
                if (canDel && Platform.isAndroid)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Text(uiTx('导出'), style: const TextStyle(fontSize: 13)),
                    onTap: () async {
                      if (!await ImageUtils.checkPermissionDependOnSdkInt()) {
                        return;
                      }
                      final title = entry.showTitle;
                      SmartDialog.show(
                        tag: 'export',
                        clickMaskDismiss: false,
                        animationType: SmartAnimationType.centerScale_otherSlide,
                        animationTime: const Duration(milliseconds: 140),
                        builder: (_) => _ExportDialog(title: title),
                        maskColor: Colors.black.withValues(alpha: 0.35),
                      );
                      try {
                        final dest = await DownloadService.exportEntry(entry, (
                          progress,
                        ) {
                          _ExportDialog.progressNotifier.value = progress;
                        });
                        SmartDialog.showToast(uiTxP('已导出到 {0}', [dest]));
                      } catch (e) {
                        SmartDialog.showToast(uiTxP('导出失败: {0}', [e]));
                      } finally {
                        SmartDialog.dismiss(tag: 'export');
                      }
                    },
                  ),
                ...?extraMoreItemsBuilder?.call(menuContext),
                if (canDel) const PopupMenuDivider(height: 8),
                if (canDel)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Obx(
                      () => Text(
                        uiTx(deleteLabel),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    onTap: () {
                      if (onDeleteRequested != null) {
                        onDeleteRequested!(menuContext);
                        return;
                      }
                      showConfirmDialog(
                        context: menuContext,
                        title: Text(deleteConfirmText ?? uiTx('确定删除该视频？')),
                        onConfirm: onDelete,
                      );
                    },
                  ),
                if (canDel)
                  CustomPopupMenuItem<void>(
                    height: 38,
                    child: Text(uiTx('更新弹幕'), style: const TextStyle(fontSize: 13)),
                    onTap: () async {
                      final res = await downloadService.downloadDanmaku(
                        entry: entry,
                        isUpdate: true,
                      );
                      SmartDialog.showToast(res ? uiTx('更新成功') : uiTx('更新失败'));
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ExportDialog extends StatelessWidget {
  _ExportDialog({required this.title}) {
    progressNotifier.value = 0;
  }

  static final progressNotifier = ValueNotifier<double>(0);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: GlassSurface(
        tier: GlassTier.elevated,
        borderRadius: AppShapes.dialogRadius,
        showShadow: true,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(uiTx('正在导出'),
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                uiTx(title),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<double>(
                valueListenable: progressNotifier,
                builder: (_, progress, _) {
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        year2023: true,
                        value: progress,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                        color: theme.colorScheme.primary,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
