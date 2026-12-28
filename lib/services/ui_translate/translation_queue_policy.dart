/// UI 翻译队列调度的纯函数部分：不依赖 GetX / Pref / Hive，可独立测试。
///
/// 背景（`PROGRESS-3.6.4-3.6.7-2026-11-04.md` §六 的「翻译变慢」评估）：
/// `precache` 预热的 200+ 条文案曾全部进 `_pendingUrgent`，而 `_flush` 对
/// 优先队列**排他取空**——内置引擎逐条请求（batch=1、并发 10）排空要 15~40s，
/// 期间普通队列（下拉刷新出来的新标题）被饿死，表现为「下拉刷新的新一批标题
/// 很久才出译文」。当时按用户要求只评估未修；本版修复。
library;

import 'dart:async';
import 'dart:collection';

/// 翻译队列层级：高优先级（更新弹窗等） > 可见队列（当前屏标题/UI/评论） > 预热队列。
enum TranslationQueueTier { urgent, visible, precache }

/// 调度器细分层级：高优先级 > 主可见队列（标题/正文/UI） > 次可见队列（UP 昵称等 wide） > 预热队列。
enum TranslationDispatchTier {
  urgent,
  primaryVisible,
  secondaryVisible,
  precache,
}

/// 周期性事件合并器（真节流）：触发时不重置已激活的定时器，
/// 确保高频连续到达的完成事件按固定间隔 [interval] 持续刷新，不会被尾随防抖饿死。
class PeriodicEventCoalescer {
  PeriodicEventCoalescer({
    required this.interval,
    required this.onFire,
  });

  final Duration interval;
  final void Function() onFire;
  Timer? _timer;

  bool get isScheduled => _timer?.isActive ?? false;

