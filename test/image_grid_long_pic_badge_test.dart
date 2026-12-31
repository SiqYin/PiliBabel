import 'dart:io';

import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/common/widgets/cover_translate_button.dart';
import 'package:PiliPlus/common/widgets/image_grid/image_grid_view.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('pilibabel_image_grid_');
    Hive.init(tempDir.path);
    GStorage.setting = await Hive.openBox('setting_image_grid_test');
    ImageModel.enableLivePhoto = false;
    ImageGridView.horizontalPreview = false;
    ImageGridView.enableImgMenu = false;
  });

  tearDownAll(() async {
    await GStorage.setting.close();
    await tempDir.delete(recursive: true);
  });

  testWidgets(
    'ImageGridView places long-image badge at top-right above CoverTranslateButton',
    (tester) async {
      final picArr = List<ImageModel>.generate(
        3,
        (_) => ImageModel(
          width: 1080,
          height: 4000,
          url: '',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 340,
                child: ImageGridView(picArr: picArr),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final badgeFinder = find.byType(PBadge);
      final btnFinder = find.byType(CoverTranslateButton);
      expect(badgeFinder, findsNWidgets(3));
      expect(btnFinder, findsNWidgets(3));

      final badgeWidget = tester.widget<PBadge>(badgeFinder.first);
      expect(badgeWidget.maxLines, 1);
      expect(badgeWidget.overflow, TextOverflow.ellipsis);

      final gridRect = tester.getRect(find.byType(ImageGridView));
      final tileWidth = (gridRect.width - 10) / 3;
      final firstTileRect = Rect.fromLTWH(
        gridRect.left,
        gridRect.top + 6,
        tileWidth,
        tileWidth,
      );

      final badgeRect = tester.getRect(badgeFinder.first);
      final btnRect = tester.getRect(btnFinder.first);

      expect(badgeRect.top, lessThan(btnRect.top));
      expect(badgeRect.overlaps(btnRect), isFalse);
      expect(badgeRect.left, greaterThanOrEqualTo(firstTileRect.left - 0.5));
      expect(badgeRect.right, lessThanOrEqualTo(firstTileRect.right + 0.5));
    },
  );

  testWidgets(
    'PBadge with long translated labels stays bounded at top-right without overlap',
    (tester) async {
      const tileSize = 110.0;
      for (final label in [
        '長い画像',
        'Very Long Vertical Image Badge Label',
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  key: ValueKey(label),
                  width: tileSize,
                  height: tileSize,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const SizedBox.expand(),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: tileSize - 12,
                          ),
                          child: PBadge(
                            text: label,
                            isStack: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const CoverTranslateButton(cover: '', isLongPic: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final tileRect = tester.getRect(find.byKey(ValueKey(label)));
        final badgeFinder = find.byType(PBadge);
        final btnFinder = find.byType(CoverTranslateButton);
        final badgeRect = tester.getRect(badgeFinder);
        final btnRect = tester.getRect(btnFinder);

        final textWidget = tester.widget<Text>(
          find.descendant(of: badgeFinder, matching: find.byType(Text)),
        );
        expect(textWidget.maxLines, 1);
        expect(textWidget.overflow, TextOverflow.ellipsis);
        expect(textWidget.softWrap, isFalse);

        expect(badgeRect.top, lessThan(btnRect.top));
        expect(badgeRect.overlaps(btnRect), isFalse);
        expect(badgeRect.width, lessThanOrEqualTo(tileSize - 12 + 0.5));
        expect(badgeRect.left, greaterThanOrEqualTo(tileRect.left - 0.5));
        expect(badgeRect.right, lessThanOrEqualTo(tileRect.right + 0.5));
      }
    },
  );
}
