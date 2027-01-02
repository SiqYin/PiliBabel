import 'dart:math';

import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/custom_icon.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/report.dart';
import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/common/widgets/pendant_avatar.dart';
import 'package:PiliPlus/common/widgets/text_ellipsis/text_ellipsis.dart';
import 'package:PiliPlus/common/widgets/text_more/text_more.dart';
import 'package:PiliPlus/common/widgets/translucent_row.dart';
import 'package:PiliPlus/grpc/bilibili/main/community/reply/v1.pb.dart'
    show
        ReplyInfo,
        ReplyControl,
        Content,
        Url,
        ReplyControl_VoteOption,
        Emote;
import 'package:PiliPlus/pages/video/reply_reply/tree.dart' show ReasonType;
import 'package:PiliPlus/pages/video/reply/widgets/reply_threaded_indent_box.dart';
import 'package:PiliPlus/grpc/reply.dart';
import 'package:PiliPlus/http/reply.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/image_type.dart';
import 'package:PiliPlus/pages/dynamics/widgets/vote.dart';
import 'package:PiliPlus/pages/member/widget/medal_widget.dart';
import 'package:PiliPlus/pages/save_panel/view.dart';
import 'package:PiliPlus/pages/audio/controller.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/pages/video/reply/widgets/zan_grpc.dart';
import 'package:PiliPlus/services/ui_translate/rich_text_merge.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/color_utils.dart';
import 'package:PiliPlus/utils/danmaku_utils.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/duration_utils.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/extension/iterable_ext.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/extension/selectable_region_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/feed_back.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:PiliPlus/utils/url_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:fixnum/fixnum.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protobuf/protobuf.dart';
import 'package:PiliPlus/common/design/design.dart';

part 'package:PiliPlus/common/widgets/context_menu/reply_menu_helper.dart';

final _colorsLight = [
  Colors.red.shade300,
  Colors.orange.shade300,
  Colors.yellow.shade600,
  Colors.green.shade300,
  Colors.cyan.shade300,
  Colors.blue.shade300,
  Colors.deepPurple.shade300,
];

final _colorsDark = [
  Colors.red.shade900,
  Colors.orange.shade900,
  Colors.yellow.shade800,
  Colors.green.shade900,
  Colors.cyan.shade900,
  Colors.blue.shade900,
  Colors.deepPurple.shade900,
];

class ReplyItemGrpc extends StatelessWidget {
  const ReplyItemGrpc({
    super.key,
    required this.replyItem,
    required this.replyLevel,
    this.replyReply,
    this.needDivider = true,
    this.onReply,
    this.onDelete,
    this.upMid,
    this.showDialogue,
    this.getTag,
    this.onViewImage,
    this.onCheckReply,
    this.onToggleTop,
    this.jumpToDialogue,
    this.depth = -1,
    this.reason,
    this.collapsed = 0,
    this.toggleCollapse,
    this.onScrollLeft,
  });
  final ReplyInfo replyItem;
  final int replyLevel;
  final Function(ReplyInfo replyItem, int? rpid)? replyReply;
  final bool needDivider;
  final ValueChanged<ReplyInfo>? onReply;
  final Function(ReplyInfo replyItem, int? subIndex)? onDelete;
  final Int64? upMid;
  final VoidCallback? showDialogue;
  final Function? getTag;
  final VoidCallback? onViewImage;
  final ValueChanged<ReplyInfo>? onCheckReply;
  final ValueChanged<ReplyInfo>? onToggleTop;
  final VoidCallback? jumpToDialogue;
  final int depth;
  final ReasonType? reason;
  final int collapsed;
  final VoidCallback? toggleCollapse;
  final VoidCallback? onScrollLeft;

  static final _voteRegExp = RegExp(r"^\{vote:\d+?\}$");
  static final _timeRegExp = RegExp(r'^(?:\d+[:：])?\d+[:：]\d+$');
  static bool enableWordRe = Pref.enableWordRe;
  static int? replyLengthLimit = Pref.replyLengthLimit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    if (reason != null) {
      return _buildPlaceholder(context, colorScheme);
    }

