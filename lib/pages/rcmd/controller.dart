import 'dart:async';
import 'dart:math';

import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/account_type.dart';
import 'package:PiliPlus/models/common/rcmd_mode.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/pages/rcmd/widgets/rcmd_last_seen_divider.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/feed_cold_start.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/play_url_prefetch.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/feed_next_page.dart';
import 'package:PiliPlus/utils/feed_idx.dart';
import 'package:collection/collection.dart';

typedef _RcmdBatchContext = ({
  Account account,
  RcmdMode mode,
  List<Object?> filters,
});

class RcmdController extends CommonListController<
    List<BaseRcmdVideoItemModel>, BaseRcmdVideoItemModel> {
  /// 回到顶部并刷新（桌面端悬浮按钮用，3.8.13 上游 3997f132f）。
  @override
  void toTopAndRefresh() {
    scrollController.jumpToTop();
    onRefresh();
  }
  /// 每页预取的封面数：首屏之后的条目提前拉进图片缓存，滚动时直接命中
  /// （海外图片请求 RTT 高，预取对流畅度收益明显）。
  static const _prefetchCovers = 10;

  late bool enableSaveLastData = Pref.enableSaveLastData;
  final RcmdMode rcmdMode = Pref.rcmdMode;
  bool get appRcmd => rcmdMode == RcmdMode.app;

  int? lastRefreshAt;
  int refreshEpoch = 0;
  int lastInsertedCount = 0;
  late bool savedRcmdTip = Pref.savedRcmdTip;

  // 合并模式专用页码：Web端由基类 page 管理（自动 ++），App端在此自管
  int _appPage = 0;
  bool _wideFetchedExtraPage = false;

  /// 依視口與卡片寬度估算首屏需要填滿的影片卡片數量，供寬屏首屏併發補頁與動態封面預取使用。
  static int desiredInitialCardsFor({
    required double screenWidth,
    required double screenHeight,
    required double cardWidth,
  }) {
    final safeCardWidth = cardWidth > 0 ? cardWidth : 240.0;
    final cols = max(
      1,
      ((screenWidth - 24.0).clamp(120.0, 4096.0) / (safeCardWidth + 8.0))
          .ceil(),
    );
    final rows = max(2, (screenHeight / 210.0).ceil());
    return (cols * rows).clamp(6, 30);
  }

  int _desiredInitialCards() {
    try {
      final size = DeviceUtils.size;
      if (size.width <= 0 || size.height <= 0) return _prefetchCovers;
      return desiredInitialCardsFor(
        screenWidth: size.width,
        screenHeight: size.height,
        cardWidth: Pref.recommendCardWidth,
      );
    } catch (_) {
      return _prefetchCovers;
    }
  }

  final _pendingVideos = <BaseRcmdVideoItemModel>[];
  DateTime? _pendingFetchedAt;
  _RcmdBatchContext? _batchContext;
  static const _pendingMaxAge = Duration(minutes: 30);
  double _lastScrollOffset = 0;
  bool _replaceOnNextBatch = false;
  bool _refreshRequested = false;
  Future<void>? _loadingFuture;
  int _generation = 0;

  /// B3：首屏预取播放地址的条数（前 N 条最可能被点开）
  static const int _prefetchPlayUrl = 2;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_loadMoreOnScroll);
    page = 0;
    _appPage = 0;
    queryData();
  }

  void _loadMoreOnScroll() {
    if (scrollController.positions.length != 1) return;
    final position = scrollController.position;
    final movingDown = position.pixels > _lastScrollOffset;
    _lastScrollOffset = position.pixels;
    if (Pref.rcmdLoadLimit > 0 &&
        !isLoading &&
        movingDown &&
        position.extentBefore > 0 &&
        position.extentAfter < 200) {
      onLoadMore();
    }
  }

  @override
  Future<LoadingState<List<BaseRcmdVideoItemModel>>> customGetData() async {
    if (rcmdMode != RcmdMode.merged) {
      final desired = _desiredInitialCards();
      // 寬屏（平板／桌面）且預設 App 推薦流時，首屏併發拉取第 0、1 頁合併去重，
      // 把原本 2–3 輪串行翻頁壓縮為 1 次網路 RTT。
      if (page == 0 && rcmdMode == RcmdMode.app && desired > 12) {
        final pair = await Future.wait([
          () async {
            final cold = await FeedColdStart.takeOrAwait();
            if (cold != null) {
              return Success<List<BaseRcmdVideoItemModel>>(cold);
            }
            return VideoHttp.rcmdVideoListApp(freshIdx: 0);
          }(),
          VideoHttp.rcmdVideoListApp(freshIdx: 1),
        ]);
        final seen = <int>{};
        final combined = <BaseRcmdVideoItemModel>[];
        Error? firstError;
        var anySuccess = false;
        for (final part in pair) {
          if (part case Success(:final response)) {
            anySuccess = true;
            for (final item in response) {
              final aid = item.aid;
              if (aid == null || seen.add(aid)) {
                combined.add(item);
              }
            }
          } else if (part case Error err) {
            firstError ??= err;
          }
        }
        if (!anySuccess && firstError != null) {
          return firstError;
        }
        _wideFetchedExtraPage = pair[1] is Success;
        _prefetchTailCovers(combined);
        _prefetchTailTitles(combined);
        _prefetchNextPage(_wideFetchedExtraPage ? 1 : 0);
        return Success(combined);
      }

      // 单源模式：优先复用在飞冷启动预取或二屏预取，消除重复请求竞态。
      final cold = page == 0 ? await FeedColdStart.takeOrAwait() : null;
      final prefetched = page > 0 ? await FeedNextPage.takeOrAwait(page) : null;
      final LoadingState<List<BaseRcmdVideoItemModel>> res;
      if (cold != null) {
        res = Success(cold);
      } else if (prefetched != null) {
        res = Success(prefetched as List<BaseRcmdVideoItemModel>);
      } else {
        final webPs = page == 0 && desired > 20 ? 30 : 20;
        res = await (rcmdMode == RcmdMode.desktop
            ? VideoHttp.rcmdVideoList(
                freshIdx: page,
                ps: 30,
                desktop: true,
              )
            : appRcmd
            ? VideoHttp.rcmdVideoListApp(freshIdx: page)
            : VideoHttp.rcmdVideoList(freshIdx: page, ps: webPs));
      }
      if (res case Success(:final response)) {
        _prefetchTailCovers(response);
        _prefetchTailTitles(response);
        if (page == 0 && prefetched == null) {
          _prefetchNextPage(0);
        }
      }
      return res;
    }

    // 合并模式：并行请求
    // B4.2 合并模式下 App 那一路同样优先复用在飞冷启动预取结果
    final cold = _appPage == 0 ? await FeedColdStart.takeOrAwait() : null;
    final results = await Future.wait([
      VideoHttp.rcmdVideoList(freshIdx: page, ps: 20),
      cold != null
          ? Future.value(Success(cold))
          : VideoHttp.rcmdVideoListApp(freshIdx: _appPage),
    ]);

    // 静默降级：一个成功就展示
    List<BaseRcmdVideoItemModel> webList = [];
    List<BaseRcmdVideoItemModel> appList = [];
    if (results[0] case Success(:final response)) {
      webList = response;
    } else {
      logger.w('Web端推荐获取失败: ${results[0]}');
    }
    if (results[1] case Success(:final response)) {
      appList = response;
    } else {
      logger.w('App端推荐获取失败: ${results[1]}');
    }

    // 交错排列 + 按 aid 去重
    final seen = <int>{};
    final merged = <BaseRcmdVideoItemModel>[];
    final minLen = min(appList.length, webList.length);
    for (int i = 0; i < minLen; i++) {
      if (appList[i].aid != null && seen.add(appList[i].aid!)) {
        merged.add(appList[i]);
      }
      if (webList[i].aid != null && seen.add(webList[i].aid!)) {
        merged.add(webList[i]);
      }
    }
    // 多出的部分追加到末尾
    for (int i = minLen; i < appList.length; i++) {
      if (appList[i].aid != null && seen.add(appList[i].aid!)) {
        merged.add(appList[i]);
      }
    }
    for (int i = minLen; i < webList.length; i++) {
      if (webList[i].aid != null && seen.add(webList[i].aid!)) {
        merged.add(webList[i]);
      }
    }

    _appPage++; // App端页码自增（Web端由基类 page++ 管理）

    _prefetchTailCovers(merged);
    _prefetchTailTitles(merged);
    return Success(merged);
  }

  /// 预取本批的封面：把所有条目（含首屏可见的几张）都提前进缓存，滚到对应条时
  /// 直接命中，不再等网络。首屏几格此前靠 cache 控件自身的懒加载，一旦那个瞬间
  /// 网络响应慢/偶发失败就会留成空图（errorBuilder 只显示占位），需要下拉刷新让
  /// 整个列表重建才会重新加载——所以这里不跳过首屏，而是整批并全量并发预取。
  /// 不抛异常、不阻塞数据返回。
  void _prefetchTailCovers(List<BaseRcmdVideoItemModel> list) {
    try {
      if (list.isNotEmpty) {
        final count = min(
          list.length,
          max(_prefetchCovers, _desiredInitialCards()).clamp(10, 28),
        );
        ImageUtils.prefetchImages(
          list.take(count).map((e) => e.cover),
        );
      }
    } catch (_) {}
  }

  /// 低优先级预翻译尚未滚入首屏的标题，滚动时直接命中缓存。
  void _prefetchTailTitles(
    List<BaseRcmdVideoItemModel> list, {
    int skip = 6,
  }) {
    try {
      if (savedRcmdTip) {
        UiTranslateService.precache(const [kRcmdLastSeenRefreshTip]);
      }
      if (list.length <= skip) return;
      UiTranslateService.precache(
        list.skip(skip).map((e) => e.title).where((t) => t.isNotEmpty),
        width: UiTextWidth.tight,
      );
    } catch (_) {}
  }

  /// B3 卡片资源预加载（对标官方 feedsState changed start updatePreload）：首屏数据
  /// 一到就把最可能被点开的前两条播放地址先取回来，用户点开直接命中预取结果。
  /// 只在 WiFi 下做——蜂窝不发额外请求，省流量优先；失败静默，绝不影响列表。
  /// B3.1：首屏成功之后，后台把第二屏的接口数据取回来放进 FeedNextPage。
  /// 失败静默——预取只是加速，拿不到就走正常请求。
  void _prefetchNextPage(int freshIdx) {
    try {
      final targetIdx = freshIdx + 1;
      final gen = FeedNextPage.generation;
      final future = () async {
        try {
          final res = appRcmd
              ? await VideoHttp.rcmdVideoListApp(freshIdx: targetIdx)
              : await VideoHttp.rcmdVideoList(
                  freshIdx: targetIdx,
                  ps: 20,
                );
          if (res case Success(:final response)) {
            if (response.isNotEmpty) {
              FeedNextPage.put(
                freshIdx: targetIdx,
                data: response,
                generation: gen,
              );
              _prefetchTailTitles(response, skip: 0);
              return response;
            }
          }
        } catch (_) {}
        return null;
      }();
      FeedNextPage.registerInFlight(targetIdx, gen, future);
    } catch (_) {}
  }

  void _prefetchTopPlayUrl(List dataList) {
    try {
      final items = dataList
          .whereType<BaseRcmdVideoItemModel>()
          .take(_prefetchPlayUrl)
          .toList(growable: false);
      if (items.isEmpty) {
        return;
      }
      unawaited(
        ConnectivityUtils.isWiFi.then((isWiFi) {
          if (!isWiFi) {
            return;
          }
          for (final item in items) {
            final bvid = item.bvid;
            final cid = item.cid;
            if (bvid == null || cid == null || cid <= 0) {
              continue;
            }
            PlayUrlPrefetch.prefetch(bvid: bvid, cid: cid);
          }
        }),
      );
    } catch (_) {
      // 预取失败不影响列表
    }
  }

  _RcmdBatchContext _readBatchContext() => (
    account: Accounts.get(AccountType.recommend),
    mode: rcmdMode,
    filters: <Object?>[
      Pref.banWordForRecommend,
      Pref.banWordForRecommendUpName,
      Pref.banWordForZone,
      Pref.minDurationForRcmd,
      Pref.minPlayForRcmd,
      Pref.minLikeRatioForRecommend,
      Pref.exemptFilterForFollowed,
      Pref.removeBlockedRcmd,
      Set<int>.of(Pref.blackMids),
      Pref.whitelistMids.keys.toSet(),
      Pref.recommendBlockedMids.keys.toSet(),
    ],
  );

  bool _hasBatchContextChanged(_RcmdBatchContext context) {
    final previous = _batchContext;
    const equality = DeepCollectionEquality();
    return previous == null ||
        previous.account != context.account ||
        previous.mode != context.mode ||
        !equality.equals(previous.filters, context.filters);
  }

  void _invalidateBatchContext(_RcmdBatchContext context) {
    final accountChanged =
        _batchContext != null && _batchContext!.account != context.account;
    _batchContext = context;
    _generation++;
    _pendingVideos.clear();
    _pendingFetchedAt = null;
    page = 0;
    _appPage = 0;
    FeedNextPage.bumpGeneration();
    FeedIdx.clear();
    isLoading = false;
    _loadingFuture = null;
    _refreshRequested = false;
    if (accountChanged) _replaceOnNextBatch = true;
  }

  @override
  Future<void> queryData([bool isRefresh = true]) {
    if (isClosed) return Future.value();
    final context = _readBatchContext();
    if (_hasBatchContextChanged(context)) _invalidateBatchContext(context);
    if (_loadingFuture != null) {
      _refreshRequested |= isRefresh;
      return _loadingFuture!;
    }
    return _loadingFuture = _loadBatch(isRefresh);
  }

  Future<void> _loadBatch(bool isRefresh) async {
    if (_replaceOnNextBatch ||
        loadingState.value is! Success<List<BaseRcmdVideoItemModel>?>) {
      isRefresh = true;
    }
    final generation = _generation;
    isLoading = true;
    try {
      if (_pendingFetchedAt != null &&
          DateTime.now().difference(_pendingFetchedAt!) >= _pendingMaxAge) {
        _pendingVideos.clear();
        _pendingFetchedAt = null;
      }
      final usePending = _pendingVideos.isNotEmpty;
      if (isRefresh && !usePending) {
        page = 0;
        _appPage = 0;
        _wideFetchedExtraPage = false;
        FeedNextPage.bumpGeneration();
        FeedIdx.clear();
      }
      // 缓存也异步交付，避免列表构建时触发加载更多并立即修改响应式列表。
      final res = await (usePending
          ? Future.value(Success(_pendingVideos))
          : customGetData());
      if (isClosed || generation != _generation) return;
      isRefresh |= _refreshRequested;
      final context = _readBatchContext();
      if (_hasBatchContextChanged(context)) {
        _invalidateBatchContext(context);
        return await queryData(isRefresh);
      }
      _refreshRequested = false;
      if (res case Success(:final response)) {
        if (!usePending) {
          _pendingVideos.addAll(response);
          _pendingFetchedAt = DateTime.now();
        }
        final limit = Pref.rcmdLoadLimit;
        final count = limit > 0 && limit < _pendingVideos.length
            ? limit
            : _pendingVideos.length;
        final items = _pendingVideos.sublist(0, count);
        _pendingVideos.removeRange(0, count);
        if (_pendingVideos.isEmpty) _pendingFetchedAt = null;
        if (isRefresh) {
          _prefetchTopPlayUrl(items);
          refreshEpoch++;
          lastInsertedCount = items.length;
          int? nextRefreshAt;
          if (enableSaveLastData && !_replaceOnNextBatch) {
            if (loadingState.value case Success(:final response)) {
              if (response != null && response.isNotEmpty) {
                nextRefreshAt = savedRcmdTip ? items.length : null;
                items.addAll(
                  response.length > 200 ? response.take(50) : response,
                );
              }
            }
          }
          page = 0;
          lastRefreshAt = nextRefreshAt;
          loadingState.value = Success(items);
        } else if (loadingState.value case Success(:final response)) {
          response?.addAll(items);
          loadingState.refresh();
        }
        _replaceOnNextBatch = false;
        page += _wideFetchedExtraPage ? 2 : 1;
        _wideFetchedExtraPage = false;
      } else if (res case Error failure) {
        if (isRefresh &&
            (_replaceOnNextBatch ||
                !enableSaveLastData ||
                loadingState.value is! Success<List<BaseRcmdVideoItemModel>?>)) {
          lastRefreshAt = null;
          loadingState.value = failure;
        } else {
          failure.toast();
        }
      }
    } finally {
      if (generation == _generation) {
        isLoading = false;
        _loadingFuture = null;
      }
    }
  }

  @override
  Future<void> onRefresh() {
    isEnd = false;
    return queryData();
  }
}
