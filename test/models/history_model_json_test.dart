import 'package:PiliPlus/models_new/history/history.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('History JSON round-trip', () {
    test('preserves fields and normalizes cid == 0 to null', () {
      final original = History(
        oid: 123456,
        epid: 789,
        bvid: 'BV1xx411c7mD',
        page: 2,
        cid: 654321,
        business: 'archive',
      );
      final restored = History.fromJson(original.toJson());
      expect(restored.oid, 123456);
      expect(restored.epid, 789);
      expect(restored.bvid, 'BV1xx411c7mD');
      expect(restored.page, 2);
      expect(restored.cid, 654321);
      expect(restored.business, 'archive');

      final zeroCid = History.fromJson(
        History(oid: 1, cid: 0, business: 'live').toJson(),
      );
      expect(zeroCid.cid, isNull);
      expect(zeroCid.business, 'live');
    });
  });

  group('HistoryItemModel JSON round-trip', () {
    test('preserves all persisted fields and playbackProgress', () {
      final item = HistoryItemModel(
        title: 'Test Video',
        cover: 'https://example.com/cover.jpg',
        covers: const ['https://example.com/a.jpg'],
        uri: 'https://www.bilibili.com/bangumi/play/ep10',
        history: History(
          oid: 99,
          epid: 10,
          bvid: 'BV1ab411c7mD',
          page: 1,
          cid: 888,
          business: 'pgc',
        ),
        videos: 12,
        authorName: 'Tester',
        authorMid: 42,
        viewAt: 1733100000,
        progress: 125,
        badge: '番剧',
        showTitle: '第1話',
        duration: 1440,
        isFav: 1,
        kid: 1001,
        tagName: '动画',
        liveStatus: 1,
      );

      final restored = HistoryItemModel.fromJson(item.toJson());
      expect(restored.title, item.title);
      expect(restored.cover, item.cover);
      expect(restored.covers, item.covers);
      expect(restored.uri, item.uri);
      expect(restored.history.oid, 99);
      expect(restored.history.epid, 10);
      expect(restored.history.bvid, 'BV1ab411c7mD');
      expect(restored.history.page, 1);
      expect(restored.history.cid, 888);
      expect(restored.history.business, 'pgc');
      expect(restored.videos, 12);
      expect(restored.authorName, 'Tester');
      expect(restored.authorMid, 42);
      expect(restored.viewAt, 1733100000);
      expect(restored.progress, 125);
      expect(restored.playbackProgress, 125000);
      expect(restored.badge, '番剧');
      expect(restored.showTitle, '第1話');
      expect(restored.duration, 1440);
      expect(restored.isFav, 1);
      expect(restored.kid, 1001);
      expect(restored.tagName, '动画');
      expect(restored.liveStatus, 1);
    });

    test('completed progress (-1) maps playbackProgress to 0', () {
      final item = HistoryItemModel(
        history: History(oid: 1, business: 'archive'),
        progress: -1,
      );
      expect(HistoryItemModel.fromJson(item.toJson()).playbackProgress, 0);
    });
  });
}
