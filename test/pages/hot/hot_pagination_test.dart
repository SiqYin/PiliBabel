import 'dart:async';

import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/pages/hot/controller.dart';
import 'package:PiliPlus/pages/hot/view.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryBox extends Fake implements Box<dynamic> {
  final Map<dynamic, dynamic> _data = <dynamic, dynamic>{};

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      _data.containsKey(key) ? _data[key] : defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    _data[key] = value;
  }
}

HotVideoItemModel _hotItem(int aid, {String tname = '单机游戏'}) =>
    HotVideoItemModel.fromJson({
      'aid': aid,
      'cid': aid * 10,
      'bvid': 'BV$aid',
      'title': 'video-$aid',
      'tname': tname,
      'pic': '',
      'pubdate': 1700000000,
      'duration': 120,
      'owner': {'mid': aid, 'name': 'up-$aid', 'face': ''},
      'stat': {'view': 1000, 'like': 100, 'danmaku': 10},
    });

class _TestHotController extends HotController {
  _TestHotController({
    required this.handler,
    super.delay,
    super.now,
    super.isFilterActive,
  });

  final Future<LoadingState<HotVideoListData>> Function(int pn) handler;
  final List<int> requestedPages = <int>[];

  @override
  Future<LoadingState<HotVideoListData>> customGetData() {
    requestedPages.add(page);
    return handler(page);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GStorage.setting = _MemoryBox();
    GStorage.localCache = _MemoryBox();
    GStorage.video = _MemoryBox();
    await GStorage.setting.put(SettingBoxKey.showHotRcmd, false);
  });

  setUp(() {
    Get.testMode = true;
    Get.put<UiTranslateService>(UiTranslateService(), permanent: true);
  });

  tearDown(Get.reset);

  test('第1页剩2条、第2页过滤空(立即发)、第3页补齐(等1.2s)', () async {
    var clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delays = <Duration>[];

    final controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (d) async {
        delays.add(d);
        clock = clock.add(d);
      },
      handler: (pn) async {
        clock = clock.add(const Duration(milliseconds: 50));
        return switch (pn) {
          1 => Success(
            HotVideoListData(
              list: [_hotItem(1), _hotItem(2)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          2 => const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          ),
          3 => Success(
            HotVideoListData(
              list: [_hotItem(3), _hotItem(4), _hotItem(5), _hotItem(6)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          _ => const Success(
            HotVideoListData(list: [], noMore: true, rawCount: 0),
          ),
        };
      },
    );

    await controller.onRefresh();
    expect(controller.requestedPages, [1]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [1, 2]);
    expect(controller.isEnd, isFalse);
    expect(controller.hitAutoLoadCap, isFalse);
    expect(delays, isEmpty);

    await controller.onLoadMore();
    expect(controller.requestedPages, [1, 2, 3]);
    expect(delays, [const Duration(milliseconds: 1200)]);
    expect(
      controller.loadingState.value.data?.map((e) => e.aid),
      [1, 2, 3, 4, 5, 6],
    );
    expect(controller.isEnd, isFalse);
    expect(controller.hitAutoLoadCap, isTrue);
    expect(controller.page, 4);
  });

  test('连续空页在3页预算耗尽后暂停自动续拉，手动继续加载重置预算', () async {
    var clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delays = <Duration>[];

    final controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (d) async {
        delays.add(d);
        clock = clock.add(d);
      },
      handler: (pn) async {
        if (pn <= 3) {
          return const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          );
        }
        return Success(
          HotVideoListData(
            list: [_hotItem(pn)],
            noMore: false,
            rawCount: 20,
          ),
        );
      },
    );

    await controller.onRefresh();
    expect(controller.requestedPages, [1, 2, 3]);
    expect(delays, [const Duration(milliseconds: 1200)]);
    expect(controller.loadingState.value.data, isEmpty);
    expect(controller.hasFilteredOut, isTrue);
    expect(controller.isEnd, isFalse);
    expect(controller.hitAutoLoadCap, isTrue);

    await controller.onLoadMore();
    expect(controller.requestedPages, [1, 2, 3]);

    await controller.onManualLoadMore();
    expect(controller.requestedPages, [1, 2, 3, 4]);
    expect(delays, [
      const Duration(milliseconds: 1200),
      const Duration(milliseconds: 1200),
    ]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [4]);
    expect(controller.hitAutoLoadCap, isFalse);
  });

  test('稀疏结果(共3条)达3页预算后停止自动加载，用户滚动后重置预算', () async {
    var clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delays = <Duration>[];

    final controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (d) async {
        delays.add(d);
        clock = clock.add(d);
      },
      handler: (pn) async {
        return switch (pn) {
          1 => Success(
            HotVideoListData(
              list: [_hotItem(1), _hotItem(2)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          2 => const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          ),
          3 => Success(
            HotVideoListData(
              list: [_hotItem(3)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          4 => Success(
            HotVideoListData(
              list: [_hotItem(4)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          _ => const Success(
            HotVideoListData(list: [], noMore: true, rawCount: 0),
          ),
        };
      },
    );

    await controller.onRefresh();
    await controller.onLoadMore();
    expect(controller.requestedPages, [1, 2, 3]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [1, 2, 3]);
    expect(controller.hitAutoLoadCap, isTrue);

    await controller.onLoadMore();
    expect(controller.requestedPages, [1, 2, 3]);

    clock = clock.add(const Duration(seconds: 2));
    controller.onUserScroll(nearBottom: true);
    await Future<void>.delayed(Duration.zero);
    expect(controller.requestedPages, [1, 2, 3, 4]);
    expect(delays, [const Duration(milliseconds: 1200)]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [1, 2, 3, 4]);
  });

  test('服务端真实 noMore=true 时不再补拉并正确区分过滤空与原始空', () async {
    final filteredEmpty = _TestHotController(
      isFilterActive: () => true,
      handler: (_) async => const Success(
        HotVideoListData(list: [], noMore: true, rawCount: 20),
      ),
    );
    await filteredEmpty.onRefresh();
    expect(filteredEmpty.requestedPages, [1]);
    expect(filteredEmpty.isEnd, isTrue);
    expect(filteredEmpty.hasFilteredOut, isTrue);
    expect(filteredEmpty.hitAutoLoadCap, isFalse);

    final rawEmpty = _TestHotController(
      isFilterActive: () => true,
      handler: (_) async => const Success(
        HotVideoListData(list: [], noMore: true, rawCount: 0),
      ),
    );
    await rawEmpty.onRefresh();
    expect(rawEmpty.requestedPages, [1]);
    expect(rawEmpty.isEnd, isTrue);
    expect(rawEmpty.hasFilteredOut, isFalse);
  });

  test('在加载更多冷却等待期间下拉刷新会作废旧请求并从第1页重启', () async {
    final clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delayCompleter = Completer<void>();
    var refreshRound = 0;

    final controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (_) => delayCompleter.future,
      handler: (pn) async {
        if (pn == 1) {
          refreshRound++;
          return Success(
            HotVideoListData(
              list: [_hotItem(refreshRound * 100 + 1)],
              noMore: false,
              rawCount: 20,
            ),
          );
        }
        return const Success(
          HotVideoListData(list: [], noMore: false, rawCount: 20),
        );
      },
    );

    await controller.onRefresh();
    expect(controller.loadingState.value.data?.map((e) => e.aid), [101]);

    final loadMoreFuture = controller.onLoadMore();
    await Future<void>.delayed(Duration.zero);
    expect(controller.requestedPages, [1, 2]);
    expect(controller.isLoadingMore.value, isTrue);

    await controller.onRefresh();
    delayCompleter.complete();
    await loadMoreFuture;

    expect(controller.requestedPages, [1, 2, 1]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [201]);
    expect(controller.page, 2);
    expect(controller.isLoading, isFalse);
    expect(controller.isLoadingMore.value, isFalse);
  });

  test('未开启过滤时不施加延时与3页预算上限', () async {
    final delays = <Duration>[];
    final controller = _TestHotController(
      isFilterActive: () => false,
      delay: (d) async => delays.add(d),
      handler: (pn) async => Success(
        HotVideoListData(
          list: [_hotItem(pn)],
          noMore: false,
          rawCount: 1,
        ),
      ),
    );

    await controller.onRefresh();
    await controller.onLoadMore();
    await controller.onLoadMore();
    await controller.onLoadMore();

    expect(controller.requestedPages, [1, 2, 3, 4]);
    expect(delays, isEmpty);
    expect(controller.hitAutoLoadCap, isFalse);
  });

  test('removeItem 按对象移除并标记 hasFilteredOut', () async {
    final item1 = _hotItem(1);
    final item2 = _hotItem(2);
    final controller = _TestHotController(
      isFilterActive: () => true,
      handler: (_) async => Success(
        HotVideoListData(
          list: [item1, item2],
          noMore: false,
          rawCount: 2,
        ),
      ),
    );

    await controller.onRefresh();
    expect(controller.hasFilteredOut, isFalse);

    controller.removeItem(item1);
    expect(controller.hasFilteredOut, isTrue);
    expect(controller.loadingState.value.data, [item2]);
  });

  test('请求进行中持续收到滚动通知不会清零轮次计数或绕过1.2s冷却与3页上限', () async {
    var clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delays = <Duration>[];
    late _TestHotController controller;

    var rejectedDuringLoad = false;
    controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (d) async {
        delays.add(d);
        rejectedDuringLoad |= !controller.onUserScroll(nearBottom: true);
        rejectedDuringLoad |= !controller.onUserScroll(nearBottom: true);
        clock = clock.add(d);
      },
      handler: (pn) async {
        rejectedDuringLoad |= !controller.onUserScroll(nearBottom: true);
        clock = clock.add(const Duration(milliseconds: 50));
        return switch (pn) {
          1 => Success(
            HotVideoListData(
              list: [_hotItem(1), _hotItem(2)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          2 => const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          ),
          3 => const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          ),
          _ => Success(
            HotVideoListData(
              list: [_hotItem(pn)],
              noMore: false,
              rawCount: 20,
            ),
          ),
        };
      },
    );

    await controller.onRefresh();
    await controller.onLoadMore();

    expect(rejectedDuringLoad, isTrue);
    expect(controller.requestedPages, [1, 2, 3]);
    expect(delays, [const Duration(milliseconds: 1200)]);
    expect(controller.hitAutoLoadCap, isTrue);
    expect(controller.isLoading, isFalse);

    clock = clock.add(const Duration(seconds: 2));
    expect(controller.onUserScroll(nearBottom: true), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(controller.requestedPages, [1, 2, 3, 4]);
  });

  testWidgets('HotPage挂载底部按钮后由列表构建触发加载不会在build阶段抛setState异常', (
    tester,
  ) async {
    var clock = DateTime(2026, 12, 19, 23, 0, 0);
    final delays = <Duration>[];

    final controller = _TestHotController(
      isFilterActive: () => true,
      now: () => clock,
      delay: (d) async {
        delays.add(d);
        clock = clock.add(d);
      },
      handler: (pn) async {
        clock = clock.add(const Duration(milliseconds: 50));
        return switch (pn) {
          1 => Success(
            HotVideoListData(
              list: [_hotItem(1), _hotItem(2)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          2 => const Success(
            HotVideoListData(list: [], noMore: false, rawCount: 20),
          ),
          3 => Success(
            HotVideoListData(
              list: [_hotItem(3)],
              noMore: false,
              rawCount: 20,
            ),
          ),
          _ => const Success(
            HotVideoListData(list: [], noMore: true, rawCount: 0),
          ),
        };
      },
    );

    Get.put<HotController>(controller);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: HotPage())));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(controller.requestedPages, [1, 2, 3]);
    expect(delays, [const Duration(milliseconds: 1200)]);
    expect(controller.loadingState.value.data?.map((e) => e.aid), [1, 2, 3]);
    expect(controller.isLoading, isFalse);
    expect(controller.isLoadingMore.value, isFalse);
    expect(controller.hitAutoLoadCap, isTrue);
    expect(find.text('继续加载'), findsOneWidget);
  });
}
