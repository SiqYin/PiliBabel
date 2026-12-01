import 'dart:async';
import 'dart:math';

import 'package:PiliPlus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/rcmd_mode.dart';
import 'package:PiliPlus/models/model_rec_video_item.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/utils/connectivity_utils.dart';
import 'package:PiliPlus/utils/feed_cold_start.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:PiliPlus/utils/play_url_prefetch.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/feed_next_page.dart';
import 'package:PiliPlus/utils/feed_idx.dart';

class RcmdController extends CommonListController {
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
  late bool savedRcmdTip = Pref.savedRcmdTip;

  // 合并模式专用页码：Web端由基类 page 管理（自动 ++），App端在此自管
  int _appPage = 0;
  bool _isFirstPage = false;

  /// B3：首屏预取播放地址的条数（前 N 条最可能被点开）
  static const int _prefetchPlayUrl = 2;

  @override
  bool get isEnd => false;

  @override
  void onInit() {
    super.onInit();
    page = 0;
    _appPage = 0;
    queryData();
  }

  @override
  Future<LoadingState> customGetData() async {
    if (rcmdMode != RcmdMode.merged) {
      // 单源模式：App / Web 两源经三元合并后静态类型即 List<BaseRcmdVideoItemModel>。
      _isFirstPage = (page == 0);
      // B4.2 首页第一屏优先吃冷启动预取结果（90 秒内有效），命中省一次往返
      final cold = page == 0 ? FeedColdStart.take() : null;
      // B3.1 / B3.2：第二屏若已预取且代次有效，直接用预取结果；
      // 页码不符、已过期或刷新过代次，take 返回 null，走正常请求。
      final prefetched = page > 0 ? FeedNextPage.take(page) : null;
      final LoadingState<List<BaseRcmdVideoItemModel>> res;
      if (cold != null) {
        res = Success(cold);
      } else if (prefetched != null) {
        res = Success(prefetched as List<BaseRcmdVideoItemModel>);
      } else {
        res = await (rcmdMode == RcmdMode.desktop
            ? VideoHttp.rcmdVideoList(
                freshIdx: page,
                ps: 30,
                desktop: true,
              )
            : appRcmd
            ? VideoHttp.rcmdVideoListApp(freshIdx: page)
            : VideoHttp.rcmdVideoList(freshIdx: page, ps: 20));
      }
      if (res case Success(:final response)) {
        _prefetchTailCovers(response);
        if (page == 0 && prefetched == null) {
          _prefetchNextPage(0);
        }
      }
      return res;
    }

    // 合并模式：并行请求
    _isFirstPage = (page == 0 && _appPage == 0);
    // B4.2 合并模式下 App 那一路同样优先吃冷启动预取结果
    final cold = _appPage == 0 ? FeedColdStart.take() : null;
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
        ImageUtils.prefetchImages(
          list.take(_prefetchCovers).map((e) => e.cover),
        );
      }
    } catch (_) {}
  }

  /// B3 卡片资源预加载（对标官方 feedsState changed start updatePreload）：首屏数据
  /// 一到就把最可能被点开的前两条播放地址先取回来，用户点开直接命中预取结果。
  /// 只在 WiFi 下做——蜂窝不发额外请求，省流量优先；失败静默，绝不影响列表。
  /// B3.1：首屏成功之后，后台把第二屏的接口数据取回来放进 FeedNextPage。
  /// 失败静默——预取只是加速，拿不到就走正常请求。
  void _prefetchNextPage(int freshIdx) {
    try {
      final gen = FeedNextPage.generation;
      unawaited(() async {
        try {
          final res = appRcmd
              ? await VideoHttp.rcmdVideoListApp(freshIdx: freshIdx + 1)
              : await VideoHttp.rcmdVideoList(
                  freshIdx: freshIdx + 1,
                  ps: 20,
                );
          if (res case Success(:final response)) {
            if (response.isNotEmpty) {
              FeedNextPage.put(
                freshIdx: freshIdx + 1,
                data: response,
                generation: gen,
              );
            }
          }
        } catch (_) {}
      }());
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

  @override
  bool handleError(String? errMsg) {
    return enableSaveLastData;
  }

  @override
  void handleListResponse(List dataList) {
    // B3：首屏到手即预取前两条播放地址（PlayUrlPrefetch 按 key 去重，
    // 下拉刷新不会重复取）
    if (_isFirstPage) {
      _prefetchTopPlayUrl(dataList);
    }
    if (enableSaveLastData && _isFirstPage) {
      if (loadingState.value case Success(:final response)) {
        if (response != null && response.isNotEmpty) {
          if (savedRcmdTip) {
            lastRefreshAt = dataList.length;
          }
          if (response.length > 200) {
            dataList.addAll(response.take(50));
          } else {
            dataList.addAll(response);
          }
        }
      }
    }
  }

  @override
  Future<void> onRefresh() {
    page = 0;
    _appPage = 0; // 重置 App 端页码
    isEnd = false;
    // B3.2：刷新即推进代次并清掉预取，在飞的旧预取回来会被代次挡掉。
    FeedNextPage.bumpGeneration();
    // B4.1：刷新后从页码 0 重新开始，丢掉上一轮记住的服务端 idx。
    FeedIdx.clear();
    return queryData();
  }
}
