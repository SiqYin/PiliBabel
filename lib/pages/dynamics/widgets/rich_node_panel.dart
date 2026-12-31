import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'dart:io' show Platform;

import 'package:PiliPlus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/http/dynamics.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/search.dart';
import 'package:PiliPlus/models/common/image_preview_type.dart'
    show SourceModel;
import 'package:PiliPlus/models/dynamics/result.dart';
import 'package:PiliPlus/pages/article/view.dart';
import 'package:PiliPlus/pages/dynamics/widgets/vote.dart';
import 'package:PiliPlus/services/ui_translate/rich_text_merge.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/parse_string.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

// 富文本
TextSpan? richNode(
  BuildContext context, {
  required ThemeData theme,
  required DynamicItemModel item,
}) {
  try {
    if (Get.isRegistered<UiTranslateService>()) {
      UiTranslateService.to.revision.value;
    }
    late final style = TextStyle(color: theme.colorScheme.primary);
    final List<InlineSpan> prefixSpans = [];
    final List<RichSegment<InlineSpan>> segments = [];
    final List<InlineSpan> suffixSpans = [];

    final moduleDynamic = item.modules.moduleDynamic;
    List<RichTextNodeItem>? richTextNodes;
    if (moduleDynamic?.desc case final desc?) {
      richTextNodes = desc.richTextNodes;
      if (richTextNodes == null || richTextNodes.isEmpty) {
        return TextSpan(text: uiTxTight(desc.text ?? ''));
      }
    } else if (moduleDynamic?.major?.opus case DynamicOpusModel(
      :final title,
      :final summary,
    )) {
      // 动态页面 richTextNodes 层级可能与主页动态层级不同
      richTextNodes = summary?.richTextNodes;
      if (title != null && title.isNotEmpty) {
        if (richTextNodes == null || richTextNodes.isEmpty) {
          return TextSpan(
            text: uiTxTight(title),
            style: TextStyle(fontWeight: theme.bold),
          );
        } else {
          prefixSpans.add(
            TextSpan(
              text: '${uiTxTight(title)}\n',
              style: TextStyle(fontWeight: theme.bold),
            ),
          );
        }
      }
    }

    if (richTextNodes == null || richTextNodes.isEmpty) {
      return null;
    } else {
      for (final i in richTextNodes) {
        switch (i.type) {
          case 'RICH_TEXT_NODE_TYPE_TEXT':
            final origText = i.origText ?? '';
            if (origText.isNotEmpty) {
              segments.add(RichTextSegment<InlineSpan>(origText));
            }
            break;
          // 表情
          case 'RICH_TEXT_NODE_TYPE_EMOJI' when (i.emoji != null):
            final size = i.emoji!.size * 20.0;
            segments.add(
              RichTokenSegment<InlineSpan>(
                WidgetSpan(
                  rawText: i.origText,
                  child: NetworkImgLayer(
                    src: i.emoji!.url,
                    type: .emote,
                    width: size,
                    height: size,
                  ),
                ),
              ),
            );
            break;
          // @用户
          case 'RICH_TEXT_NODE_TYPE_AT':
            final hasPreceding = prefixSpans.isNotEmpty || segments.isNotEmpty;
            segments.add(
              RichTokenSegment<InlineSpan>(
                TextSpan(
                  text: '${hasPreceding ? ' ' : ''}${i.text}',
                  style: style,
                  recognizer: NoDeadlineTapGestureRecognizer()
                    ..onTap = () => Get.toNamed('/member?mid=${i.rid}'),
                ),
              ),
            );
            break;
          // 话题
          case 'RICH_TEXT_NODE_TYPE_TOPIC':
            segments.add(
              RichTokenSegment<InlineSpan>(
                TextSpan(
                  text: i.origText,
                  style: style,
                  recognizer: NoDeadlineTapGestureRecognizer()
                    ..onTap = () => Get.toNamed(
                      '/searchResult',
                      parameters: {
                        'keyword': i.origText!.substring(
                          1,
                          i.origText!.length - 1,
                        ),
                      },
                    ),
                ),
              ),
            );
            break;
          // 网页链接
          case 'RICH_TEXT_NODE_TYPE_WEB':
            final hasLink = i.jumpUrl?.isNotEmpty ?? false;
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.link,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: i.text,
                    style: style,
                    recognizer: hasLink
                        ? (NoDeadlineTapGestureRecognizer()
                            ..onTap = () => PageUtils.handleWebview(i.jumpUrl!))
                        : null,
                  ),
                ),
              );
            break;
          // 投票
          case 'RICH_TEXT_NODE_TYPE_VOTE':
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      size: 20,
                      Icons.bar_chart_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: uiTxP('投票：{0}', [uiTx(i.text ?? '')]),
                    style: style,
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () => showVoteDialog(
                        context,
                        int.parse(i.rid!),
                        parseIntOrNull(item.basic?.commentIdStr),
                      ),
                  ),
                ),
              );
            break;
          // 抽奖
          case 'RICH_TEXT_NODE_TYPE_LOTTERY':
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.redeem_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: '${i.origText} ',
                    style: style,
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () => Get.toNamed(
                        '/webview',
                        parameters: {
                          'url':
                              'https://www.bilibili.com/h5/lottery/result?business_id=${item.idStr}',
                        },
                      ),
                  ),
                ),
              );
            break;
          case 'RICH_TEXT_NODE_TYPE_GOODS':
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: '${i.text} ',
                    style: style,
                    recognizer: i.jumpUrl == null
                        ? null
                        : (NoDeadlineTapGestureRecognizer()
                            ..onTap = () => PageUtils.handleWebview(i.jumpUrl!)),
                  ),
                ),
              );
            break;
          // 投稿
          case 'RICH_TEXT_NODE_TYPE_BV':
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.play_circle_outline_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: '${i.text} ',
                    style: style,
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () async {
                        try {
                          final res = await SearchHttp.ab2cWithDimension(
                            bvid: i.rid,
                          );
                          final cid = res?.cid;
                          if (cid != null) {
                            PageUtils.toVideoPage(
                              bvid: i.rid,
                              cid: cid,
                              dimension: res!.dimension,
                              title: res.title,
                            );
                          }
                        } catch (err) {
                          SmartDialog.showToast(err.toString());
                        }
                      },
                  ),
                ),
              );
            break;
          case 'RICH_TEXT_NODE_TYPE_VIEW_PICTURE':
            if (i.pics?.isNotEmpty == true) {
              segments
                ..add(const RichBreakSegment<InlineSpan>(TextSpan(text: '\n')))
                ..add(
                  RichBreakSegment<InlineSpan>(
                    WidgetSpan(
                      child: ImageGridView(
                        fullScreen: true,
                        picArr: i.pics!
                            .map(
                              (item) => ImageModel(
                                url: item.src ?? '',
                                width: item.width,
                                height: item.height,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                );
            } else {
              segments.add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: i.text,
                    style: style,
                    recognizer: NoDeadlineTapGestureRecognizer()
                      ..onTap = () {
                        void onView(List<OpusPicModel> list) {
                          PageUtils.imageView(
                            imgList: list
                                .map((e) => SourceModel(url: e.src!))
                                .toList(),
                          );
                        }

                        if (i.pics?.isNotEmpty == true) {
                          onView(i.pics!);
                          return;
                        }
                        if (i.dynPic?.isNotEmpty == true) {
                          onView(i.dynPic!);
                          return;
                        }

                        DynamicsHttp.dynPic(i.rid).then((res) {
                          if (res case Success(:final response)) {
                            if (Platform.isAndroid) {
                              i.pics = response;
                            } else {
                              i.dynPic = response;
                            }
                            if (response != null && response.isNotEmpty) {
                              onView(response);
                            }
                          } else {
                            res.toast();
                          }
                        });
                      },
                  ),
                ),
              );
            }
            break;
          case 'RICH_TEXT_NODE_TYPE_OGV_SEASON':
            segments
              ..add(
                RichTokenSegment<InlineSpan>(
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.play_circle_outline_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )
              ..add(
                RichTokenSegment<InlineSpan>(
                  TextSpan(
                    text: i.text,
                    style: style,
                    recognizer: i.jumpUrl == null
                        ? null
                        : (NoDeadlineTapGestureRecognizer()
                            ..onTap = () => PageUtils.handleWebview(i.jumpUrl!)),
                  ),
                ),
              );
            break;
          default:
            segments.add(
              RichTokenSegment<InlineSpan>(
                TextSpan(
                  text: i.text,
                  style: style,
                  recognizer: i.jumpUrl == null
                      ? null
                      : (NoDeadlineTapGestureRecognizer()
                          ..onTap = () => PageUtils.handleWebview(i.jumpUrl!)),
                ),
              ),
            );
            break;
        }
      }
      if (moduleDynamic?.major?.opus?.redirect ?? false) {
        suffixSpans.add(
          TextSpan(
            text: '\n${uiTx(DynamicOpusModel.redirectText)}',
            style: style,
            recognizer: (NoDeadlineTapGestureRecognizer()
              ..onTap = () => ArticlePage.toArticlePage(
                id: item.idStr.toString(),
                type: .opus,
              )),
          ),
        );
      }
      final mergedSpans =
          RichTextTranslationMerger.mergeAndTranslate<InlineSpan, InlineSpan>(
            segments,
            translate: uiTxTight,
            buildText: (text) => TextSpan(text: text),
            buildToken: (span) => span,
          );
      return TextSpan(
        children: <InlineSpan>[...prefixSpans, ...mergedSpans, ...suffixSpans],
        style: const TextStyle(height: 1.65),
      );
    }
  } catch (err) {
    if (kDebugMode) debugPrint('❌rich_node_panel err: $err');
    return null;
  }
}
