import 'package:PiliPlus/services/ui_translate/translation_queue_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nextFlushFromUrgent 队列轮转', () {
    test('只有一边非空时取非空那边', () {
      expect(
        nextFlushFromUrgent(
          urgentNotEmpty: false,
          pendingNotEmpty: true,
          lastFlushTookUrgent: false,
        ),
        isFalse,
      );
      expect(
        nextFlushFromUrgent(
          urgentNotEmpty: true,
          pendingNotEmpty: false,
          lastFlushTookUrgent: false,
        ),
        isTrue,
      );
      expect(
        nextFlushFromUrgent(
          urgentNotEmpty: false,
          pendingNotEmpty: false,
          lastFlushTookUrgent: true,
        ),
        isFalse,
      );
    });

    test('两边都非空时交替，任何一侧都不被饿死', () {
      // 上一轮取过优先队列 → 这一轮必须给普通队列
      expect(
        nextFlushFromUrgent(
          urgentNotEmpty: true,
          pendingNotEmpty: true,
          lastFlushTookUrgent: true,
        ),
        isFalse,
      );
      // 上一轮取过普通队列 → 这一轮给优先队列
      expect(
        nextFlushFromUrgent(
          urgentNotEmpty: true,
          pendingNotEmpty: true,
          lastFlushTookUrgent: false,
        ),
        isTrue,
      );
    });

    test('回归：预热大批量不得让下拉刷新的新标题连续挨饿', () {
      // 场景复刻 3.6.7 评估：urgent 积压 200 条预热，pending 是下拉刷新
      // 刚出来的 10 条新标题。旧「排他取空」逻辑下 pending 要等 urgent
      // 全部排空（20+ 轮）才轮到；交替策略下最迟第 2 轮就轮到。
      var urgent = 200;
      var pending = 10;
      var lastTookUrgent = false;
      var round = 0;
      var firstPendingRound = 0;
      while (urgent > 0 || pending > 0) {
        round++;
        final takeUrgent = nextFlushFromUrgent(
          urgentNotEmpty: urgent > 0,
          pendingNotEmpty: pending > 0,
          lastFlushTookUrgent: lastTookUrgent,
        );
        if (takeUrgent) {
          urgent -= 10;
          if (urgent < 0) urgent = 0;
        } else {
          if (firstPendingRound == 0) firstPendingRound = round;
          pending -= 10;
          if (pending < 0) pending = 0;
        }
        lastTookUrgent = takeUrgent;
        if (round > 60) fail('排空轮数失控');
      }
      expect(firstPendingRound, lessThanOrEqualTo(2));
    });
  });

  group('nextFlushTier 三级队列优先级', () {
    test('precache 绝不抢占 urgent 或 visible', () {
      expect(
        nextFlushTier(
          urgentNotEmpty: false,
          visibleNotEmpty: true,
          precacheNotEmpty: true,
          lastFlushTookUrgent: false,
        ),
        TranslationQueueTier.visible,
      );
      expect(
        nextFlushTier(
          urgentNotEmpty: true,
          visibleNotEmpty: false,
          precacheNotEmpty: true,
          lastFlushTookUrgent: true,
        ),
        TranslationQueueTier.urgent,
      );
      expect(
        nextFlushTier(
          urgentNotEmpty: true,
          visibleNotEmpty: true,
          precacheNotEmpty: true,
          lastFlushTookUrgent: false,
        ),
        TranslationQueueTier.urgent,
      );
      expect(
        nextFlushTier(
          urgentNotEmpty: true,
          visibleNotEmpty: true,
          precacheNotEmpty: true,
          lastFlushTookUrgent: true,
        ),
        TranslationQueueTier.visible,
      );
    });

    test('仅当 urgent 与 visible 都空时才消费 precache', () {
      expect(
        nextFlushTier(
          urgentNotEmpty: false,
          visibleNotEmpty: false,
          precacheNotEmpty: true,
          lastFlushTookUrgent: true,
        ),
        TranslationQueueTier.precache,
      );
      expect(
        nextFlushTier(
          urgentNotEmpty: false,
          visibleNotEmpty: false,
          precacheNotEmpty: false,
          lastFlushTookUrgent: false,
        ),
        isNull,
      );
    });
  });

  group('takeQueueWindow 小窗口切片', () {
    test('按插入顺序取前 maxItems 项并保留剩余项', () {
      final q = <String>{'a', 'b', 'c', 'd', 'e'};
      expect(takeQueueWindow(q, 2), ['a', 'b']);
      expect(q, {'c', 'd', 'e'});
      expect(takeQueueWindow(q, 10), ['c', 'd', 'e']);
      expect(q, isEmpty);
      expect(takeQueueWindow(q, 5), isEmpty);
      expect(takeQueueWindow(<String>{'x'}, 0), isEmpty);
    });
  });

  group('TranslationRetryTracker 冷却退避重试', () {
    test('退避阶梯 2s -> 30s -> 90s -> 300s，永不永久丢弃', () {
      var clock = DateTime(2026, 12, 24, 15, 0, 0);
      final tracker = TranslationRetryTracker(now: () => clock)
        // 首次失败：冷却 2s
        ..recordFailure('item');
      expect(tracker.canAttempt('item'), isFalse);
      expect(tracker.delayUntilNextRetry(), const Duration(seconds: 2));

      clock = clock.add(const Duration(seconds: 2));
      expect(tracker.canAttempt('item'), isTrue);
      expect(tracker.takeReadyForRetry(), ['item']);
      // 已标记 queued：不再反复返回 Duration.zero
      expect(tracker.takeReadyForRetry(), isEmpty);
      expect(tracker.delayUntilNextRetry(), isNull);

      // 第二次失败：冷却 30s
      tracker.recordFailure('item');
      expect(tracker.delayUntilNextRetry(), const Duration(seconds: 30));
      clock = clock.add(const Duration(seconds: 30));
      expect(tracker.takeReadyForRetry(), ['item']);

      // 第三次失败：冷却 90s
      tracker.recordFailure('item');
      expect(tracker.delayUntilNextRetry(), const Duration(seconds: 90));
      clock = clock.add(const Duration(seconds: 90));
      expect(tracker.takeReadyForRetry(), ['item']);

      // 第四次及以后：上限 300s
      tracker.recordFailure('item');
      expect(tracker.delayUntilNextRetry(), const Duration(seconds: 300));
      clock = clock.add(const Duration(seconds: 300));
      expect(tracker.takeReadyForRetry(), ['item']);

      tracker.recordFailure('item');
      expect(tracker.delayUntilNextRetry(), const Duration(seconds: 300));

      // 成功后彻底清除
      tracker.markSucceeded('item');
      expect(tracker.isEmpty, isTrue);
      expect(tracker.canAttempt('item'), isTrue);
    });

    test('超 maxEntries 时按插入顺序淘汰最老条目', () {
      final clock = DateTime(2026, 12, 24, 15, 0, 0);
      final tracker = TranslationRetryTracker(now: () => clock, maxEntries: 2)
        ..recordFailure('a')
        ..recordFailure('b')
        ..recordFailure('c');
      expect(tracker.length, 2);
      expect(tracker.canAttempt('a'), isTrue);
      expect(tracker.canAttempt('b'), isFalse);
      expect(tracker.canAttempt('c'), isFalse);
    });

    test('clear 清空全部失败记录', () {
      final clock = DateTime(2026, 12, 24, 15, 0, 0);
      final tracker = TranslationRetryTracker(now: () => clock)
        ..recordFailure('x')
        ..clear();
      expect(tracker.isEmpty, isTrue);
      expect(tracker.canAttempt('x'), isTrue);
    });
  });
}
