import 'dart:async';

import 'package:PiliPlus/models/home/rcmd/result.dart';
import 'package:PiliPlus/pages/rcmd/controller.dart';
import 'package:PiliPlus/utils/feed_cold_start.dart';
import 'package:PiliPlus/utils/feed_next_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    FeedColdStart.resetForTest();
    FeedNextPage.resetForTest();
  });

  RcmdVideoItemAppModel fakeVideo(int aid, {String cover = 'https://i0.hdslb.com/test.jpg'}) {
    return RcmdVideoItemAppModel.fromJson({
      'args': {'aid': aid, 'up_id': 1, 'up_name': 'UP'},
      'title': 'Video $aid',
      'cover': cover,
      'goto': 'av',
      'param': aid.toString(),
      'uri': 'bilibili://video/$aid',
    });
  }

  group('FeedColdStart.takeOrAwait', () {
    test('awaits an in-flight cold-start fetch instead of missing and consumes once', () async {
      final completer = Completer<List<RcmdVideoItemAppModel>?>();
      FeedColdStart.registerInFlightForTest(completer.future);

      final waiter = FeedColdStart.takeOrAwait(timeout: const Duration(seconds: 2));
      completer.complete([fakeVideo(101), fakeVideo(102)]);

      final result = await waiter;
      expect(result, isNotNull);
      expect(result!.length, 2);
      expect(FeedColdStart.hit, 1);
      expect(FeedColdStart.miss, 0);

      // Consumed once -> second take returns null
      expect(FeedColdStart.take(), isNull);
    });

    test('returns null when cold-start payload has no cover URLs', () async {
      final completer = Completer<List<RcmdVideoItemAppModel>?>();
      FeedColdStart.registerInFlightForTest(completer.future);

      final waiter = FeedColdStart.takeOrAwait(timeout: const Duration(seconds: 2));
      completer.complete([fakeVideo(201, cover: '')]);

      expect(await waiter, isNull);
      expect(FeedColdStart.miss, 1);
    });
  });

  group('FeedNextPage.takeOrAwait', () {
    test('awaits matching in-flight prefetch and discards stale generations', () async {
      final gen = FeedNextPage.generation;
      final completer = Completer<Object?>();
      FeedNextPage.registerInFlight(1, gen, completer.future);

      final waiter = FeedNextPage.takeOrAwait(1, timeout: const Duration(seconds: 2));
      final payload = [fakeVideo(301)];
      completer.complete(payload);
      expect(await waiter, same(payload));

      // Stale generation discarded after bumpGeneration
      final gen2 = FeedNextPage.generation;
      final staleCompleter = Completer<Object?>();
      FeedNextPage.registerInFlight(2, gen2, staleCompleter.future);
      final staleWaiter = FeedNextPage.takeOrAwait(2, timeout: const Duration(seconds: 2));
      FeedNextPage.bumpGeneration();
      staleCompleter.complete([fakeVideo(302)]);
      expect(await staleWaiter, isNull);
    });
  });

  group('RcmdController.desiredInitialCardsFor', () {
    test('scales initial card count cleanly from phone to tablet and desktop', () {
      final phone = RcmdController.desiredInitialCardsFor(
        screenWidth: 390,
        screenHeight: 844,
        cardWidth: 240,
      );
      final tablet = RcmdController.desiredInitialCardsFor(
        screenWidth: 1280,
        screenHeight: 800,
        cardWidth: 240,
      );
      final desktop = RcmdController.desiredInitialCardsFor(
        screenWidth: 1600,
        screenHeight: 900,
        cardWidth: 240,
      );
      expect(phone, lessThanOrEqualTo(10));
      expect(tablet, greaterThanOrEqualTo(18));
      expect(desktop, greaterThanOrEqualTo(24));
    });
  });
}
