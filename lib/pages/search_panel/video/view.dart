import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/common/widgets/sliver/sliver_floating_header.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/models/common/search/video_search_type.dart';
import 'package:PiliPlus/models/search/result.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/search_panel/video/controller.dart';
import 'package:PiliPlus/pages/search_panel/view.dart';
import 'package:PiliPlus/utils/grid.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SearchVideoPanel extends CommonSearchPanel {
  const SearchVideoPanel({
    super.key,
    required super.keyword,
    required super.tag,
    required super.searchType,
  });

  @override
  State<SearchVideoPanel> createState() => _SearchVideoPanelState();
}

class _SearchVideoPanelState
    extends
        CommonSearchPanelState<
          SearchVideoPanel,
          SearchVideoData,
          SearchVideoItemModel
        >
    with GridMixin {
  @override
  late final SearchVideoController controller;

  @override
  String? getTitle(SearchVideoItemModel item) => item.title;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      SearchVideoController(
        keyword: widget.keyword,
        searchType: widget.searchType,
        tag: widget.tag,
      ),
      tag: widget.searchType.name + widget.tag,
    );
  }

  @override
  Widget buildHeader(ThemeData theme) {
    return SliverFloatingHeaderWidget(
      backgroundColor: theme.colorScheme.surface,
      child: Padding(
        padding: const .fromLTRB(12, 4, 12, 6),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Obx(() {
                  final isExpressive = AppDesignConfig.isExpressive;
                  if (Get.isRegistered<UiTranslateService>()) {
                    UiTranslateService.to.revision.value;
                  }
                  final selected = controller.selectedType.value;
                  return Wrap(
                    spacing: isExpressive ? 6 : 2,
                    runSpacing: 4,
                    children: [
                      for (final e in ArchiveFilterType.values)
                        SearchText(
                          fontSize: 13,
                          text: e.desc,
                          translate: true,
                          padding: isExpressive
                              ? const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                )
                              : const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                          borderRadius: isExpressive
                              ? AppShapes.pillBorderRadius
                              : const BorderRadius.all(Radius.circular(6)),
                          bgColor: selected == e
                              ? (isExpressive
                                    ? theme.colorScheme.secondaryContainer
                                    : Colors.transparent)
                              : (isExpressive
                                    ? theme.colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.45)
                                    : Colors.transparent),
                          textColor: selected == e
                              ? (isExpressive
                                    ? theme.colorScheme.onSecondaryContainer
                                    : theme.colorScheme.primary)
                              : (isExpressive
                                    ? theme.colorScheme.onSurfaceVariant
                                    : theme.colorScheme.outline),
                          onTap: (_) => controller
                            ..order = e.name
                            ..selectedType.value = e
                            ..onSortSearch(getBack: false),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 18, child: VerticalDivider(width: 12)),
            const SizedBox(width: 3),
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                tooltip: uiTx('筛选'),
                style: const ButtonStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                onPressed: () => controller.onShowFilterDialog(context),
                icon: Obx(() => Icon(
                  controller.includeKeywords.isNotEmpty ||
                          controller.excludeKeywords.isNotEmpty
                      ? Icons.filter_list
                      : Icons.filter_list_off,
                  size: 18,
                  color: theme.colorScheme.primary,
                )),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget buildList(ThemeData theme, List<SearchVideoItemModel> list) {
    return SliverGrid.builder(
      gridDelegate: gridDelegate,
      itemBuilder: (context, index) {
        if (index == list.length - 1) {
          controller.onLoadMore();
        }
        return VideoCardH(
          videoItem: list[index],
          translate: !controller.searchInSourceLanguage,
          onRemove: () => controller.loadingState
            ..value.data!.removeAt(index)
            ..refresh(),
        );
      },
      itemCount: list.length,
    );
  }

  @override
  Widget get buildLoading => gridSkeleton;
}
