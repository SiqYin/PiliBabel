import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/common/skeleton/video_card_v.dart';
import 'package:PiliPlus/common/sliver_single_child_delegate.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/refresh_indicator.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_v.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/pages/rcmd/widgets/rcmd_last_seen_divider.dart';
import 'package:PiliPlus/pages/home/home_preview_scope.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class RcmdPage extends StatefulWidget {
  const RcmdPage({super.key});

  @override
  State<RcmdPage> createState() => _RcmdPageState();
}

class _RcmdPageState extends State<RcmdPage>
    with AutomaticKeepAliveClientMixin {
  final controller = Get.put(RcmdController());

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = ColorScheme.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final topGlassInset = GlassOverlayScope.topInsetOf(context);
    final child = Container(
      clipBehavior: .hardEdge,
      margin: const .symmetric(horizontal: Style.safeSpace),
      decoration: const BoxDecoration(borderRadius: Style.mdRadius),
      child: refreshIndicator(
        key: HomePreviewScope.of(context) ? null : controller.refreshKey,
        edgeOffset: topGlassInset,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: .only(
                top: Style.cardSpace + topGlassInset,
                bottom: AppLayoutMetrics.bottomFeedPadding(screenSize),
              ),
              sliver: Obx(
                () => _buildBody(colorScheme, controller.loadingState.value),
              ),
            ),
          ],
        ),
      ),
    );
    if (PlatformUtils.isDesktop && Pref.showRefreshFAB) {
      return ScaffoldLayout(
        body: child,
        fab: Padding(
          padding: const .only(right: 16, bottom: 96),
          child: FloatingActionButton(
            tooltip: uiTx('刷新'),
            onPressed: controller.toTopAndRefresh,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
            child: const Icon(Icons.refresh),
          ),
        ),
      );
    }
    return child;
  }

  SliverGridDelegateWithExtentAndRatio get gridDelegate => SliverGridDelegateWithExtentAndRatio(
    mainAxisSpacing: Style.cardSpace,
    crossAxisSpacing: Style.cardSpace,
    maxCrossAxisExtent: Pref.recommendCardWidth,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent:
        MediaQuery.textScalerOf(context).scale(90) +
        (Pref.videoTitleFull ? 38 : 0),
  );

  Widget _buildBody(
    ColorScheme colorScheme,
    LoadingState<List<dynamic>?> loadingState,
  ) {
    final lastRefreshAt = controller.lastRefreshAt;
    final epoch = controller.refreshEpoch;
    final insertedCount = controller.lastInsertedCount;
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? () {
                final splitAt =
                    (lastRefreshAt != null &&
                        lastRefreshAt > 0 &&
                        lastRefreshAt < response.length)
                    ? lastRefreshAt
                    : null;
                if (splitAt == null) {
                  return SliverGrid.builder(
                    gridDelegate: gridDelegate,
                    itemCount: response.length,
                    itemBuilder: (context, index) => _buildVideoCard(
                      response,
                      index,
                      epoch: epoch,
                      insertedCount: insertedCount,
                    ),
                  );
                }
                final divider = RcmdLastSeenDivider(
                  onTap: () => controller
                    ..animateToTop()
                    ..onRefresh(),
                );
                return SliverMainAxisGroup(
                  slivers: [
                    SliverGrid.builder(
                      gridDelegate: gridDelegate,
                      itemCount: splitAt,
                      itemBuilder: (context, index) => _buildVideoCard(
                        response,
                        index,
                        epoch: epoch,
                        insertedCount: insertedCount,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: epoch > 1 && insertedCount > 0
                          ? StaggeredEntrance(
                              key: ValueKey('rcmd_shift_div_$epoch'),
                              index: 0,
                              style: EntranceStyle.shiftDown,
                              child: divider,
                            )
                          : divider,
                    ),
                    SliverGrid.builder(
                      gridDelegate: gridDelegate,
                      itemCount: response.length - splitAt,
                      itemBuilder: (context, index) => _buildVideoCard(
                        response,
                        splitAt + index,
                        epoch: epoch,
                        insertedCount: insertedCount,
                      ),
                    ),
                  ],
                );
              }()
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget _buildVideoCard(
    List<dynamic> response,
    int actualIndex, {
    required int epoch,
    required int insertedCount,
  }) {
    // 距末尾还有 6 项就预取下一页：此前只在最后一项构建时才触发，
    // 等于「滚到底才开始一次网络往返」，海外 RTT 高时必然看到白块。
    // 基类 queryData 自带 isLoading 在途去重，多触发几次不会重复请求。
    // 启用单次加载上限时改由 _loadMoreOnScroll 在真正向下滚近底部时触发。
    if (actualIndex >= response.length - 6 && Pref.rcmdLoadLimit == 0) {
      controller.onLoadMore();
    }
    final isNewPop =
        actualIndex < 8 && (insertedCount == 0 || actualIndex < insertedCount);
    final isShiftedOld =
        epoch > 1 &&
        insertedCount > 0 &&
        actualIndex >= insertedCount &&
        actualIndex < insertedCount + 10;

    final card = VideoCardV(
      videoItem: response[actualIndex],
      onRemove: () {
        if (controller.lastRefreshAt != null) {
          if (actualIndex < controller.lastRefreshAt!) {
            final next = controller.lastRefreshAt! - 1;
            controller.lastRefreshAt = next > 0 ? next : null;
          } else if (controller.lastRefreshAt! >= response.length - 1) {
            controller.lastRefreshAt = null;
          }
        }
        controller.loadingState
          ..value.data!.removeAt(actualIndex)
          ..refresh();
      },
    );

    if (isNewPop) {
      return StaggeredEntrance(
        key: ValueKey('rcmd_pop_${epoch}_$actualIndex'),
        index: actualIndex,
        style: EntranceStyle.bubblePop,
        child: card,
      );
    }
    if (isShiftedOld) {
      return StaggeredEntrance(
        key: ValueKey('rcmd_shift_${epoch}_$actualIndex'),
        index: 0,
        style: EntranceStyle.shiftDown,
        child: card,
      );
    }
    return card;
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
