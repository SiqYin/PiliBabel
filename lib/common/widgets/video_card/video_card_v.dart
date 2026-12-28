import 'dart:ui' as ui;

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/card_translate_buttons.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/image/image_save.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/stat/stat.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/models_new/video/video_detail/dimension.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_video_key.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/dimension_ext.dart';
import 'package:PiliPlus/utils/id_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

// 视频卡片 - 垂直布局
class VideoCardV extends StatelessWidget {
  final BaseRcmdVideoItemModel videoItem;
  final VoidCallback? onRemove;

  /// 标题最多显示行数；为空时沿用「完整视频标题」全局设置（4/2 行）。
  final int? titleMaxLines;

  const VideoCardV({
    super.key,
    required this.videoItem,
    this.onRemove,
    this.titleMaxLines,
  });

  Future<void> onPushDetail() async {
    switch (videoItem.goto) {
      case 'bangumi':
        PageUtils.viewPgc(epId: videoItem.param!);
        break;
      case 'av':
        var bvid = videoItem.bvid ?? IdUtils.av2bv(videoItem.aid!);
        var cid = videoItem.cid;
        bool isVertical = false;
        Dimension? dimension;
        if (videoItem is RcmdVideoItemAppModel) {
          if (videoItem.uri case final uri?) {
            isVertical = uri.isVerticalFromUri;
          }
        }
        if (cid == null) {
          if (await SearchHttp.ab2cWithDimension(aid: videoItem.aid, bvid: bvid)
              case final res?) {
            cid = res.cid;
            dimension = res.dimension;
          }
        }
        if (cid != null) {
          PageUtils.toVideoPage(
            aid: videoItem.aid,
            bvid: bvid,
            cid: cid,
            cover: videoItem.cover,
            title: videoItem.title,
            isVertical: isVertical,
            dimension: dimension,
          );
        }
        break;
      // 动态
      case 'picture':
        try {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        } catch (err) {
          SmartDialog.showToast(err.toString());
        }
        break;
      default:
        if (videoItem.uri?.isNotEmpty == true) {
          PiliScheme.routePushFromUrl(videoItem.uri!);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    void onLongPress() => imageSaveDialog(
      title: videoItem.title,
      cover: videoItem.cover,
      bvid: videoItem.bvid,
    );
    // 没有任何可定位编号时不显示字幕按钮，避免所有卡片共用
    // 'av:null' 状态键（点一个视频，所有卡片一起转圈）。
    final subtitleVideoKey = subtitleVideoKeyFor(
      bvid: videoItem.bvid,
      aid: videoItem.aid,
      epId: videoItem.goto == 'bangumi' ? videoItem.param : null,
    );
    final expressive = AppDesignConfig.isExpressive;
    final cardRadius = expressive
        ? AppShapes.cardRadius
        : const BorderRadius.all(Radius.circular(12));
    final coverRadius = expressive
        ? const BorderRadius.vertical(top: Radius.circular(18))
        : const BorderRadius.vertical(top: Radius.circular(12));
    return AsyncCardTap(
      builder: (context, opening, runGuarded) => Stack(
        clipBehavior: Clip.none,
        children: [
          PressableScale(
            pressedScale: 0.965,
            hoverLift: 2.0,
            child: Card(
              child: InkWell(
                onTap: () => runGuarded(onPushDetail),
                onLongPress: onLongPress,
                onSecondaryTap: PlatformUtils.isMobile ? null : onLongPress,
                borderRadius: cardRadius,
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    AspectRatio(
                      aspectRatio: Style.aspectRatio,
                      child: LayoutBuilder(
                        builder: (context, boxConstraints) {
                          double maxWidth = boxConstraints.maxWidth;
                          double maxHeight = boxConstraints.maxHeight;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              NetworkImgLayer(
                                src: videoItem.cover,
                                width: maxWidth,
                                height: maxHeight,
                                borderRadius: coverRadius,
                              ),
                              CoverOpeningBubble(visible: opening),
                          if (videoItem.duration > 0)
                            PBadge(
                              bottom: 6,
                              // RTL：时长徽章换到另一侧（镜像），画面内容不镜像。
                              left: Directionality.of(context) ==
                                      ui.TextDirection.rtl
                                  ? 7.0
                                  : null,
                              right: Directionality.of(context) ==
                                      ui.TextDirection.rtl
                                  ? null
                                  : 7,
                              size: .small,
                              type: .gray,
                              text: DurationUtils.formatDuration(
                                videoItem.duration,
                              ),
                            ),
                          if (videoItem
                              case RcmdVideoItemAppModel(
                                :final canPlay,
                              )
                              when canPlay != 1)
                            PBadge(
                              text: uiTx('充电专属'),
                              top: 6,
                              left: Directionality.of(context) ==
                                      ui.TextDirection.rtl
                                  ? 6
                                  : null,
                              right: Directionality.of(context) ==
                                      ui.TextDirection.rtl
                                  ? null
                                  : 6,
                              size: .small,
                              type: .error,
                              fontSize: 10,
                            ),

                          CardTranslateButtons(
                            cover: videoItem.cover,
                            videoKey: subtitleVideoKey,
                            bvid: videoItem.bvid,
                            aid: videoItem.aid,
                            cid: videoItem.cid,
                            epId: videoItem.goto == 'bangumi'
                                ? videoItem.param
                                : null,
                            showSubtitle: subtitleVideoKey.isNotEmpty,
                            showDanmaku: subtitleVideoKey.isNotEmpty,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                content(context),
              ],
            ),
          ),
        ),
        ),
        if (videoItem.goto == 'av')
          Positioned(
            // RTL 镜像（3.8.1）：⋮ 菜单跟随阅读方向换边
            left: Directionality.of(context) == ui.TextDirection.rtl ? -5 : null,
            right: Directionality.of(context) == ui.TextDirection.rtl ? null : -5,
            bottom: -2,
            width: 29,
            height: 29,
            child: VideoPopupMenu(
              iconSize: 17,
              videoItem: videoItem,
              onRemove: onRemove,
            ),
          ),
      ],
    ),
    );
  }

  Widget content(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const .fromLTRB(6, 5, 6, 5),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: Obx(
                () => Text(
                  uiTxTight(videoItem.title),
                  maxLines: titleMaxLines ?? (Pref.videoTitleFull ? 4 : 2),
                  overflow: .ellipsis,
                  style: TextStyle(
                    height: Pref.uiTranslateLang == 'mn-Mong' ? 1.0 : 1.38,
                  ),
                ),
              ),
            ),
            videoStat(theme),
            Row(
              spacing: 2,
              children: [
                if (videoItem.goto == 'bangumi')
                  PBadge(
                    text: videoItem.pgcBadge,
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  ),
                if (Pref.showRcmdReason && videoItem.rcmdReason != null)
                  PBadge(
                    text: videoItem.rcmdReason,
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                if (videoItem.goto == 'picture')
                  PBadge(
                    text: uiTx('动态'),
                    isStack: false,
                    size: .small,
                    type: .line_primary,
                    fontSize: 9,
                  ),
                if (Pref.showRcmdReason && videoItem.isFollowed)
                  PBadge(
                    text: uiTx('已关注'),
                    isStack: false,
                    size: .small,
                    type: .secondary,
                  ),
                Expanded(
                  flex: 1,
                  child: Obx(
                    () => Text(
                      remarkedName(
                        videoItem.owner.mid,
                        uiTxWide(videoItem.owner.name.toString()),
                      ),
                      maxLines: 1,
                      overflow: .clip,
                      semanticsLabel:
                          'UP：${remarkedName(
                            videoItem.owner.mid,
                            uiTxWide(videoItem.owner.name.toString()),
                          )}',
                      style: TextStyle(
                        height: 1.5,
                        fontSize: theme.textTheme.labelMedium!.fontSize,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ),
                ),
                if (videoItem.goto == 'av') const SizedBox(width: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static final shortFormat = DateFormat('M-d');
  static final longFormat = DateFormat('yy-M-d');

  Widget videoStat(ThemeData theme) {
    return Row(
      children: [
        StatWidget(
          type: .play,
          value: videoItem.stat.view,
        ),
        if (videoItem.goto != 'picture') ...[
          const SizedBox(width: 4),
          StatWidget(
            type: .danmaku,
            value: videoItem.stat.danmu,
          ),
        ],
        if (videoItem is RcmdVideoItemModel) ...[
          const Spacer(),
          Text.rich(
            maxLines: 1,
            TextSpan(
              style: TextStyle(
                fontSize: theme.textTheme.labelSmall!.fontSize,
                color: theme.colorScheme.outline.withValues(alpha: 0.8),
              ),
              text: DateFormatUtils.dateFormat(
                videoItem.pubdate,
                short: shortFormat,
                long: longFormat,
              ),
            ),
          ),
          const SizedBox(width: 2),
        ],
      ],
    );
  }
}
