import 'dart:async';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/main_frame_background.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:dio/dio.dart';
import 'package:PiliPlus/models_new/download/audio_cache_entry.dart';
import 'package:PiliPlus/pages/common/common_list_controller.dart';
import 'package:PiliPlus/pages/common/search/keyword_variant_fetch.dart';
import 'package:PiliPlus/pages/download/widgets/audio_cache_item.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/pages/search_panel/video/view.dart';
import 'package:PiliPlus/pages/search_result/view.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

class _PendingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => Future<ResponseBody>.value(
    ResponseBody.fromString(
      '{"code":-1,"message":"offline test"}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    ),
  );

  @override
  void close({bool force = false}) {}
}

class _FakeVariantListController extends CommonListController<List<String>, String>
    with KeywordVariantSearchMixin<List<String>, String> {
  _FakeVariantListController(this._primary, this._fetchImpl);

  final String _primary;
  final Future<LoadingState<List<String>>> Function(String keyword, int page)
  _fetchImpl;

  @override
  Future<String> primaryKeyword() async => _primary;

  @override
  Future<LoadingState<List<String>>> fetchData(String keyword, int page) =>
      _fetchImpl(keyword, page);

  @override
  String? variantItemKey(String item) => item;

  @override
  Future<LoadingState<List<String>>> customGetData() =>
      fetchWithKeywordVariants(fetchData);
}

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    GStorage.localCache = await Hive.openBox('localCache', bytes: Uint8List(0));
  });

  tearDownAll(() async {
    await GStorage.localCache.close();
    await GStorage.setting.close();
  });

  setUp(() {
    Get.reset();
    AppDesignConfig.resetForTest();
  });

  tearDown(Get.reset);

  test('Item 1: fast-lane query back-translation, submit prewarm, and parallel dual search', () {
    final uiTxSrc = File(
      'lib/services/ui_translate/ui_translate_service.dart',
    ).readAsStringSync();
    expect(uiTxSrc, contains('_resolveBuiltinModelForTask(isUiLive: true)'));
    expect(
      uiTxSrc,
      contains("const extraBody = <String, dynamic>{'enable_thinking': false};"),
    );
    expect(uiTxSrc, contains('pool: AiStreamPool.interactive'));
    expect(uiTxSrc, contains('const Duration(seconds: 6)'));

    final searchCtrlSrc = File(
      'lib/pages/search/controller.dart',
    ).readAsStringSync();
    expect(
      searchCtrlSrc,
      contains('unawaited(UiTranslateService.to.translateQuery(controller.text));'),
    );

    final panelCtrlSrc = File(
      'lib/pages/search_panel/controller.dart',
    ).readAsStringSync();
    expect(panelCtrlSrc, contains('final originalFuture = _searchByType(keyword);'));
    expect(panelCtrlSrc, contains('final resolvedFuture = _resolveKeyword();'));
    expect(panelCtrlSrc, contains('final orderedResults = await Future.wait('));
    expect(panelCtrlSrc, contains('if (loadingState.value is! Loading) return;'));
  });

  test('Item 1: KeywordVariantSearchMixin fetches variants in parallel and preserves merged results', () async {
    final started = <String>[];
    final completers = <String, Completer<LoadingState<List<String>>>>{};
    final ctrl = _FakeVariantListController(
      '视频',
      (kw, page) {
        started.add(kw);
        final c = Completer<LoadingState<List<String>>>();
        completers[kw] = c;
        return c.future;
      },
    );

    final future = ctrl.fetchWithKeywordVariants(ctrl.fetchData);
    await Future<void>.delayed(Duration.zero);

    // Primary and Traditional variant ('視頻') must be dispatched concurrently before either completes.
    expect(started, containsAll(['视频', '視頻']));

    completers['視頻']!.complete(Success(['v_trad_1', 'shared']));
    completers['视频']!.complete(Success(['v_hans_1', 'shared']));

    final res = await future;
    expect(res, isA<Success<List<String>>>());
    final items = (res as Success<List<String>>).response;
    expect(items, equals(['v_hans_1', 'shared', 'v_trad_1']));
  });

  test('Item 2: all search sort/filter chips enable translate and PrewarmStrings.search is populated', () {
    for (final path in [
      'lib/pages/search_panel/video/view.dart',
      'lib/pages/search_panel/video/controller.dart',
      'lib/pages/search_panel/user/controller.dart',
      'lib/pages/search_panel/article/controller.dart',
    ]) {
      final src = File(path).readAsStringSync();
      expect(src, contains('translate: true'), reason: path);
    }

    expect(
      PrewarmStrings.search,
      containsAll(['默认排序', '播放多', '新发布', '弹幕多', '收藏多', '评论多']),
    );
    expect(
      PrewarmStrings.all,
      containsAll(['默认排序', '播放多', '新发布']),
    );

    final sliverHeaderSrc = File(
      'lib/common/widgets/sliver/sliver_floating_header.dart',
    ).readAsStringSync();
    expect(
      sliverHeaderSrc,
      contains('hasVisualOverflow: paintExtent < childExtent || effectiveScrollOffset > 0'),
    );
    expect(sliverHeaderSrc, isNot(contains('offset.dy - 2')));
  });

  testWidgets('Item 2: SearchResultPage dark expressive loading state has zero overlap and pill sort chips', (
    tester,
  ) async {
    Request();
    final prevAdapter = Request.dio.httpClientAdapter;
    Request.dio.httpClientAdapter = _PendingAdapter();
    addTearDown(() => Request.dio.httpClientAdapter = prevAdapter);

    Get.parameters = {'keyword': 'nbluecat'};
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: const SearchResultPage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final appBarRect = tester.getRect(find.byType(AppBar));
    final bubbleTabRect = tester.getRect(find.byType(BubbleTabBar));
    final videoPanelSortChip = find.descendant(
      of: find.byType(SearchVideoPanel),
      matching: find.widgetWithText(SearchText, '默认排序'),
    );
    expect(videoPanelSortChip, findsOneWidget);
    final sortChipRect = tester.getRect(videoPanelSortChip);
    final sortWidget = tester.widget<SearchText>(videoPanelSortChip);

    expect(sortWidget.translate, isTrue);
    expect(sortWidget.borderRadius, AppShapes.pillBorderRadius);
    expect(appBarRect.bottom, lessThanOrEqualTo(bubbleTabRect.top + 0.5));
    expect(bubbleTabRect.bottom, lessThanOrEqualTo(sortChipRect.top + 0.5));

    // Confirm there is a ClipRect guarding the TabBarView inside SearchResultPage.
    expect(
      find.ancestor(
        of: find.byType(SearchVideoPanel),
        matching: find.byType(ClipRect),
      ),
      findsWidgets,
    );

    // Unmount and drain any queued microtask/timer cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Item 3: MainFrameBackground keeps PageView on Mine across Light/Dark theme switches', (
    tester,
  ) async {
    final mainCtrlSrc = File('lib/pages/main/controller.dart').readAsStringSync();
    expect(mainCtrlSrc, contains('(controller as PageController).jumpToPage(value);'));

    final pageController = PageController(initialPage: 2);
    addTearDown(pageController.dispose);

    Widget buildApp(Brightness brightness, int gen) {
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF3A6DA2),
        brightness: brightness,
      );
      return MaterialApp(
        theme: ThemeData(colorScheme: scheme),
        home: MainFrameBackground(
          backgroundColor: scheme.surface,
          generation: gen,
          child: PageView(
            controller: pageController,
            children: const [
              Center(child: Text('Home')),
              Center(child: Text('Dynamics')),
              Center(child: Text('Mine')),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp(Brightness.dark, 0));
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsOneWidget);

    await tester.pumpWidget(buildApp(Brightness.light, 1));
    await tester.pumpAndSettle();
    expect(pageController.page?.round(), 2);
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('Item 4: author-deleted archived badges use delete_forever_rounded instead of cloud_off_rounded', (
    tester,
  ) async {
    final videoItemSrc = File(
      'lib/pages/download/detail/widgets/item.dart',
    ).readAsStringSync();
    expect(videoItemSrc, contains('Icons.delete_forever_rounded'));
    expect(videoItemSrc, isNot(contains('Icons.cloud_off_rounded')));
    expect(videoItemSrc, contains("uiTx('原作者已删除 · 离线保存')"));

    final entry = AudioCacheEntry(
      avid: 1,
      bvid: 'BV1del',
      cid: 200,
      title: 'Deleted Audio',
      cover: '',
      filePath: '/nonexistent/audio.m4a',
      ext: 'm4a',
      fileSize: 2048,
      durationMs: 60000,
      qualityCode: 30280,
      qualityDesc: '192K',
      timeCreateStamp: 1700000000,
      isOfflineArchived: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AudioCacheItem(
            entry: entry,
            onTap: () {},
            onMore: () {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.delete_forever_rounded), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_rounded), findsNothing);
    final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
    expect(tooltip.message, '原作者已删除 · 离线保存');
  });
}
