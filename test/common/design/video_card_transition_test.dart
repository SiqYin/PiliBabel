import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/badge.dart';
import 'package:PiliPlus/models/common/badge_type.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
  });

  tearDownAll(() async {
    await GStorage.setting.close();
  });

  setUp(AppDesignConfig.resetForTest);

  test('ThemeUtils registers ExpressivePageTransitionsBuilder only in PiliBabel style', () {
    final cs = ColorScheme.fromSeed(seedColor: Colors.indigo);

    AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
    final expressive = ThemeUtils.getThemeData(
      colorScheme: cs,
      isDynamic: false,
    );
    expect(
      expressive.pageTransitionsTheme.builders[TargetPlatform.windows],
      isA<ExpressivePageTransitionsBuilder>(),
    );
    expect(
      expressive.pageTransitionsTheme.builders[TargetPlatform.linux],
      isA<ExpressivePageTransitionsBuilder>(),
    );

    AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
    final classic = ThemeUtils.getThemeData(
      colorScheme: cs,
      isDynamic: false,
    );
    expect(
      classic.pageTransitionsTheme.builders[TargetPlatform.windows],
      isNull,
    );
  });

  testWidgets('ExpressivePageTransitionsBuilder builds cleanly across all modes', (
    tester,
  ) async {
    for (final mode in AppMotionLevel.values) {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: mode,
      );
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(mode),
          theme: ThemeData(
            useMaterial3: true,
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: ExpressivePageTransitionsBuilder(),
                TargetPlatform.windows: ExpressivePageTransitionsBuilder(),
              },
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: Text('Next')),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('PBadge uses pill radius in PiliBabel style and compact radius in PiliPlus style', (
    tester,
  ) async {
    AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          body: PBadge(text: 'LIVE', isStack: false, size: PBadgeSize.medium),
        ),
      ),
    );
    var dec =
        tester.widget<Container>(find.byType(Container).first).decoration
            as BoxDecoration;
    expect(dec.borderRadius, AppShapes.pillBorderRadius);

    AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          body: PBadge(text: 'LIVE', isStack: false, size: PBadgeSize.medium),
        ),
      ),
    );
    dec =
        tester.widget<Container>(find.byType(Container).first).decoration
            as BoxDecoration;
    expect(dec.borderRadius, const BorderRadius.all(Radius.circular(4)));
  });
}
