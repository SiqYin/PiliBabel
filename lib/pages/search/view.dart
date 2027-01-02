import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:convert';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/disabled_icon.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models_new/search/search_rcmd/data.dart';
import 'package:PiliPlus/pages/search/controller.dart';
import 'package:PiliPlus/pages/search/widgets/hot_keyword.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/utils/em.dart' show Em;
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _tag = Utils.generateRandomString(6);
  late final SSearchController _searchController;
  late ThemeData theme;
  late bool isPortrait;
  late EdgeInsets padding;

  late final bool _useSearchHero;
  Animation<double>? _routeAnimation;
  bool _focusScheduled = false;
  bool _didInitialFocus = false;

  @override
  void initState() {
    super.initState();
    _searchController = Get.put(SSearchController(_tag), tag: _tag);
    PrewarmStrings.warmSearch();
    _useSearchHero =
        Get.arguments is Map && (Get.arguments as Map)['heroSearchBar'] == true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    theme = Theme.of(context);
    padding = MediaQuery.viewPaddingOf(context);
    isPortrait = MediaQuery.sizeOf(context).isPortrait;
    _scheduleInitialFocusIfNeeded();
  }

  void _scheduleInitialFocusIfNeeded() {
    if (_focusScheduled) return;
    _focusScheduled = true;
    if (!_useSearchHero ||
        AppDesignConfig.effectiveMotion(context) == AppMotionLevel.off) {
      return;
    }
    final route = ModalRoute.of(context);
    final anim = route?.animation;
    if (anim == null) {
      _focusSearchFieldAfterFrame();
      return;
    }
    if (!route!.offstage && anim.status == AnimationStatus.completed) {
      _focusSearchFieldAfterFrame();
      return;
    }
    // 即使首幀處於 offstage=true 也立刻掛上監聽：_ModalScopeStatus 不因 offstage 重建，
    // 但 route.animation (_animationProxy) 在 offstage 解除後會切換至真實轉場並在完成時觸發 completed。
    _routeAnimation = anim;
    anim.addStatusListener(_onRouteAnimationStatus);
    if (route.offstage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _didInitialFocus) return;
          final r = ModalRoute.of(context);
          if (r != null &&
              !r.offstage &&
              anim.status == AnimationStatus.completed) {
            _routeAnimation?.removeStatusListener(_onRouteAnimationStatus);
            _applyValidSelectionAndFocus();
          }
        });
      });
    }
  }

  void _onRouteAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        !(ModalRoute.of(context)?.offstage ?? false)) {
      _routeAnimation?.removeStatusListener(_onRouteAnimationStatus);
      _focusSearchFieldAfterFrame();
    }
  }

  void _focusSearchFieldAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _didInitialFocus) return;
      if (_searchController.searchFocusNode.context == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _didInitialFocus) return;
          _applyValidSelectionAndFocus();
        });
        return;
      }
      _applyValidSelectionAndFocus();
    });
  }

  void _applyValidSelectionAndFocus() {
    if (_didInitialFocus) return;
    _didInitialFocus = true;
    final ctrl = _searchController.controller;
    if (!ctrl.selection.isValid) {
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    }
    _searchController.searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteAnimationStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trending = _searchController.enableTrending
        ? _buildHotSearch()
        : null;
    final rcmd = _searchController.enableSearchRcmd
        ? _buildHotSearch(isTrending: false)
        : null;

    final isExpressive = AppDesignConfig.isExpressive;
    final appBarTopInset = isExpressive
        ? kToolbarHeight + padding.top
        : 0.0;

    return BackdropGroup(
      child: SimpleScaffold(
        extendBodyBehindAppBar: isExpressive,
        appBar: _buildAppBar,
        body: Padding(
          padding: .only(left: padding.left, right: padding.right),
          child: ViewInsetsSafeArea(
            child: CustomScrollView(
              slivers: [
                if (appBarTopInset > 0)
                  SliverPadding(padding: EdgeInsets.only(top: appBarTopInset)),
                if (_searchController.searchSuggestion) _buildSearchSuggest(),
              if (isPortrait) ...[
                ?trending,
                _buildHistory,
                ?rcmd,
              ] else if (trending != null || rcmd != null)
                SliverCrossAxisGroup(
                  slivers: [
                    SliverMainAxisGroup(slivers: [?trending, ?rcmd]),
                    _buildHistory,
                  ],
                )
              else
                _buildHistory,
              SliverPadding(padding: .only(bottom: padding.bottom)),
            ],
          ),
        ),
      ),
      ),
    );
  }

  void _focusSearchFieldOnTap() {
    final ctrl = _searchController.controller;
    if (!ctrl.selection.isValid) {
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    }
    _searchController.searchFocusNode.requestFocus();
  }

  Widget _buildSearchField() {
    final useHero =
        _useSearchHero &&
        AppDesignConfig.effectiveMotion(context) != AppMotionLevel.off;
    final field = TextField(
      autofocus: !useHero,
      focusNode: _searchController.searchFocusNode,
      controller: _searchController.controller,
      textInputAction: TextInputAction.search,
      showCursor: true,
      cursorColor: theme.colorScheme.primary,
      cursorWidth: 2.0,
      cursorRadius: const Radius.circular(1.0),
      textAlignVertical: TextAlignVertical.center,
      style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 15),
      onTap: _focusSearchFieldOnTap,
      onChanged: _searchController.onChange,
      decoration: InputDecoration(
        visualDensity: .standard,
        isDense: AppDesignConfig.isExpressive,
        contentPadding: EdgeInsets.zero,
        hintText: _searchController.hintText ?? uiTx('搜索'),
        hintStyle: TextStyle(color: theme.colorScheme.outline),
        border: InputBorder.none,
      ),
      onSubmitted: (value) => _searchController.submit(),
    );
    if (!AppDesignConfig.isExpressive) return field;

    Widget pill = GlassSurface(
      tier: GlassTier.subtle,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      borderRadius: AppShapes.pillBorderRadius,
      child: field,
    );
    pill = MouseRegion(
      cursor: SystemMouseCursors.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focusSearchFieldOnTap,
        child: pill,
      ),
    );
    if (useHero) {
      pill = Hero(
        tag: AppShapes.homeSearchBarHeroTag,
        flightShuttleBuilder:
            (
              flightContext,
              animation,
              flightDirection,
              fromHeroContext,
              toHeroContext,
            ) => Material(
              type: MaterialType.transparency,
              child: GlassSurface(
                tier: GlassTier.subtle,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: AlignmentDirectional.centerStart,
                borderRadius: AppShapes.pillBorderRadius,
                child: Text(
                  _searchController.hintText ?? uiTx('搜索'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.colorScheme.outline,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
        child: Material(type: MaterialType.transparency, child: pill),
      );
    }
    return pill;
  }

  PreferredSizeWidget get _buildAppBar {
    return GlassAppBar(
      shape: Border(
        bottom: BorderSide(
          color: theme.dividerColor.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      actions: [
        Obx(
          () => _searchController.showUidBtn.value
              ? IconButton(
                  tooltip: uiTx('UID搜索用户'),
                  icon: const Icon(Icons.person_outline, size: 22),
                  onPressed: () => Get.toNamed(
                    '/member?mid=${_searchController.controller.text}',
                  ),
                )
              : const SizedBox.shrink(),
        ),
        IconButton(
          tooltip: uiTx('清空'),
          icon: const Icon(Icons.clear, size: 22),
          onPressed: _searchController.onClear,
        ),
        IconButton(
          tooltip: uiTx('搜索'),
          onPressed: _searchController.submit,
          icon: const Icon(Icons.search, size: 22),
        ),
        const SizedBox(width: 10),
      ],
      title: _buildSearchField(),
    );
  }

  Widget _buildSearchSuggest() {
    return Obx(() {
      final list = _searchController.searchSuggestList;
      return list.isNotEmpty &&
              list.first.term != null &&
              _searchController.controller.text != ''
          ? SliverList.list(
              children: list
                  .map(
                    (item) => InkWell(
                      borderRadius: const .all(.circular(4)),
                      onTap: () => _searchController.onClickKeyword(item.term!),
                      child: Padding(
                        padding: const .only(left: 20, top: 9, bottom: 9),
                        child: Text.rich(
                          TextSpan(
                            children: Em.regTitle(item.textRich)
                                .map(
                                  (e) => TextSpan(
                                    text: e.text,
                                    style: e.isEm
                                        ? TextStyle(
                                            fontWeight: theme.bold,
                                            color: theme.colorScheme.primary,
                                          )
                                        : null,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            )
          : const SliverToBoxAdapter();
    });
  }

  Widget _buildHotSearch({
    bool isTrending = true,
  }) {
    final text = Obx(
      () => Text(
        uiTx(isTrending ? '大家都在搜' : '搜索发现'),
        strutStyle: const StrutStyle(leading: 0, height: 1),
        style: theme.textTheme.titleMedium!.copyWith(
          height: 1,
          fontWeight: theme.bold,
        ),
      ),
    );
    final outline = theme.colorScheme.outline;
    final secondary = theme.colorScheme.secondary;
    final style = TextStyle(
      height: 1,
      fontSize: 13,
      color: outline,
    );
    return SliverPadding(
      padding: .fromLTRB(
        10,
        !isTrending && (isPortrait || _searchController.enableTrending)
            ? 4
            : 25,
        4,
        25,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverPadding(
            padding: const .fromLTRB(6, 0, 6, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: .spaceBetween,
                children: [
                  isTrending
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            text,
                            const SizedBox(width: 14),
                            TextButton(
                              style: const ButtonStyle(
                                visualDensity: .compact,
                                tapTargetSize: .shrinkWrap,
                                padding: WidgetStatePropertyAll(
                                  .symmetric(horizontal: 10),
                                ),
                              ),
                              onPressed: () => Get.toNamed('/searchTrending'),
                              child: Row(
                                children: [
                                  Text(uiTx('完整榜单'),
                                    strutStyle: const StrutStyle(
                                      leading: 0,
                                      height: 1,
                                    ),
                                    style: style,
                                  ),
                                  Icon(
                                    size: 18,
                                    Icons.keyboard_arrow_right,
                                    color: outline,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : text,
                  TextButton.icon(
                    style: const ButtonStyle(
                      visualDensity: .compact,
                      tapTargetSize: .shrinkWrap,
                      padding: WidgetStatePropertyAll(
                        .symmetric(horizontal: 10),
                      ),
                    ),
                    onPressed: isTrending
                        ? _searchController.queryTrendingList
                        : _searchController.queryRecommendList,
                    icon: Icon(
                      Icons.refresh_outlined,
                      size: 18,
                      color: secondary,
                    ),
                    label: Text(uiTx('刷新'),
                      strutStyle: const StrutStyle(leading: 0, height: 1),
                      style: TextStyle(height: 1, color: secondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Obx(
            () => _buildHotKey(
              isTrending
                  ? _searchController.trendingState.value
                  : _searchController.recommendData.value,
              isTrending,
            ),
          ),
        ],
      ),
    );
  }

  Widget get _buildHistory {
    return Obx(
      () {
        final list = _searchController.historyList;
        if (list.isEmpty) {
          return const SliverToBoxAdapter();
        }
        final secondary = theme.colorScheme.secondary;
        return SliverPadding(
          padding: .fromLTRB(
            10,
            !isPortrait
                ? 25
                : _searchController.enableTrending
                ? 0
                : 6,
            6,
            25,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverPadding(
                padding: const .fromLTRB(6, 0, 6, 6),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(uiTx('搜索历史'),
                        strutStyle: const StrutStyle(leading: 0, height: 1),
                        style: theme.textTheme.titleMedium!.copyWith(
                          height: 1,
                          fontWeight: theme.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _recordBtn,
                      _exportBtn,
                      const Spacer(),
                      TextButton.icon(
                        style: const ButtonStyle(
                          visualDensity: .compact,
                          tapTargetSize: .shrinkWrap,
                          padding: WidgetStatePropertyAll(
                            .symmetric(horizontal: 10),
                          ),
                        ),
                        onPressed: _searchController.onClearHistory,
                        icon: Icon(
                          Icons.clear_all_outlined,
                          size: 18,
                          color: secondary,
                        ),
                        label: Text(uiTx('清空'),
                          style: TextStyle(height: 1, color: secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in list)
                      SearchText(
                        text: e,
                        onTap: _searchController.onClickKeyword,
                        onLongPress: _searchController.onLongSelect,
                        fontSize: 14,
                        height: 1,
                        padding: const .symmetric(horizontal: 11, vertical: 8),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget get _recordBtn => Obx(
    () {
      bool enable = _searchController.recordSearchHistory.value;
      return IconButton(
        iconSize: 22,
        tooltip: enable ? uiTx('记录搜索') : uiTx('无痕搜索'),
        icon: DisabledIcon(
          disable: !enable,
          child: Icon(
            Icons.history,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
          ),
        ),
        style: const ButtonStyle(
          visualDensity: .comfortable,
          tapTargetSize: .shrinkWrap,
          padding: WidgetStatePropertyAll(.zero),
        ),
        onPressed: () {
          enable = !enable;
          _searchController.recordSearchHistory.value = enable;
          GStorage.setting.put(
            SettingBoxKey.recordSearchHistory,
            enable,
          );
        },
      );
    },
  );

  Widget get _exportBtn => IconButton(
    iconSize: 22,
    tooltip: uiTx('导入/导出历史记录'),
    icon: Icon(
      Icons.import_export_outlined,
      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
    ),
    style: const ButtonStyle(
      visualDensity: .comfortable,
      tapTargetSize: .shrinkWrap,
      padding: WidgetStatePropertyAll(.zero),
    ),
    onPressed: () => showImportExportDialog<List>(
      context,
      title: uiTx('历史记录'),
      localFileName: () => 'search',
      onExport: () => jsonEncode(_searchController.historyList),
      onImport: (json) {
        final list = List<String>.from(json);
        _searchController.historyList.value = list;
        GStorage.historyWord.put('cacheList', list);
      },
    ),
  );

  Widget _buildHotKey(
    LoadingState<SearchRcmdData> loadingState,
    bool isTrending,
  ) {
    return switch (loadingState) {
      Success(:final response) when (response.list?.isNotEmpty ?? false) =>
        SliverHotKeyword(
          hotSearchList: response.list!,
          onClick: _searchController.onClickKeyword,
        ),
      Error(:final errMsg) => HttpError(
        safeArea: false,
        errMsg: errMsg,
        onReload: isTrending
            ? _searchController.queryTrendingList
            : _searchController.queryRecommendList,
      ),
      _ => const SliverToBoxAdapter(),
    };
  }
}
