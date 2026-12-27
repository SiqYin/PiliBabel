import 'dart:math';

import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/pages/video/related/controller.dart';
import 'package:PiliPlus/utils/extension/get_ext.dart';
import 'package:PiliPlus/utils/grid.dart' as grid_util;
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

const _kBaseMainAxisExtent = 110.0;
const _kCardVerticalPadding = 10.0;
const _kMinTitleMetadataGap = 6.0;

@visibleForTesting
double measureRelatedVideoMainAxisExtent(
  BuildContext context, {
  bool titleFull = false,
}) {
  final textScaler = MediaQuery.textScalerOf(context);
  final textDirection = Directionality.of(context);
  final locale = Localizations.maybeLocaleOf(context);
  final defaultTextStyle = DefaultTextStyle.of(context);
  final defaultStyle = defaultTextStyle.style;
  final textHeightBehavior =
      defaultTextStyle.textHeightBehavior ??
      DefaultTextHeightBehavior.maybeOf(context);
  final titleFontSize = Theme.of(context).textTheme.bodyMedium!.fontSize!;
  final boldText = MediaQuery.boldTextOf(context);
  final lineHeightOverride = MediaQuery.maybeLineHeightScaleFactorOverrideOf(
    context,
  );
  final letterSpacingOverride = MediaQuery.maybeLetterSpacingOverrideOf(
    context,
  );
  final wordSpacingOverride = MediaQuery.maybeWordSpacingOverrideOf(context);

  double measureHeight(String text, TextStyle style, int maxLines) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      locale: locale,
      maxLines: maxLines,
      textHeightBehavior: textHeightBehavior,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  final titleStyle = defaultStyle.merge(
    TextStyle(
      fontSize: titleFontSize,
      height: lineHeightOverride ?? 1.42,
      letterSpacing: letterSpacingOverride ?? 0.3,
      wordSpacing: wordSpacingOverride,
      fontWeight: boldText ? FontWeight.bold : null,
    ),
  );
  final metaStyle = defaultStyle.copyWith(
    fontSize: 12,
    height: lineHeightOverride,
    fontWeight: boldText ? FontWeight.bold : null,
    letterSpacing: letterSpacingOverride,
    wordSpacing: wordSpacingOverride,
  );

  final maxLines = titleFull ? 4 : 2;
  final sampleTitle = List.filled(maxLines, '国Ag').join('\n');
  final titleHeight = measureHeight(sampleTitle, titleStyle, maxLines);
  final ownerHeight = measureHeight(
    '国Ag',
    metaStyle.copyWith(height: lineHeightOverride ?? 1),
    1,
  );
  final statHeight = max(13.0, measureHeight('1.2万Ag', metaStyle, 1));
  final contentHeight =
      titleHeight + _kMinTitleMetadataGap + ownerHeight + 3 + statHeight;

  final baseExtent =
      _kBaseMainAxisExtent + (titleFull ? 38.0 : 0.0);
  return max(
    baseExtent,
    (contentHeight + _kCardVerticalPadding).ceilToDouble(),
  );
}

class RelatedVideoPanel extends StatefulWidget {
  const RelatedVideoPanel({super.key, required this.heroTag});
  final String heroTag;
  @override
  State<RelatedVideoPanel> createState() => _RelatedVideoPanelState();
}

class _RelatedVideoPanelState extends State<RelatedVideoPanel>
    with grid_util.GridMixin {
  late final RelatedController _relatedController;

  /// 相关视频固定单列：VideoCardH 是横向卡片，`GridMixin` 默认按
  /// `smallCardWidth * 2` 自适应，窗口播放时侧边栏变宽会被挤成两竖列
  /// （issue #12）。这里覆盖为单列 delegate，并按实际字号测量行高避免大字号错位。
  @override
  grid_util.SliverGridDelegateWithMaxCrossAxisExtent get gridDelegate =>
      grid_util.SliverGridDelegateWithMaxCrossAxisExtent(
        mainAxisSpacing: 2,
        mainAxisExtent: measureRelatedVideoMainAxisExtent(
          context,
          titleFull: Pref.videoTitleFull,
        ),
        maxCrossAxisExtent: double.infinity,
      );

  @override
  void initState() {
    super.initState();
    _relatedController = Get.putOrFind(
      RelatedController.new,
      tag: widget.heroTag,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.only(top: 7, bottom: 100),
      sliver: Obx(() => _buildBody(_relatedController.loadingState.value)),
    );
  }

  Widget _buildBody(LoadingState<List<HotVideoItemModel>?> loadingState) {
    return switch (loadingState) {
      Loading() => gridSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  return VideoCardH(
                    videoItem: response[index],
                    adaptive: true,
                    onRemove: () => _relatedController.loadingState
                      ..value.data!.removeAt(index)
                      ..refresh(),
                  );
                },
                itemCount: response.length,
              )
            : const SliverToBoxAdapter(),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: _relatedController.onReload,
      ),
    };
  }
}