    void showMore() => showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: min(640, context.mediaQueryShortestSide),
      ),
      builder: (context) {
        return morePanel(
          context: context,
          item: replyItem,
          onDelete: () => onDelete?.call(replyItem, null),
          isSubReply: false,
        );
      },
    );

    Widget child = Padding(
      padding: const .fromLTRB(12, 14, 8, 5),
      child: Obx(() {
        // 无条件读取，保证 Obx 始终有依赖（纯图/无正文评论也不触发“空 Obx”报错）
        UiTranslateService.to.revision.value;
        UiTranslateService.to.contentRev.value;
        return _buildContent(context, colorScheme);
      }),
    );
    if (depth >= 0) {
      child = ReplyThreadedIndentBox(
        depth: depth,
        colors: colorScheme.isLight ? _colorsLight : _colorsDark,
        divColor: colorScheme.outline.withValues(alpha: 0.08),
        onTapLine: toggleCollapse,
        onScrollLeft: onScrollLeft,
        child: child,
      );
    }
    if (needDivider) {
      child = Column(
        mainAxisSize: .min,
        children: [
          child,
          Divider(
            indent: 55,
            endIndent: 15,
            height: 0.3,
            color: colorScheme.outline.withValues(alpha: 0.08),
          ),
        ],
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => replyReply?.call(replyItem, null),
        onLongPress: showMore,
        onSecondaryTap: PlatformUtils.isMobile ? null : showMore,
        child: child,
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, ColorScheme colorScheme) {
    Widget child = Padding(
      padding: const .fromLTRB(12, 14, 8, 5),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          _buildHeader(context, colorScheme),
          const SizedBox(height: 10),
          TextMore(
            uiTx(reason!.desc),
            primary: colorScheme.primary,
            style: TextStyle(
              height: 1.75,
              fontSize: 14,
              color: colorScheme.error,
            ),
          ),
          if (toggleCollapse != null)
            SizedBox(
              height: 32,
              child: TextButton(
                onPressed: toggleCollapse,
                child: Text(
                  collapsed == 0
                      ? uiTx('折叠')
                      : uiTxP('展开{0}条评论', [collapsed]),
                ),
              ),
            ),
        ],
      ),
    );
    if (depth >= 0) {
      child = ReplyThreadedIndentBox(
        depth: depth,
        colors: colorScheme.isLight ? _colorsLight : _colorsDark,
        divColor: colorScheme.outline.withValues(alpha: 0.08),
        onTapLine: toggleCollapse,
        onScrollLeft: onScrollLeft,
        child: child,
      );
    }
    if (needDivider) {
      child = Column(
        mainAxisSize: .min,
        children: [
          child,
          Divider(
            indent: 55,
            endIndent: 15,
            height: 0.3,
            color: colorScheme.outline.withValues(alpha: 0.08),
          ),
        ],
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {},
        child: child,
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme) {
    final member = replyItem.member;
    Widget header = GestureDetector(
      onTap: () {
        feedBack();
        Get.toNamed('/member?mid=${replyItem.mid}');
      },
      child: TranslucentRow(
        spacing: 12,
        extraWidth: 46,
        children: [
          PendantAvatar(
            member.face,
            size: 34,
            badgeSize: 14,
            vipStatus: member.vipStatus.toInt(),
            officialType: member.officialVerifyType.toInt(),
            pendantImage: member.hasGarbPendantImage()
                ? member.garbPendantImage
                : null,
          ),
          Flexible(
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                Row(
                  spacing: 6,
                  mainAxisSize: .min,
                  children: [
                    Flexible(
                      child: Text(
                        remarkedName(member.mid.toInt(), member.name),
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: TextStyle(
                          color: (member.vipStatus > 0 && member.vipType == 2)
                              ? colorScheme.vipColor
                              : colorScheme.outline,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    BiliUtils.levelPicture(
                      member.level.toInt(),
                      isSeniorMember: member.isSeniorMember == 1,
                      height: 11,
                    ),
                    if (replyItem.mid == upMid)
                      const PBadge(
                        text: 'UP',
                        size: .small,
                        isStack: false,
                        fontSize: 9,
                      )
                    else if (GlobalData().showMedal &&
                        member.hasFansMedalLevel())
                      MedalWidget(
                        medalName: member.fansMedalName,
                        level: member.fansMedalLevel.toInt(),
                        backgroundColor: DmUtils.decimalToColor(
                          member.fansMedalColor.toInt(),
                        ),
                        nameColor: DmUtils.decimalToColor(
                          member.fansMedalColorName.toInt(),
                        ),
                        padding: const .symmetric(horizontal: 6, vertical: 1.5),
                      ),
                  ],
                ),
                Row(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      replyLevel == 0
                          ? DateFormatUtils.format(
                              replyItem.ctime.toInt(),
                              format: DateFormatUtils.longFormatDs,
                            )
                          : DateFormatUtils.dateFormat(replyItem.ctime.toInt()),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.outline,
                      ),
                    ),
                    if (replyItem.replyControl.hasLocation())
                      Text(
                        ' • ${uiTx(replyItem.replyControl.location)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.outline,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (PendantAvatar.showDecorate) {
      final garb = replyItem.memberV2.garb;
      if (garb.hasCardImage()) {
        const double height = 38.0;
        return Stack(
          clipBehavior: .none,
          children: [
            Positioned(
              top: 0,
              right: 0,
              height: height,
              child: CachedNetworkImage(
                height: height,
                memCacheHeight: height.cacheSize(context),
                imageUrl: ImageUtils.safeThumbnailUrl(garb.cardImage),
                placeholder: (_, _) => const SizedBox.shrink(),
              ),
            ),
            if (garb.hasCardNumber())
              Positioned(
                top: 0,
                right: 0,
                height: height,
                child: Center(
                  child: Text(
                    '${garb.fanNumPrefix}\n${garb.cardNumber}',
                    style: TextStyle(
                      fontSize: 8,
                      fontFamily: Assets.digitalNum,
                      color: ColourUtils.parseColor(garb.cardFanColor),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const .only(right: 80),
              child: header,
            ),
          ],
        );
      }
    }
    return header;
  }

  Widget _buildVoteOption(
    ColorScheme colorScheme,
    ReplyControl_VoteOption voteOption,
  ) {
    return Text.rich(
      TextSpan(
        children: [
          switch (voteOption.labelKind) {
            .RED => TextSpan(text: uiTx('红方  '),
              style: TextStyle(color: colorScheme.vipColor),
            ),
            .BLUE => TextSpan(text: uiTx('蓝方  '),
              style: TextStyle(color: colorScheme.blue),
            ),
            _ => TextSpan(text: uiTx('投票  '),
              style: TextStyle(color: colorScheme.outline),
            ),
          },
          // desc 形如「已投"xxx"」，选项名是动态内容——整串送翻，模型会保留
          // 引号内的选项原文、只翻译「已投」部分（与 @提及 的处理同理）。
          TextSpan(text: uiTx(voteOption.desc)),
        ],
      ),
      style: TextStyle(
        height: 1.75,
        fontSize: 12,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme colorScheme) {
    final replyControl = replyItem.replyControl;
    final padding = EdgeInsets.only(left: replyLevel == 0 ? 6 : 45, right: 6);
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        _buildHeader(context, colorScheme),
        const SizedBox(height: 10),
        if (replyControl.hasVoteOption())
          Padding(
            padding: padding,
            child: _buildVoteOption(colorScheme, replyControl.voteOption),
          ),
        Padding(
          padding: padding,
          child: TextMore.rich(
            primary: colorScheme.primary,
            style: const TextStyle(height: 1.75, fontSize: 14),
            maxLines: replyLevel == 1
                ? (Pref.replyDefaultExpand ? null : replyLengthLimit)
                : null,
            TextSpan(
              children: [
                if (replyControl.isUpTop) ...[
                  const WidgetSpan(
                    alignment: .middle,
                    child: PBadge(
                      text: 'TOP',
                      size: .small,
                      isStack: false,
                      type: .line_primary,
                      fontSize: 9,
                      textScaleFactor: 1,
                    ),
                  ),
                  const TextSpan(text: ' '),
                ],
                _buildMessage(
                  context,
                  colorScheme,
                  replyControl.showTranslation
                      ? replyItem.translatedContent
                      : replyItem.content,
                  replyControl,
                  replyItem.id.toString(),
                ),
              ],
            ),
          ),
        ),
        if (replyItem.content.pictures.isNotEmpty) ...[
          Padding(
            padding: padding,
            child: ImageGridView(
              picArr: replyItem.content.pictures
                  .map(
                    (item) => ImageModel(
                      width: item.imgWidth,
                      height: item.imgHeight,
                      url: item.imgSrc,
                    ),
                  )
                  .toList(),
              onViewImage: onViewImage,
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (replyLevel != 0) ...[
          const SizedBox(height: 4),
          buttonAction(context, colorScheme, replyControl),
        ],
        if (replyLevel == 1 && replyItem.count > Int64.ZERO) ...[
          Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 12),
            child: replyItemRow(context, colorScheme, replyItem.replies),
          ),
        ],
      ],
    );
  }

  Widget buttonAction(
    BuildContext context,
    ColorScheme colorScheme,
    ReplyControl replyControl,
  ) {
    final textStyle = TextStyle(
      height: 1,
      fontSize: 12,
      fontWeight: .normal,
      color: colorScheme.outline,
    );
    const buttonStyle = ButtonStyle(
      visualDensity: .compact,
      tapTargetSize: .shrinkWrap,
      padding: WidgetStatePropertyAll(.zero),
    );

    Widget? dialogBtn;
    if (replyLevel == 2 && needDivider && replyItem.id != replyItem.dialog) {
      dialogBtn = SizedBox(
        height: 32,
        child: TextButton(
          onPressed: showDialogue,
          style: buttonStyle,
          child: Text(uiTx('查看对话'), style: textStyle),
        ),
      );
    } else if (replyLevel == 3 && replyItem.parent != replyItem.root) {
      dialogBtn = SizedBox(
        height: 32,
        child: TextButton(
          onPressed: jumpToDialogue,
          style: buttonStyle,
          child: Text(uiTx('跳转回复'), style: textStyle),
        ),
      );
    }
    return Row(
      children: [
        const SizedBox(width: 36),
        if (toggleCollapse != null)
          SizedBox(
            height: 32,
            child: TextButton(
              style: buttonStyle,
              onPressed: toggleCollapse,
              child: Text(
                collapsed == 0
                    ? uiTx('折叠')
                    : uiTxP('展开{0}条评论', [collapsed]),
                style: textStyle,
              ),
            ),
          ),
        SizedBox(
          height: 32,
          child: TextButton(
            style: buttonStyle,
            onPressed: () {
              feedBack();
              onReply?.call(replyItem);
            },
            child: Row(
              spacing: 3,
              mainAxisSize: .min,
              children: [
                Icon(
                  Icons.reply,
                  size: 18,
                  color: colorScheme.outline.withValues(alpha: 0.8),
                ),
                Text(uiTx('回复'), style: textStyle),
              ],
            ),
          ),
        ),
        const SizedBox(width: 2),
        if (UiTranslateService.to.enabled) ...[
          SizedBox(
            height: 32,
            child: TextButton(
              style: buttonStyle,
              onPressed: () => UiTranslateService.to.toggleShowOriginal(
                replyItem.id.toString(),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.translate,
                      size: 18,
                      color: colorScheme.outline.withValues(alpha: 0.8),
                    ),
                    if (!UiTranslateService.to.showOriginalFor(
                          replyItem.id.toString(),
                        ))
                      Positioned(
                        right: -4,
                        bottom: -3,
                        child: Icon(
                          Icons.check,
                          size: 12,
                          color: colorScheme.secondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
        ],
        if (replyControl.cardLabels.isNotEmpty) ...[
          // 这些标签是服务端下发的中文（如「UP主觉得很赞」「相互关注」），经 AI 翻译后
          // 可能显著变长。三条要求：
          //   1) 不能把右侧的点赞等按钮挤出屏幕（用 Expanded 限制在剩余空间内）；
          //   2) 多个标签必须**保持左右并排**（官方就是左「UP主觉得很赞」、右「相互关注」），
          //      不能做成上下堆叠；
          //   3) 但**每个标签各自独立折行**，绝不能拼成一个字符串再折 —— 拼接后折行会
          //      跨标签断开，出现「いいねしま／した 相互フォロー」这种把词劈开的怪样子。
          // 所以这里用横向 Row，每个标签是一个独立的 Flexible + Text（各自最多两行，
          // 译文不长就不折），标签之间留间距。
          Expanded(
            child: Row(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final label
                    in dialogBtn != null
                        ? replyControl.cardLabels.take(1)
                        : replyControl.cardLabels)
                  Flexible(
                    child: Text(
                      // 逐条翻译而不是先拼接：拼接会让「A+B」这种组合各自成为独立缓存 key。
                      uiTx(label.textContent),
                      style: textStyle.copyWith(color: colorScheme.secondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 2),
        ] else
          const Spacer(),
        ?dialogBtn,
        ZanButtonGrpc(replyItem: replyItem),
        const SizedBox(width: 5),
      ],
    );
  }

  Widget replyItemRow(
    BuildContext context,
    ColorScheme colorScheme,
    List<ReplyInfo> replies,
  ) {
    final extraRow = replies.length < replyItem.count.toInt();
    final length = replies.length + (extraRow ? 1 : 0);
    return Padding(
      padding: const .only(left: 42, right: 4),
      child: Material(
        animationDuration: .zero,
        color: colorScheme.onInverseSurface,
        borderRadius: const .all(.circular(6)),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            if (replies.isNotEmpty)
              ...replies.mapIndexed((index, childReply) {
                final EdgeInsets padding;
                BorderRadius? borderRadius;
                if (length == 1) {
                  padding = const .fromLTRB(8, 5, 8, 5);
                  borderRadius = const .all(.circular(6));
                } else {
                  if (index == 0) {
                    padding = const .fromLTRB(8, 8, 8, 4);
                    borderRadius = const .vertical(top: .circular(6));
                  } else if (index == length - 1) {
                    padding = const .fromLTRB(8, 4, 8, 8);
                    borderRadius = const .vertical(bottom: .circular(6));
                  } else {
                    padding = const .fromLTRB(8, 4, 8, 4);
                  }
                }
                void showMore() => showModalBottomSheet(
                  context: context,
                  useSafeArea: true,
                  isScrollControlled: true,
                  constraints: BoxConstraints(
                    maxWidth: min(640, context.mediaQueryShortestSide),
                  ),
                  builder: (context) {
                    return morePanel(
                      context: context,
                      item: childReply,
                      onDelete: () => onDelete?.call(replyItem, index),
                      isSubReply: true,
                    );
                  },
                );
                return InkWell(
                  borderRadius: borderRadius,
                  onTap: () =>
                      replyReply?.call(replyItem, childReply.id.toInt()),
                  onLongPress: showMore,
                  onSecondaryTap: PlatformUtils.isMobile ? null : showMore,
                  child: Padding(
                    padding: padding,
                    child: TextEllipsis.rich(
                      style: TextStyle(
                        height: 1.6,
                        fontSize: 14,
                        color: colorScheme.onSurface.withValues(alpha: 0.85),
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      TextSpan(
                        children: [
                          TextSpan(
                            text: remarkedName(
                              childReply.memberV2.basic.mid.toInt(),
                              childReply.memberV2.basic.name,
                            ),
                            style: TextStyle(color: colorScheme.primary),
                            recognizer: NoDeadlineTapGestureRecognizer()
                              ..onTap = () {
                                feedBack();
                                Get.toNamed(
                                  '/member?mid=${childReply.memberV2.basic.mid}',
                                );
                              },
                          ),
                          if (childReply.mid == upMid) ...[
                            const TextSpan(text: ' '),
                            const WidgetSpan(
                              alignment: .middle,
                              child: PBadge(
                                text: 'UP',
                                size: .small,
                                isStack: false,
                                fontSize: 9,
                                textScaleFactor: 1,
                              ),
                            ),
                            const TextSpan(text: ' '),
                          ],
                          TextSpan(
                            text: childReply.root == childReply.parent
                                ? ': '
                                : childReply.mid == upMid
                                ? ''
                                : ' ',
                          ),
                          _buildMessage(
                            context,
                            colorScheme,
                            childReply.content,
                            childReply.replyControl,
                            childReply.id.toString(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            if (extraRow)
              InkWell(
                onTap: () => replyReply?.call(replyItem, null),
                borderRadius: length == 1
                    ? const .all(.circular(6))
                    : const .vertical(bottom: .circular(6)),
                child: Padding(
                  padding: length == 1
                      ? const .fromLTRB(8, 6, 8, 6)
                      : const .fromLTRB(8, 5, 8, 8),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(fontSize: 12),
                      children: [
                        if (replyItem.replyControl.upReply)
                          TextSpan(
                            text: uiTx('UP主等人 '),
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        // D4.2：展开更多回复的文案与官方对齐——
                        // 还没展开时给总数，已展开一部分时给「剩余多少条」，
                        // 点一下继续加载下一页。
                        TextSpan(
                          text: replies.isEmpty
                              ? uiTxP('共 {0} 条回复，点击展开', [
                                  '${replyItem.count}',
                                ])
                              : uiTxP('展开剩余 {0} 条回复', [
                                  '${replyItem.count - replies.length}',
                                ]),
                          style: TextStyle(
                            color: colorScheme.primary,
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
    );
  }

  InlineSpan _buildMessage(
    BuildContext context,
    ColorScheme colorScheme,
    Content content,
    ReplyControl replyControl,
    String id,
  ) {
    if (Get.isRegistered<UiTranslateService>()) {
      UiTranslateService.to.revision.value;
    }
    final List<InlineSpan> prefixSpans = <InlineSpan>[];
    final List<RichSegment<InlineSpan>> segments = <RichSegment<InlineSpan>>[];
    bool hasNote = false;

    final urlKeys = content.urls.keys;
    // 构建正则表达式
    final List<String> specialTokens = [
      ...content.emotes.keys,
      ...content.topics.keys.map((e) => '#$e#'),
      ...content.atNameToMid.keys.map((e) => '@$e'),
      ...urlKeys,
    ];
    String patternStr = [
      ...specialTokens.map(RegExp.escape),
      r'(?:\d+[:：])?\d+[:：]\d+',
      r'\{vote:\d+?\}',
      Constants.urlRegex.pattern,
    ].join('|');
    final RegExp pattern = RegExp(patternStr);

    late List<String> matchedUrls = [];

    void addPlainTextSpan(String str) {
      if (str.isEmpty) return;
      segments.add(RichTextSegment<InlineSpan>(str));
    }

    void addUrl(String matchStr, Url url, {bool addPlainText = false}) {
      if (url.extra.isWordSearch && !enableWordRe) {
        if (addPlainText) {
          addPlainTextSpan(matchStr);
        }
        return;
      }
      final isCv = url.clickReport.startsWith('{"cvid');
      if (isCv) {
        hasNote = true;
      }
      final children = [
        if (!isCv && url.hasPrefixIcon())
          WidgetSpan(
            child: CachedNetworkImage(
              height: 19,
              memCacheHeight: 19.cacheSize(context),
              color: colorScheme.primary,
              imageUrl: ImageUtils.thumbnailUrl(url.prefixIcon),
              placeholder: (_, _) => const SizedBox.shrink(),
            ),
          ),
        TextSpan(
          text: isCv
              ? uiTxComment('[笔记] ', id)
              : uiTxComment(url.title, id),
          style: TextStyle(color: colorScheme.primary),
          recognizer: NoDeadlineTapGestureRecognizer()
            ..onTap = () {
              if (url.appUrlSchema.isEmpty) {
                if (RegExp(
                  r'^(av|bv)',
                  caseSensitive: false,
                ).hasMatch(matchStr)) {
                  UrlUtils.matchUrlPush(matchStr, '');
                } else {
                  RegExpMatch? match = RegExp(
                    r'^cv(\d+)$|/read/cv(\d+)|note-app/view\?cvid=(\d+)',
                    caseSensitive: false,
                  ).firstMatch(matchStr);
                  String? cvid =
                      match?.group(1) ?? match?.group(2) ?? match?.group(3);
                  if (cvid != null) {
                    PageUtils.toDupNamed(
                      '/articlePage',
                      parameters: {
                        'id': cvid,
                        'type': 'read',
                      },
                    );
                    return;
                  }
                  PageUtils.handleWebview(matchStr);
                }
              } else {
                if (url.extra.isWordSearch) {
                  Get.toNamed(
                    '/searchResult',
                    parameters: {'keyword': url.title},
                  );
                } else {
                  PageUtils.handleWebview(matchStr);
                }
              }
            },
        ),
      ];
      if (isCv) {
        prefixSpans.insertAll(0, children);
      } else {
        for (final child in children) {
          segments.add(RichTokenSegment<InlineSpan>(child));
        }
      }
    }

    // 分割文本并处理每个部分
    content.message.splitMapJoin(
      pattern,
      onMatch: (Match match) {
        String matchStr = match[0]!;
        late final name = matchStr.substring(1);
        late final topic = matchStr.substring(1, matchStr.length - 1);
        if (content.emotes.containsKey(matchStr)) {
          // 处理表情
          final emote = content.emotes[matchStr]!;
          final size = emote.size.toInt() * 20.0;
          segments.add(
            RichTokenSegment<InlineSpan>(
              WidgetSpan(
                child: NetworkImgLayer(
                  src: emote.hasWebpUrl()
                      ? emote.webpUrl
                      : emote.hasGifUrl()
                      ? emote.gifUrl
                      : emote.url,
                  type: ImageType.emote,
                  width: size,
                  height: size,
                ),
              ),
            ),
          );
        } else if (matchStr.startsWith("@") &&
            content.atNameToMid.containsKey(name)) {
          // 处理@用户
          segments.add(
            RichTokenSegment<InlineSpan>(
              TextSpan(
                text: matchStr,
                style: TextStyle(color: colorScheme.primary),
                recognizer: NoDeadlineTapGestureRecognizer()
                  ..onTap = () =>
                      Get.toNamed('/member?mid=${content.atNameToMid[name]}'),
              ),
            ),
          );
        } else if (_voteRegExp.hasMatch(matchStr)) {
          segments.add(
            RichTokenSegment<InlineSpan>(
              TextSpan(
                text: uiTxP('投票: {0}', [uiTx(content.vote.title)]),
                style: TextStyle(color: colorScheme.primary),
                recognizer: NoDeadlineTapGestureRecognizer()
                  ..onTap = () =>
                      showVoteDialog(context, content.vote.id.toInt()),
              ),
            ),
          );
        } else if (_timeRegExp.hasMatch(matchStr)) {
          matchStr = matchStr.replaceAll('：', ':');
          bool isValid = false;
          final heroTag = getTag?.call() ?? Get.arguments?['heroTag'];
          if (kDebugMode) {
            debugPrint('Validating timestamp: $matchStr with tag: $heroTag');
          }
          try {
            final ctr = Get.find<AudioController>(tag: heroTag);
            isValid =
                DurationUtils.parseDuration(matchStr) * 1000 <=
                ctr.duration.value * 1000;
            if (kDebugMode) debugPrint('Found AudioController, isValid: $isValid');
          } catch (_) {
            try {
              final ctr = Get.find<VideoDetailController>(tag: heroTag);
              isValid =
                  DurationUtils.parseDuration(matchStr) * 1000 <=
                  ctr.data.timeLength!;
              if (kDebugMode) debugPrint('Found VideoDetailController, isValid: $isValid');
            } catch (e) {
              if (kDebugMode) debugPrint('No controller found for tag: $heroTag, error: $e');
            }
          }
          segments.add(
            RichTokenSegment<InlineSpan>(
              TextSpan(
                text: isValid ? ' $matchStr ' : matchStr,
                style: isValid ? TextStyle(color: colorScheme.primary) : null,
                recognizer: isValid
                    ? (NoDeadlineTapGestureRecognizer()
                        ..onTap = () async {
                          // 跳转到指定位置
                          try {
                            final heroTag =
                                getTag?.call() ?? Get.arguments?['heroTag'];
                            final duration = Duration(
                              seconds: DurationUtils.parseDuration(matchStr),
                            );
                            // 模板而不是插值：插值会让每个时间戳各成一个词条，缓存永远命不中；
                            // 并且 toast 只渲染一次，必须等译文到齐再弹。
                            SmartDialog.showToast(
                              await uiTxPAsync('跳转至：{0}', [matchStr]),
                            );
                            if (kDebugMode) {
                              debugPrint('Seeking to $duration with tag: $heroTag');
                            }
                            try {
                              final ctr = Get.find<AudioController>(tag: heroTag);
                              if (kDebugMode) debugPrint('Seeking AudioController');
                              ctr.seekTo(
                                duration,
                                isSeek: false,
                              );
                            } catch (_) {
                              final ctr = Get.find<VideoDetailController>(tag: heroTag);
                              if (kDebugMode) debugPrint('Seeking VideoDetailController');
                              ctr.plPlayerController.seekTo(
                                duration,
                                isSeek: false,
                              );
                            }
                          } catch (e) {
                            SmartDialog.showToast(
                              await uiTxPAsync('跳转失败: {0}', [e]),
                            );
                            if (kDebugMode) debugPrint('Seek error: $e');
                          }
                        })
                    : null,
              ),
            ),
          );
        } else {
          final url = content.urls[matchStr];
          if (url != null && !matchedUrls.contains(matchStr)) {
            addUrl(matchStr, url, addPlainText: true);
            // 只显示一次
            matchedUrls.add(matchStr);
          } else if (matchStr.length > 1 && content.topics[topic] != null) {
            segments.add(
              RichTokenSegment<InlineSpan>(
                TextSpan(
                  text: matchStr,
                  style: TextStyle(color: colorScheme.primary),
                  recognizer: NoDeadlineTapGestureRecognizer()
                    ..onTap = () {
                      Get.toNamed(
                        '/searchResult',
                        parameters: {'keyword': topic},
                      );
                    },
                ),
              ),
            );
          } else if (Constants.urlRegex.hasMatch(matchStr)) {
            segments.add(
              RichTokenSegment<InlineSpan>(
                TextSpan(
                  text: matchStr,
                  style: TextStyle(color: colorScheme.primary),
                  recognizer: NoDeadlineTapGestureRecognizer()
                    ..onTap = () => PageUtils.handleWebview(matchStr),
                ),
              ),
            );
          } else {
            addPlainTextSpan(matchStr);
          }
        }
        return '';
      },
      onNonMatch: (String nonMatchStr) {
        addPlainTextSpan(nonMatchStr);
        return nonMatchStr;
      },
    );

    final mergedSpans =
        RichTextTranslationMerger.mergeAndTranslate<InlineSpan, InlineSpan>(
          segments,
          translate: (src) => uiTxComment(src, id),
          buildText: (text) => TextSpan(text: text),
          buildToken: (span) => span,
        );
    final spanChildren = <InlineSpan>[...prefixSpans, ...mergedSpans];

    if (!hasNote && replyControl.isNote && replyControl.isNoteV2) {
      final Color color;
      NoDeadlineTapGestureRecognizer? recognizer;

      final hasClickUrl = content.richText.note.hasClickUrl();
      if (hasClickUrl || content.richText.opus.hasOpusId()) {
        color = colorScheme.primary;
        recognizer = NoDeadlineTapGestureRecognizer()
          ..onTap = () => hasClickUrl
              ? PiliScheme.routePushFromUrl(content.richText.note.clickUrl)
              : PageUtils.toDupNamed(
                  '/articlePage',
                  parameters: {
                    'id': content.richText.opus.opusId.toString(),
                    'type': 'opus',
                  },
                );
      } else {
        color = colorScheme.secondary;
      }
      spanChildren.insert(
        0,
        TextSpan(text: uiTx('[笔记] '),
          style: TextStyle(color: color),
          recognizer: recognizer,
        ),
      );
    }

    return TextSpan(children: spanChildren);
  }

  Widget morePanel({
    required BuildContext context,
    required ReplyInfo item,
    required VoidCallback onDelete,
    required bool isSubReply,
  }) {
    late String message = item.content.message;
    final ownerMid = Int64(Accounts.main.mid);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final errorColor = colorScheme.error;
    final style = theme.textTheme.titleSmall!;

    return Padding(
      padding: .only(
        bottom: MediaQuery.viewPaddingOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: Get.back,
            borderRadius: Style.bottomSheetRadius,
            child: SizedBox(
              height: 35,
              child: Center(
                child: Container(
                  width: 32,
                  height: 3,
                  decoration: BoxDecoration(
                    color: colorScheme.outline,
                    borderRadius: const BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
          if (kDebugMode && GStorage.reply != null) ...[
            ListTile(
              onTap: () {
                Get.back();
                GStorage.reply!.put(
                  item.id.toString(),
                  (item.deepCopy()
                        ..unknownFields.clear()
                        ..replies.clear()
                        ..clearTrackInfo())
                      .writeToBuffer(),
                );
              },
              title: Text(
                'save to local',
                style: style.copyWith(color: colorScheme.primary),
              ),
            ),
            ListTile(
              onTap: () {
                Get.back();
                onDelete();
                GStorage.reply!.delete(item.id.toString());
              },
              title: Text(
                'remove from local',
                style: style.copyWith(color: colorScheme.primary),
              ),
            ),
            ListTile(
              onTap: () {
                Get.back();
                final oid = item.oid.toInt();
                final data =
                    (item.deepCopy()
                          ..unknownFields.clear()
                          ..replies.clear()
                          ..clearTrackInfo())
                        .writeToBuffer();
                GStorage.reply!.putAll({
                  for (var i = oid; i < oid + 1000; i++) i.toString(): data,
                });
              },
              title: Text(
                'save to local (x1000)',
                style: style.copyWith(color: colorScheme.primary),
              ),
            ),
          ],
          if (ownerMid == upMid || ownerMid == item.memberV2.basic.mid)
            ListTile(
              onTap: () async {
                Get.back();
                bool? isDelete = await showExpressiveDialog<bool>(
                  context: context,
                  builder: (context) {
                    final colorScheme = ColorScheme.of(context);
                    return AlertDialog(
                      title: Text(uiTx('删除评论')),
                      content: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: uiTx('确定删除这条评论吗？\n\n')),
                            if (ownerMid != item.memberV2.basic.mid.toInt()) ...[
                              TextSpan(
                                text: '@${item.memberV2.basic.name}',
                                style: TextStyle(
                                  color: colorScheme.primary,
                                ),
                              ),
                              const TextSpan(text: ':\n'),
                            ],
                            TextSpan(text: message),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(result: false),
                          child: Text(uiTx('取消'),
                            style: TextStyle(
                              color: colorScheme.outline,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.back(result: true),
                          child: Text(uiTx('确定')),
                        ),
                      ],
                    );
                  },
                );
                if (isDelete == null || !isDelete) {
                  return;
                }
                SmartDialog.showLoading(msg: uiTx('删除中...'));
                final res = await VideoHttp.replyDel(
                  type: item.type.toInt(),
                  oid: item.oid.toInt(),
                  rpid: item.id.toInt(),
                );
                SmartDialog.dismiss();
                if (res.isSuccess) {
                  SmartDialog.showToast(uiTx('删除成功'));
                  onDelete();
                } else {
                  SmartDialog.showToast(uiTxP('删除失败, {0}', [res]));
                }
              },
              minLeadingWidth: 0,
              leading: Icon(Icons.delete_outlined, color: errorColor, size: 19),
              title: Text(uiTx('删除'), style: style.copyWith(color: errorColor)),
            ),
          if (ownerMid != Int64.ZERO)
            ListTile(
              onTap: () {
                Get.back();

                final oid = item.oid;
                final rpid = item.id;

                autoWrapReportDialog(
                  context,
                  ReportOptions.commentReport,
                  withContent: ReportOptions.withContentReply,
                  contentRequired: ReportOptions.contentRequiredReply,
                  reportUrl:
                      'https://www.bilibili.com/h5/comment/report?oid=$oid&pageType=${item.type}&rpid=$rpid&platform=android&build=8430300&${ThemeUtils.themeUrl(colorScheme.isDark)}',
                  (reasonType, reasonDesc, banUid) async {
                    final res = await ReplyHttp.report(
                      rpid: rpid,
                      oid: oid,
                      reasonType: reasonType,
                      reasonDesc: reasonDesc,
                      banUid: banUid,
                    );
                    if (res.isSuccess) {
                      onDelete();
                    }
                    return res;
                  },
                );
              },
              minLeadingWidth: 0,
              leading: Icon(Icons.error_outline, color: errorColor, size: 19),
              title: Text(uiTx('举报'), style: style.copyWith(color: errorColor)),
            ),
          if (item.member.mid != Int64.ZERO)
            ListTile(
              onTap: () {
                final mid = item.member.mid.toInt();
                final rawName = item.member.name.trim();
                final name = rawName.isEmpty ? 'UID:$mid' : rawName;
                final mids = Map<int, String>.from(Pref.replyBlockedMids);
                mids[mid] = name;
                Pref.replyBlockedMids = mids;
                ReplyGrpc.replyBlockedMids = mids;
                Get.back();
                SmartDialog.showToast(uiTxP('已屏蔽 {0}', [name]));
              },
              minLeadingWidth: 0,
              leading: const Icon(Icons.person_off_outlined, size: 19),
              title: Text(uiTx('屏蔽用户'), style: style),
            ),
          if (replyLevel == 1 && !isSubReply && ownerMid == upMid)
            ListTile(
              onTap: () {
                Get.back();
                onToggleTop?.call(item);
              },
              minLeadingWidth: 0,
              leading: const Icon(Icons.vertical_align_top, size: 19),
              title: Text(
                '${replyItem.replyControl.isUpTop ? '取消' : ''}置顶',
                style: style,
              ),
            ),
          ListTile(
            onTap: () async {
              Get.back();
              // 复制口径与展示一致（3.10.32）：官方译文优先，再按条目 id 经
              // 评论取词；异步等译文到齐，避免界面已是译文、复制到手的却是原文。
              Utils.copyText(await displayMessageForCopy(item, isSubReply));
            },
            minLeadingWidth: 0,
            leading: const Icon(Icons.copy_all_outlined, size: 19),
            title: Text(uiTx('复制全部'), style: style),
          ),
          ListTile(
            onTap: () async {
              Get.back();
              showReplyCopyDialog(
                context,
                await displayMessageForCopy(item, isSubReply),
                item.content.emotes,
              );
            },
            minLeadingWidth: 0,
            leading: const Icon(Icons.copy_outlined, size: 19),
            title: Text(uiTx('自由复制'), style: style),
          ),
          ListTile(
            onTap: () {
              Get.back();
              SavePanel.toSavePanel(upMid: upMid, item: item);
            },
            minLeadingWidth: 0,
            leading: const Icon(Icons.save_alt, size: 19),
            title: Text(uiTx('保存评论'), style: style),
          ),
          if (kDebugMode || item.mid == ownerMid)
            ListTile(
              onTap: () {
                Get.back();
                onCheckReply?.call(item);
              },
              minLeadingWidth: 0,
              leading: const Icon(CustomIcons.shield_reply, size: 19),
              title: Text(uiTx('检查评论'), style: style),
            ),
        ],
      ),
    );
  }
}
