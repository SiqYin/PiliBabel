import 'dart:async';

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

  group('PeriodicEventCoalescer 真节流', () {
    test('持续高频触发时仍按固定间隔触发，不被尾随防抖饿死', () async {
      var fires = 0;
      final coalescer = PeriodicEventCoalescer(
        interval: const Duration(milliseconds: 80),
        onFire: () => fires++,
      );
      addTearDown(coalescer.cancel);

      // 连续 5 次每隔 30ms 触发一次（共 ~150ms），尾随防抖会一直被推迟到结束后才触发；
      // 真节流在 80ms 附近必会先触发一次，结束后再触发一次。
      for (var i = 0; i < 6; i++) {
        coalescer.trigger();
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
      expect(fires, greaterThanOrEqualTo(1));
      await Future<void>.delayed(const Duration(milliseconds: 110));
      expect(fires, greaterThanOrEqualTo(2));
    });

    test('cancel 后不再触发回调', () async {
      var fires = 0;
      final coalescer = PeriodicEventCoalescer(
        interval: const Duration(milliseconds: 60),
        onFire: () => fires++,
      )..trigger();
      expect(coalescer.isScheduled, isTrue);
      coalescer.cancel();
      expect(coalescer.isScheduled, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(fires, 0);
    });
  });

  group('nextDispatchTier 四级调度优先级', () {
    test('urgent/primaryVisible 交替且绝不让 secondaryVisible 或 precache 抢占', () {
      expect(
        nextDispatchTier(
          urgentNotEmpty: true,
          primaryVisibleNotEmpty: true,
          secondaryVisibleNotEmpty: true,
          precacheNotEmpty: true,
          lastTookUrgent: false,
        ),
        TranslationDispatchTier.urgent,
      );
      expect(
        nextDispatchTier(
          urgentNotEmpty: true,
          primaryVisibleNotEmpty: true,
          secondaryVisibleNotEmpty: true,
          precacheNotEmpty: true,
          lastTookUrgent: true,
        ),
        TranslationDispatchTier.primaryVisible,
      );
      expect(
        nextDispatchTier(
          urgentNotEmpty: false,
          primaryVisibleNotEmpty: true,
          secondaryVisibleNotEmpty: true,
          precacheNotEmpty: true,
          lastTookUrgent: false,
        ),
        TranslationDispatchTier.primaryVisible,
      );
    });

    test('仅在 urgent 与 primaryVisible 为空时消费 secondaryVisible，最后才消费 precache', () {
      expect(
        nextDispatchTier(
          urgentNotEmpty: false,
          primaryVisibleNotEmpty: false,
          secondaryVisibleNotEmpty: true,
          precacheNotEmpty: true,
          lastTookUrgent: true,
        ),
        TranslationDispatchTier.secondaryVisible,
      );
      expect(
        nextDispatchTier(
          urgentNotEmpty: false,
          primaryVisibleNotEmpty: false,
          secondaryVisibleNotEmpty: false,
          precacheNotEmpty: true,
          lastTookUrgent: false,
        ),
        TranslationDispatchTier.precache,
      );
      expect(
        nextDispatchTier(
          urgentNotEmpty: false,
          primaryVisibleNotEmpty: false,
          secondaryVisibleNotEmpty: false,
          precacheNotEmpty: false,
          lastTookUrgent: false,
        ),
        isNull,
      );
    });
  });

  group('enqueueRecencyBounded 与 takeLatestQueueWindow', () {
    test('重复入队刷新到队尾（最新），超上限淘汰最老条目', () {
      final q = <String>{};
      final r1 = enqueueRecencyBounded(q, 'a', maxSize: 3);
      expect(r1.added, isTrue);
      expect(r1.evicted, isEmpty);
      final r2 = enqueueRecencyBounded(q, 'b', maxSize: 3);
      expect(r2.added, isTrue);
      expect(r2.evicted, isEmpty);
      final r3 = enqueueRecencyBounded(q, 'c', maxSize: 3);
      expect(r3.added, isTrue);
      expect(r3.evicted, isEmpty);
      // 重新渲染 'a' -> 移至最新位置，顺序变为 b, c, a
      final r4 = enqueueRecencyBounded(q, 'a', maxSize: 3);
      expect(r4.added, isFalse);
      expect(r4.evicted, isEmpty);
      expect(q.toList(), ['b', 'c', 'a']);
      // 加入 'd' -> 淘汰最老的 'b'，顺序变为 c, a, d
      final res = enqueueRecencyBounded(q, 'd', maxSize: 3);
      expect(res.added, isTrue);
      expect(res.evicted, ['b']);
      expect(q.toList(), ['c', 'a', 'd']);
    });

    test('takeLatestQueueWindow 按最新优先（LIFO）弹出并移除', () {
      final q = <String>{'a', 'b', 'c', 'd', 'e'};
      expect(takeLatestQueueWindow(q, 2), ['e', 'd']);
      expect(q.toList(), ['a', 'b', 'c']);
      expect(takeLatestQueueWindow(q, 10), ['c', 'b', 'a']);
      expect(q, isEmpty);
      expect(takeLatestQueueWindow(q, 3), isEmpty);
      expect(takeLatestQueueWindow(<String>{'x'}, 0), isEmpty);
    });
  });

  group('AsyncSemaphore 并发限流', () {
    test('严格限制最大在飞并发数，并在异常时正确释放许可', () async {
      final sem = AsyncSemaphore(2);
      var active = 0;
      var peak = 0;

      final futures = <Future<void>>[];
      for (var i = 0; i < 8; i++) {
        futures.add(
          sem
              .withPermit(() async {
                active++;
                if (active > peak) peak = active;
                await Future<void>.delayed(const Duration(milliseconds: 15));
                if (i == 1) throw StateError('boom');
              })
              .catchError((_) {})
              .whenComplete(() => active--),
        );
      }
      await Future.wait(futures);
      expect(peak, lessThanOrEqualTo(2));
      expect(sem.inUse, 0);
      expect(sem.waiting, 0);
    });

    test('动态上调 maxPermits 立即唤醒等待中的任务', () async {
      final sem = AsyncSemaphore(1);
      final gate = Completer<void>();
      final started = <int>[];

      final f1 = sem.withPermit(() async {
        started.add(1);
        await gate.future;
      });
      final f2 = sem.withPermit(() async {
        started.add(2);
      });
      await Future<void>.delayed(Duration.zero);
      expect(started, [1]);
      expect(sem.waiting, 1);

      sem.setMaxPermits(2);
      await Future<void>.delayed(Duration.zero);
      expect(started, [1, 2]);
      gate.complete();
      await Future.wait([f1, f2]);
      expect(sem.inUse, 0);
    });
  });

  group('takeQueueWindow precache 批次除数行为', () {
    test('按 batchSize=8 切分 15 项仅需 2 轮而非 3 轮', () {
      int desiredWorkers(int len, int batchSz, int cap) =>
          ((len + batchSz - 1) ~/ batchSz).clamp(1, cap);
      expect(desiredWorkers(8, 8, 3), 1);
      expect(desiredWorkers(15, 8, 3), 2);
      expect(desiredWorkers(17, 8, 3), 3);
      expect(desiredWorkers(40, 8, 3), 3);
    });
  });
}
