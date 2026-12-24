/// UI 翻译队列调度的纯函数部分：不依赖 GetX / Pref / Hive，可独立测试。
///
/// 背景（`PROGRESS-3.6.4-3.6.7-2026-11-04.md` §六 的「翻译变慢」评估）：
/// `precache` 预热的 200+ 条文案曾全部进 `_pendingUrgent`，而 `_flush` 对
/// 优先队列**排他取空**——内置引擎逐条请求（batch=1、并发 10）排空要 15~40s，
/// 期间普通队列（下拉刷新出来的新标题）被饿死，表现为「下拉刷新的新一批标题
/// 很久才出译文」。当时按用户要求只评估未修；本版修复。
library;

/// 翻译队列层级：高优先级（更新弹窗等） > 可见队列（当前屏标题/UI/评论） > 预热队列。
enum TranslationQueueTier { urgent, visible, precache }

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
