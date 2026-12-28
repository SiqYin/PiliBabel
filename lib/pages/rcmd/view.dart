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
    final child = Container(
      clipBehavior: .hardEdge,
      margin: const .symmetric(horizontal: Style.safeSpace),
      decoration: const BoxDecoration(borderRadius: Style.mdRadius),
      child: refreshIndicator(
        key: HomePreviewScope.of(context) ? null : controller.refreshKey,
        onRefresh: controller.onRefresh,
        child: CustomScrollView(
          controller: controller.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const .only(top: Style.cardSpace, bottom: 100),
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
    return switch (loadingState) {
      Loading() => _buildSkeleton,
      Success(:final response) =>
        response != null && response.isNotEmpty
            ? SliverGrid.builder(
                gridDelegate: gridDelegate,
                itemBuilder: (context, index) {
                  // 距末尾还有 6 项就预取下一页：此前只在最后一项构建时才触发，
                  // 等于「滚到底才开始一次网络往返」，海外 RTT 高时必然看到白块。
                  // 基类 queryData 自带 isLoading 在途去重，多触发几次不会重复请求。
                  // 启用单次加载上限时改由 _loadMoreOnScroll 在真正向下滚近底部时触发。
                  if (index >= response.length - 6 && Pref.rcmdLoadLimit == 0) {
                    controller.onLoadMore();
                  }
                  if (lastRefreshAt != null) {
                    if (lastRefreshAt == index) {
                      return GestureDetector(
                        onTap: () => controller
                          ..animateToTop()
                          ..onRefresh(),
                        child: Card(
                          child: Container(
                            alignment: Alignment.center,
                            padding: const .symmetric(horizontal: 10),
                            child: Text(uiTx('上次看到这里\n点击刷新'),
                              textAlign: .center,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final actualIndex = index > lastRefreshAt
                        ? index - 1
                        : index;
                    return index < 8
                        ? StaggeredEntrance(
                            index: index,
                            slideOffset: 10.0,
                            child: VideoCardV(
                              videoItem: response[actualIndex],
                              onRemove: () {
                                if (controller.lastRefreshAt != null &&
                                    actualIndex < controller.lastRefreshAt!) {
                                  controller.lastRefreshAt =
                                      controller.lastRefreshAt! - 1;
                                }
                                controller.loadingState
                                  ..value.data!.removeAt(actualIndex)
                                  ..refresh();
                              },
                            ),
                          )
                        : VideoCardV(
                            videoItem: response[actualIndex],

                            onRemove: () {
                              if (controller.lastRefreshAt != null &&
                                  actualIndex < controller.lastRefreshAt!) {
                                controller.lastRefreshAt =
                                    controller.lastRefreshAt! - 1;
                              }
                              controller.loadingState
                                ..value.data!.removeAt(actualIndex)
                                ..refresh();
                            },
                          );
                  } else {
                    return index < 8
                        ? StaggeredEntrance(
                            index: index,
                            slideOffset: 10.0,
                            child: VideoCardV(
                              videoItem: response[index],
                              onRemove: () => controller.loadingState
                                ..value.data!.removeAt(index)
                                ..refresh(),
                            ),
                          )
                        : VideoCardV(
                            videoItem: response[index],

                            onRemove: () => controller.loadingState
                              ..value.data!.removeAt(index)
                              ..refresh(),
                          );
                  }
                },
                itemCount: lastRefreshAt != null
                    ? response.length + 1
                    : response.length,
              )
            : HttpError(onReload: controller.onReload),
      Error(:final errMsg) => HttpError(
        errMsg: errMsg,
        onReload: controller.onReload,
      ),
    };
  }

  Widget get _buildSkeleton => SliverGrid(
    gridDelegate: gridDelegate,
    delegate: const SliverSingleChildDelegate(
      count: 10,
      child: VideoCardVSkeleton(),
    ),
  );
}
