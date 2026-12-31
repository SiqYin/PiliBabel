import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/main.dart'
    show applyDesktopFramelessTopInset, kDesktopFramelessDragBarHeight;
import 'package:PiliPlus/models_new/search/search_trending/list.dart';
import 'package:PiliPlus/pages/search/widgets/hot_keyword.dart';
import 'package:PiliPlus/pages/search/widgets/search_text.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  tearDownAll(() async {
    Get.reset();
    await GStorage.setting.close();
  });

  setUp(AppDesignConfig.resetForTest);

  group('SimpleScaffold appBar height constraint (Issue #19)', () {
    testWidgets(
      'constrains raw AppBar with expanding flexibleSpace to preferredSize height',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        String? clickedKeyword;
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(useMaterial3: true),
            home: BackdropGroup(
              child: SimpleScaffold(
                extendBodyBehindAppBar: true,
                appBar: AppBar(
                  key: const ValueKey('raw_expanding_appbar'),
                  backgroundColor: Colors.transparent,
                  flexibleSpace: const GlassSurface(
                    tier: GlassTier.standard,
                    borderRadius: BorderRadius.zero,
                    child: SizedBox.expand(),
                  ),
                  title: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: '搜索',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                body: CustomScrollView(
                  slivers: [
                    const SliverPadding(
                      padding: EdgeInsets.only(top: kToolbarHeight),
                    ),
                    SliverToBoxAdapter(
                      child: ElevatedButton(
                        onPressed: () => clickedKeyword = '热搜关键词',
                        child: const Text('热搜关键词'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);

        final appBarSize = tester.getSize(
          find.byKey(const ValueKey('raw_expanding_appbar')),
        );
        expect(appBarSize.height, kToolbarHeight);

        await tester.tap(find.text('热搜关键词'));
        await tester.pump();
        expect(clickedKeyword, '热搜关键词');

        await tester.enterText(find.byType(TextField), 'flutter');
        await tester.pump();
        expect(controller.text, 'flutter');
      },
    );

    testWidgets(
      'constrains non-PreferredSizeWidget expanding appBar to maxHeight',
      (tester) async {
        tester.view.physicalSize = const Size(1000, 600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: SimpleScaffold(
              extendBodyBehindAppBar: true,
              appBar: SizedBox.expand(key: ValueKey('non_preferred_appbar')),
              body: SizedBox.expand(),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          tester
              .getSize(find.byKey(const ValueKey('non_preferred_appbar')))
              .height,
          600.0,
        );
      },
    );
  });

  group('Desktop frameless DragToMoveArea top inset', () {
    test('raises top padding/viewPadding to drag bar height without shrinking larger values', () {
      const zeroData = MediaQueryData(size: Size(1280, 800));
      final adjusted = applyDesktopFramelessTopInset(zeroData);
      expect(adjusted.padding.top, kDesktopFramelessDragBarHeight);
      expect(adjusted.viewPadding.top, kDesktopFramelessDragBarHeight);

      const largeData = MediaQueryData(
        size: Size(1280, 800),
        padding: EdgeInsets.only(top: 40),
        viewPadding: EdgeInsets.only(top: 40),
      );
      final preserved = applyDesktopFramelessTopInset(largeData);
      expect(preserved.padding.top, 40.0);
      expect(preserved.viewPadding.top, 40.0);
    });

    testWidgets(
      'keeps GlassAppBar controls clickable below the 24px frameless drag bar',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        var dragBarHit = false;
        var actionHit = false;
        final focusNode = FocusNode();
        final controller = TextEditingController();
        addTearDown(focusNode.dispose);
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(useMaterial3: true),
            home: Stack(
              children: [
                Positioned.fill(
                  child: Builder(
                    builder: (context) => MediaQuery(
                      data: applyDesktopFramelessTopInset(
                        MediaQuery.of(context),
                      ),
                      child: BackdropGroup(
                        child: SimpleScaffold(
                          extendBodyBehindAppBar: true,
                          appBar: GlassAppBar(
                            key: const ValueKey('framed_glass_appbar'),
                            title: TextField(
                              focusNode: focusNode,
                              controller: controller,
                              decoration: const InputDecoration(
                                hintText: '搜索',
                                border: InputBorder.none,
                              ),
                            ),
                            actions: [
                              IconButton(
                                key: const ValueKey('glass_search_action'),
                                icon: const Icon(Icons.search),
                                onPressed: () => actionHit = true,
                              ),
                            ],
                          ),
                          body: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: kDesktopFramelessDragBarHeight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => dragBarHit = true,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);

        expect(
          tester.getSize(find.byKey(const ValueKey('framed_glass_appbar'))).height,
          kToolbarHeight + kDesktopFramelessDragBarHeight,
        );
        expect(
          tester.getTopLeft(find.byType(TextField)).dy,
          greaterThanOrEqualTo(kDesktopFramelessDragBarHeight),
        );

        await tester.tap(find.byType(TextField));
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);
        expect(dragBarHit, isFalse);

        await tester.tap(find.byKey(const ValueKey('glass_search_action')));
        await tester.pump();
        expect(actionHit, isTrue);
        expect(dragBarHit, isFalse);

        await tester.tapAt(const Offset(100, 10));
        await tester.pump();
        expect(dragBarHit, isTrue);
      },
    );
  });

  group('Desktop landscape SearchPage pill & keyword clicks', () {
    testWidgets(
      'focuses TextField when tapping outer pill padding and clicks hot/history keywords in SliverCrossAxisGroup',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final focusNode = FocusNode();
        final controller = TextEditingController();
        addTearDown(focusNode.dispose);
        addTearDown(controller.dispose);

        final clicked = <String>[];

        void focusOnTap() {
          if (!controller.selection.isValid) {
            controller.selection = TextSelection.collapsed(
              offset: controller.text.length,
            );
          }
          focusNode.requestFocus();
        }

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light(useMaterial3: true),
            home: BackdropGroup(
              child: SimpleScaffold(
                extendBodyBehindAppBar: true,
                appBar: GlassAppBar(
                  title: MouseRegion(
                    cursor: SystemMouseCursors.text,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: focusOnTap,
                      child: GlassSurface(
                        key: const ValueKey('search_glass_pill'),
                        tier: GlassTier.subtle,
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        borderRadius: AppShapes.pillBorderRadius,
                        child: TextField(
                          autofocus: false,
                          focusNode: focusNode,
                          controller: controller,
                          textAlignVertical: TextAlignVertical.center,
                          onTap: focusOnTap,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: '搜索',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                body: CustomScrollView(
                  slivers: [
                    const SliverPadding(
                      padding: EdgeInsets.only(top: kToolbarHeight),
                    ),
                    SliverCrossAxisGroup(
                      slivers: [
                        SliverHotKeyword(
                          hotSearchList: [
                            SearchTrendingItemModel(keyword: '热搜词A'),
                            SearchTrendingItemModel(keyword: '热搜词B'),
                          ],
                          onClick: (String kw) => clicked.add('hot:$kw'),
                        ),
                        SliverToBoxAdapter(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              SearchText(
                                text: '历史词1',
                                onTap: (String kw) => clicked.add('hist:$kw'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(focusNode.hasFocus, isFalse);

        // Tap outer edge padding inside the 40px GlassSurface pill.
        final pillTopLeft = tester.getTopLeft(
          find.byKey(const ValueKey('search_glass_pill')),
        );
        await tester.tapAt(pillTopLeft + const Offset(4, 4));
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);

        await tester.tap(find.text('热搜词A'));
        await tester.pump();
        await tester.tap(find.text('历史词1'));
        await tester.pump();

        expect(clicked, ['hot:热搜词A', 'hist:历史词1']);
      },
    );
  });
}
