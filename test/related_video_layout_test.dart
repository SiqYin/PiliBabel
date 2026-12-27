import 'dart:io';

import 'package:PiliPlus/common/skeleton/video_card_h.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/video_card/video_card_h.dart';
import 'package:PiliPlus/common/widgets/video_popup_menu.dart';
import 'package:PiliPlus/models/model_hot_video_item.dart';
import 'package:PiliPlus/pages/video/related/view.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

HotVideoItemModel _makeVideoItem({
  String title = '【测试】这是一段足够长的两行标题用来验证大字号下封面与文字底边对齐情况',
  String ownerName = '测试UP主名称',
  int view = 21000,
  int danmaku = 15,
}) {
  return HotVideoItemModel.fromJson({
    'aid': 1001,
    'cid': 2002,
    'bvid': 'BV1test00001',
    'pic': '',
    'title': title,
    'pubdate': DateTime.now()
            .subtract(const Duration(hours: 3))
            .millisecondsSinceEpoch ~/
        1000,
    'duration': 357,
    'owner': {
      'mid': 42,
      'name': ownerName,
      'face': '',
    },
    'stat': {
      'view': view,
      'danmaku': danmaku,
    },
  });
}

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    hiveDir = await Directory('.dart_tool')
        .createTemp('related-video-layout-test-');
    Hive.init(hiveDir.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.video = await Hive.openBox('video');
    GStorage.localCache = await Hive.openBox('localCache');
    NetworkImgLayer.reduceLuxColor = null;
    GlobalData();
    Get.put<UiTranslateService>(UiTranslateService(), permanent: true);
  });

  tearDownAll(() async {
    if (Get.isRegistered<UiTranslateService>()) {
      Get.delete<UiTranslateService>(force: true);
    }
    await Hive.close();
    if (hiveDir.existsSync()) {
      await hiveDir.delete(recursive: true);
    }
  });

  testWidgets('adaptive VideoCardH aligns cover and metadata across text scales', (
    tester,
  ) async {
    final item = _makeVideoItem();
    final measuredExtents = <double, double>{};

    for (final scale in [0.85, 1.0, 1.2, 1.4, 1.6, 2.0]) {
      final widths = scale <= 1.6 ? [280.0, 420.0, 600.0] : [360.0, 420.0, 600.0];
      for (final cardWidth in widths) {
        late double extent;

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  extent = measureRelatedVideoMainAxisExtent(context);
                  return Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: cardWidth,
                      height: extent,
                      child: VideoCardH(
                        videoItem: item,
                        adaptive: true,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );

        expect(
          tester.takeException(),
          isNull,
          reason: 'scale=$scale width=$cardWidth should not overflow',
        );

        measuredExtents[scale] = extent;

        final coverFinder = find.byType(AspectRatio);
        expect(coverFinder, findsOneWidget);
        final coverRect = tester.getRect(coverFinder);
        expect(
          coverRect.height,
          closeTo(extent - 10, 0.5),
          reason: 'cover height should fill card content height (scale=$scale)',
        );
        expect(
          coverRect.width / coverRect.height,
          closeTo(Style.aspectRatio, 0.01),
          reason: 'cover must maintain 16:10 aspect ratio (scale=$scale)',
        );

        final titleFinder = find.text(item.title);
        expect(titleFinder, findsOneWidget);
        final titleRect = tester.getRect(titleFinder);
        expect(titleRect.top, greaterThanOrEqualTo(coverRect.top - 0.5));
        final titleParagraph = tester.renderObject<RenderParagraph>(
          titleFinder,
        );
        final titleBoxes = titleParagraph.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: item.title.length),
        );
        expect(titleBoxes.map((b) => b.top.round()).toSet().length, 2);
        expect(
          titleBoxes.last.bottom,
          lessThanOrEqualTo(titleParagraph.size.height + 0.5),
        );

        final ownerFinder = find.textContaining(item.owner.name!);
        expect(ownerFinder, findsOneWidget);
        final ownerRect = tester.getRect(ownerFinder);
        expect(ownerRect.bottom, lessThanOrEqualTo(coverRect.bottom + 0.5));

        final menuRect = tester.getRect(find.byType(VideoPopupMenu));
        expect(ownerRect.right, lessThanOrEqualTo(menuRect.left + 0.5));
      }
    }

    expect(measuredExtents[0.85], 110.0);
    expect(measuredExtents[1.0], 110.0);
    expect(measuredExtents[1.6]!, greaterThan(110.0));
    expect(measuredExtents[1.6]!, lessThan(160.0));
    expect(measuredExtents[2.0]!, greaterThanOrEqualTo(measuredExtents[1.6]!));
  });

  testWidgets('VideoCardHSkeleton does not overflow in narrow widths', (
    tester,
  ) async {
    for (final width in [280.0, 300.0, 420.0]) {
      late double extent;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: true),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.6),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                extent = measureRelatedVideoMainAxisExtent(context);
                return Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    height: extent,
                    child: const VideoCardHSkeleton(),
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(
        tester.takeException(),
        isNull,
        reason: 'skeleton width=$width at 1.6x should not overflow',
      );
    }
  });
}
