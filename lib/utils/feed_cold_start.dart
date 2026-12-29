import 'dart:async';

import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

/// B4 首页冷启动首屏 + feed 事件参数（对标官方 /x/v2/feed/coldstart、
/// login_event / open_event / banner_hash 这套参数）。
///
/// 官方在 App 冷启动时就把首屏 feed 先取回来，用户点开首页直接渲染。这里做等价
/// 处理：启动阶段（账号就绪后）预取一次，首页第一屏命中就直接用，省一次完整往返；
/// 若首页先发起取数而预取仍在飞，则通过 [takeOrAwait] 复用同一个在飞 Future，
/// 消除「刚发出预取就被首页判 Miss 再发一次重复请求」的竞态。
class FeedColdStart {
  FeedColdStart._();

  static const Duration _ttl = Duration(seconds: 90);
  static List<RcmdVideoItemAppModel>? _items;
  static DateTime? _at;
  static Future<List<RcmdVideoItemAppModel>?>? _inFlight;

  static int issued = 0;
  static int hit = 0;
  static int miss = 0;

  static String get stats => '冷启动预取 $issued 次 / 命中 $hit 次 / 未命中 $miss 次';

  /// B4.1 官方 feed 的 open_event：本次进程内第一次取 feed 才置 1，之后都置 0。
  static bool _openEventPending = true;

  /// B4.1 官方 feed 参数 login_event：登录成功后的第一次取 feed 置 1，
  /// 之后都置 0。只由取 feed 的地方消费，其它请求不会把它用掉。
  static bool _loginPending = false;

  /// 登录成功后调用（会话级，不做持久化）
  static void markLogin() {
    _loginPending = true;
  }

  static int consumeLoginEvent() {
    if (!_loginPending) {
      return 0;
    }
    _loginPending = false;
    return 1;
  }

  static int consumeOpenEvent() {
    if (_openEventPending) {
      _openEventPending = false;
      return 1;
    }
    return 0;
  }

  /// 启动阶段调用，不 await、不抛错。
  static void warm() {
    if (_inFlight != null || _items != null) return;
    final future = _warm();
    _inFlight = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_inFlight, future)) {
          _inFlight = null;
        }
      }),
    );
  }

  static Future<List<RcmdVideoItemAppModel>?> _warm() async {
    try {
      if (!Accounts.main.isLogin) {
        return null;
      }
      issued++;
      final res = await VideoHttp.rcmdVideoListApp(
        freshIdx: 0,
        coldStart: true,
      );
      if (res case Success(:final response)) {
        if (response.isNotEmpty) {
          _items = response;
          _at = DateTime.now();
          return response;
        }
      }
    } catch (_) {
      // 冷启动预取失败不影响首页
    }
    return null;
  }

  static List<RcmdVideoItemAppModel>? _consumeCached() {
    final items = _items;
    final at = _at;
    if (items == null || at == null) {
      return null;
    }
    _items = null;
    _at = null;
    if (DateTime.now().difference(at) > _ttl) {
      return null;
    }
    // 冷启动接口返回的条目若一个封面都解析不出来，首屏会整屏没有封面。
    // 这种结果按未命中处理，退回正常首页请求：多一次往返，也不能让首屏缺封面。
    if (!items.any((e) => (e.cover ?? '').isNotEmpty)) {
      return null;
    }
    return items;
  }

  /// 首页第一屏请求前调用：命中返回并消费预取结果，没命中返回 null（照常请求）。
  static List<RcmdVideoItemAppModel>? take() {
    final cached = _consumeCached();
    if (cached != null) {
      hit++;
      return cached;
    }
    miss++;
    return null;
  }

  /// 异步版：若冷启动预取结果已就绪则立即返回；若仍在飞则复用并等待同一请求，
  /// 避免在启动瞬间重复发起两路相同的首页推荐请求。
  static Future<List<RcmdVideoItemAppModel>?> takeOrAwait({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final immediate = _consumeCached();
    if (immediate != null) {
      hit++;
      return immediate;
    }
    final inFlight = _inFlight;
    if (inFlight != null) {
      final res = await inFlight.timeout(timeout, onTimeout: () => null);
      final cachedAfterWait = _consumeCached();
      if (cachedAfterWait != null) {
        hit++;
        return cachedAfterWait;
      }
      if (res != null &&
          res.isNotEmpty &&
          res.any((e) => (e.cover ?? '').isNotEmpty)) {
        hit++;
        return res;
      }
    }
    miss++;
    return null;
  }

  @visibleForTesting
  static void registerInFlightForTest(
    Future<List<RcmdVideoItemAppModel>?> future,
  ) {
    _inFlight = future;
    unawaited(
      future.then((items) {
        if (items != null && items.isNotEmpty) {
          _items = items;
          _at = DateTime.now();
        }
      }).whenComplete(() {
        if (identical(_inFlight, future)) {
          _inFlight = null;
        }
      }),
    );
  }

  @visibleForTesting
  static void resetForTest() {
    _items = null;
    _at = null;
    _inFlight = null;
    issued = 0;
    hit = 0;
    miss = 0;
    _openEventPending = true;
    _loginPending = false;
  }
}
