import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show visibleForTesting;

/// B3.1 二屏预取：首屏到手之后，在后台把第二屏的接口数据取回来，
/// 用户滚到第二屏时直接渲染，不用再等一次接口往返。
///
/// B3.2 去重：每次下拉刷新都会推进 [generation]，在飞的旧预取回来时代次已经变了，
/// 于是直接被丢弃——不会出现「刷新后的新数据被旧预取顶掉」。
/// 同时支持 [registerInFlight] + [takeOrAwait]，避免平板/桌面宽屏首屏一渲染就
/// 触发 `onLoadMore` 时对着仍在飞的同一页重复发请求。
abstract final class FeedNextPage {
  static const Duration _ttl = Duration(seconds: 90);

  static int _generation = 0;
  static int? _freshIdx;
  static Object? _data;
  static DateTime? _at;

  static int? _inFlightGen;
  static int? _inFlightIdx;
  static Future<Object?>? _inFlight;

  static int get generation => _generation;

  /// 下拉刷新时调用：推进代次，旧预取与在飞引用立即失效。
  static int bumpGeneration() {
    _generation++;
    clear();
    return _generation;
  }

  /// 注册一个在飞的预取 Future，供紧随其后的 [takeOrAwait] 复用。
  static void registerInFlight(
    int freshIdx,
    int generation,
    Future<Object?> future,
  ) {
    if (generation != _generation) return;
    _inFlightGen = generation;
    _inFlightIdx = freshIdx;
    _inFlight = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_inFlight, future)) {
          _inFlight = null;
          _inFlightIdx = null;
          _inFlightGen = null;
        }
      }),
    );
  }

  /// 写入预取结果。代次不符（说明这中间刷新过）时直接丢掉。
  static void put({
    required int freshIdx,
    required Object data,
    required int generation,
  }) {
    if (generation != _generation) return;
    _freshIdx = freshIdx;
    _data = data;
    _at = DateTime.now();
  }

  /// 取用预取结果：页码不符、已过期、或没有预取都返回 null（调用方回退正常请求）。
  /// 取到即消费掉，避免同一份数据被重复使用。
  static Object? take(int freshIdx) {
    final data = _data;
    final at = _at;
    if (data == null || at == null || _freshIdx != freshIdx) return null;
    if (at.add(_ttl).isBefore(DateTime.now())) {
      _data = null;
      _at = null;
      _freshIdx = null;
      return null;
    }
    _data = null;
    _at = null;
    _freshIdx = null;
    return data;
  }

  /// 异步版：缓存未落盘但同页同代次预取仍在飞时，直接等待并复用该结果。
  static Future<Object?> takeOrAwait(
    int freshIdx, {
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final cached = take(freshIdx);
    if (cached != null) return cached;

    final inFlight = _inFlight;
    final gen = _inFlightGen;
    if (inFlight != null &&
        _inFlightIdx == freshIdx &&
        gen == _generation) {
      final res = await inFlight.timeout(timeout, onTimeout: () => null);
      if (gen != _generation) return null;
      final afterWait = take(freshIdx);
      if (afterWait != null) return afterWait;
      return res;
    }
    return null;
  }

  static void clear() {
    _freshIdx = null;
    _data = null;
    _at = null;
    _inFlight = null;
    _inFlightIdx = null;
    _inFlightGen = null;
  }

  @visibleForTesting
  static void resetForTest() {
    _generation = 0;
    clear();
  }
}