  void trigger() {
    if (_timer?.isActive ?? false) return;
    _timer = Timer(interval, () {
      _timer = null;
      onFire();
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// 四级队列调度选择：
/// - `urgent` 与 `primaryVisible` 任一非空时，两者交替防饿死，绝不调度次级或预热；
/// - 仅在二者均空时才消化 `secondaryVisible`；
/// - 仅在前三者均空时才消化 `precache`。
TranslationDispatchTier? nextDispatchTier({
  required bool urgentNotEmpty,
  required bool primaryVisibleNotEmpty,
  required bool secondaryVisibleNotEmpty,
  required bool precacheNotEmpty,
  required bool lastTookUrgent,
}) {
  if (urgentNotEmpty || primaryVisibleNotEmpty) {
    return nextFlushFromUrgent(
      urgentNotEmpty: urgentNotEmpty,
      pendingNotEmpty: primaryVisibleNotEmpty,
      lastFlushTookUrgent: lastTookUrgent,
    )
        ? TranslationDispatchTier.urgent
        : TranslationDispatchTier.primaryVisible;
  }
  if (secondaryVisibleNotEmpty) {
    return TranslationDispatchTier.secondaryVisible;
  }
  if (precacheNotEmpty) {
    return TranslationDispatchTier.precache;
  }
  return null;
}

/// 按最近活跃顺序（newest at tail）向有界队列入队或刷新位置。
/// 若队列已包含 [item]，将其移至队尾（最新）并返回 `added: false`；
/// 若插入前超出 [maxSize]，从队首（最老）淘汰并返回被淘汰项。
({bool added, List<T> evicted}) enqueueRecencyBounded<T>(
  Set<T> queue,
  T item, {
  required int maxSize,
}) {
  if (maxSize <= 0) return (added: false, evicted: const []);
  if (queue.contains(item)) {
    queue
      ..remove(item)
      ..add(item);
    return (added: false, evicted: const []);
  }
  final evicted = <T>[];
  while (queue.length >= maxSize) {
    final old = queue.first;
    queue.remove(old);
    evicted.add(old);
  }
  queue.add(item);
  return (added: true, evicted: evicted);
}

/// 异步并发信号量：限制同类后台任务跨多个并发调用点的总在飞请求数。
class AsyncSemaphore {
  AsyncSemaphore(int maxPermits)
      : assert(maxPermits > 0),
        _maxPermits = maxPermits;

  int _maxPermits;
  int _inUse = 0;
  final Queue<Completer<void>> _waiters = Queue<Completer<void>>();

  int get maxPermits => _maxPermits;
  int get inUse => _inUse;
  int get waiting => _waiters.length;

  void setMaxPermits(int value) {
    if (value <= 0) return;
    _maxPermits = value;
    _drainWaiters();
  }

  Future<T> withPermit<T>(Future<T> Function() action) async {
    await _acquire();
    try {
      return await action();
    } finally {
      _release();
    }
  }

  Future<void> _acquire() {
    if (_inUse < _maxPermits) {
      _inUse++;
      return Future<void>.value();
    }
    final completer = Completer<void>();
    _waiters.addLast(completer);
    return completer.future;
  }

  void _release() {
    if (_inUse > 0) _inUse--;
    _drainWaiters();
  }

  void _drainWaiters() {
    while (_inUse < _maxPermits && _waiters.isNotEmpty) {
      final next = _waiters.removeFirst();
      if (!next.isCompleted) {
        _inUse++;
        next.complete();
      }
    }
  }
}

/// 从 [queue] 尾部取出最多 [maxItems] 项（最新入队优先，LIFO），并从原队列移除。
List<T> takeLatestQueueWindow<T>(Set<T> queue, int maxItems) {
  if (maxItems <= 0 || queue.isEmpty) return <T>[];
  final all = queue.toList(growable: false);
  final start = all.length > maxItems ? all.length - maxItems : 0;
  final taken = all.sublist(start).reversed.toList(growable: false);
  for (final item in taken) {
    queue.remove(item);
  }
  return taken;
}

/// 本轮 `_flush` 从哪个队列取任务。
///
/// - 只要 `urgent` 或 `visible` 任一非空，绝不调度 `precache`；
/// - `urgent` 与 `visible` 都非空时仍沿用 [nextFlushFromUrgent] 交替防饿死；
/// - 二者均为空且 `precache` 非空时才消化预热队列。
TranslationQueueTier? nextFlushTier({
  required bool urgentNotEmpty,
  required bool visibleNotEmpty,
  required bool precacheNotEmpty,
  required bool lastFlushTookUrgent,
}) {
  if (!urgentNotEmpty && !visibleNotEmpty) {
    return precacheNotEmpty ? TranslationQueueTier.precache : null;
  }
  return nextFlushFromUrgent(
    urgentNotEmpty: urgentNotEmpty,
    pendingNotEmpty: visibleNotEmpty,
    lastFlushTookUrgent: lastFlushTookUrgent,
  )
      ? TranslationQueueTier.urgent
      : TranslationQueueTier.visible;
}

/// 从 [queue] 头部取出最多 [maxItems] 项并仅移除已取出部分，其余留在原队列。
List<T> takeQueueWindow<T>(Set<T> queue, int maxItems) {
  if (maxItems <= 0 || queue.isEmpty) return <T>[];
  final taken = queue.take(maxItems).toList(growable: false);
  for (final item in taken) {
    queue.remove(item);
  }
  return taken;
}

/// 冷却退避重试追踪器：替代旧 `_failedOnce`（两次失败即整会话永久放弃）。
///
/// 退避阶梯：`2s → 30s → 90s → 300s`（上限 5 分钟，永不永久丢弃）。
class TranslationRetryTracker {
  TranslationRetryTracker({
    DateTime Function()? now,
    this.maxEntries = 2000,
  }) : _now = now ?? DateTime.now;

  static const List<Duration> backoffSteps = <Duration>[
    Duration(seconds: 2),
    Duration(seconds: 30),
    Duration(seconds: 90),
    Duration(seconds: 300),
  ];

  final DateTime Function() _now;
  final int maxEntries;

  /// 保持插入顺序，超上限时淘汰最老记录。
  /// `queued == true` 表示已到期并被唤醒重新入队，等待本轮结果（保留 `attempts` 计数，
  /// 避免 `delayUntilNextRetry()` 反复返回 `Duration.zero` 空转）。
  final Map<String, ({int attempts, DateTime nextRetryAt, bool queued})>
  _entries =
      <String, ({int attempts, DateTime nextRetryAt, bool queued})>{};

  int get length => _entries.length;
  bool get isEmpty => _entries.isEmpty;

  void recordFailure(String key) {
    final prev = _entries.remove(key);
    final attempts = (prev?.attempts ?? 0) + 1;
    final idx = attempts - 1 < backoffSteps.length
        ? attempts - 1
        : backoffSteps.length - 1;
    final nextRetryAt = _now().add(backoffSteps[idx]);
    while (_entries.length >= maxEntries) {
      _entries.remove(_entries.keys.first);
    }
    _entries[key] = (
      attempts: attempts,
      nextRetryAt: nextRetryAt,
      queued: false,
    );
  }

  void markSucceeded(String key) {
    _entries.remove(key);
  }

  bool canAttempt(String key) {
    final entry = _entries[key];
    if (entry == null) return true;
    if (entry.queued) return true;
    return !_now().isBefore(entry.nextRetryAt);
  }

  /// 取出当前已过冷却期且尚未唤醒的词条，标记为已入队（保留失败次数以便继续递增退避）。
  List<String> takeReadyForRetry() {
    if (_entries.isEmpty) return const <String>[];
    final current = _now();
    final ready = <String>[];
    for (final entry in _entries.entries.toList(growable: false)) {
      if (entry.value.queued) continue;
      if (!current.isBefore(entry.value.nextRetryAt)) {
        ready.add(entry.key);
        _entries[entry.key] = (
          attempts: entry.value.attempts,
          nextRetryAt: entry.value.nextRetryAt,
          queued: true,
        );
      }
    }
    return ready;
  }

  /// 距离最近一条处于冷却中的词条解锁还剩多久；全部已入队或为空返回 null。
  Duration? delayUntilNextRetry() {
    if (_entries.isEmpty) return null;
    final current = _now();
    Duration? best;
    for (final entry in _entries.values) {
      if (entry.queued) continue;
      final remaining = entry.nextRetryAt.difference(current);
      if (remaining <= Duration.zero) return Duration.zero;
      if (best == null || remaining < best) best = remaining;
    }
    return best;
  }

  void clear() {
    _entries.clear();
  }
}

/// 本轮 `_flush` 从优先队列（`_pendingUrgent`）还是普通队列（`_pending`）取。
///
/// - 只有一边非空：取非空的那边。
/// - 两边都非空：**交替**取（上一轮取过优先队列，这一轮就给普通队列），
///   保证任何一侧都不会被无限饿死。
bool nextFlushFromUrgent({
  required bool urgentNotEmpty,
  required bool pendingNotEmpty,
  required bool lastFlushTookUrgent,
}) {
  if (!urgentNotEmpty) return false;
  if (!pendingNotEmpty) return true;
  return !lastFlushTookUrgent;
}
