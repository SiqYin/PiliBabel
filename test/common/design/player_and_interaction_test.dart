import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/action_item.dart';
import 'package:PiliPlus/pages/video/introduction/ugc/widgets/menu_row.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/app_bar_ani.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/common_btn.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
  });

  setUp(AppDesignConfig.resetForTest);

  Widget wrap(Widget child, {Key? key}) {
    return MaterialApp(
      key: key,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('ActionItem motion & style', () {
    testWidgets('toggles selectStatus with AnimatedSwitcher in PiliBabel full mode and handles taps', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
      );
      var tapped = 0;
      var selected = false;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => wrap(
            Row(
              children: [
                ActionItem(
                  icon: const Icon(Icons.thumb_up_outlined),
                  selectIcon: const Icon(Icons.thumb_up),
                  selectStatus: selected,
                  semanticsLabel: 'like',
                  text: selected ? '101' : '100',
                  onTap: () {
                    tapped++;
                    setState(() => selected = !selected);
                  },
                ),
                ActionItem(
                  icon: const Icon(Icons.star_border),
                  selectIcon: const Icon(Icons.star),
                  selectStatus: selected,
                  semanticsLabel: 'fav',
                  expand: false,
                  onTap: () => tapped++,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(PressableScale), findsNWidgets(2));
      expect(find.byType(AnimatedSwitcher), findsNWidgets(3));
      expect(find.byIcon(Icons.thumb_up_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.thumb_up_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(tapped, 1);
      expect(find.byIcon(Icons.thumb_up), findsOneWidget);
      expect(find.text('101'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.star));
      await tester.pumpAndSettle();
      expect(tapped, 2);
    });

    testWidgets('disables icon AnimatedSwitcher in off motion and PiliPlus style', (tester) async {
      for (final scenario in [
        (AppUiStyle.pilibabel, AppMotionLevel.off),
        (AppUiStyle.piliplus, AppMotionLevel.full),
      ]) {
        AppDesignConfig.resetForTest(
          style: scenario.$1,
          motionLevel: scenario.$2,
        );
        await tester.pumpWidget(
          wrap(
            ActionItem(
              icon: const Icon(Icons.thumb_up_outlined),
              selectIcon: const Icon(Icons.thumb_up),
              selectStatus: false,
              semanticsLabel: 'like',
              expand: false,
              onTap: () {},
            ),
            key: ValueKey(scenario),
          ),
        );
        expect(find.byType(AnimatedSwitcher), findsNothing);
        expect(find.byIcon(Icons.thumb_up_outlined), findsOneWidget);
      }
    });
  });

  group('ActionRowLineItem motion & fallback', () {
    testWidgets('uses AnimatedContainer in PiliBabel style and falls back in PiliPlus style', (tester) async {
      var tapped = 0;
      AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
      await tester.pumpWidget(
        wrap(
          ActionRowLineItem(
            selectStatus: true,
            text: '定时',
            iconData: Icons.timer_outlined,
            onTap: () => tapped++,
          ),
          key: const ValueKey('expressive'),
        ),
      );
      expect(find.byType(AnimatedContainer), findsOneWidget);
      expect(find.byType(PressableScale), findsOneWidget);
      await tester.tap(find.text('定时'));
      await tester.pumpAndSettle();
      expect(tapped, 1);

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pumpWidget(
        wrap(
          ActionRowLineItem(
            selectStatus: false,
            text: '定时',
            iconData: Icons.timer_outlined,
            onTap: () => tapped++,
          ),
          key: const ValueKey('classic'),
        ),
      );
      expect(find.byType(AnimatedContainer), findsNothing);
      expect(find.byType(PressableScale), findsNothing);
      await tester.tap(find.text('定时'));
      await tester.pumpAndSettle();
      expect(tapped, 2);
    });
  });

  group('ComBtn & AppBarAni', () {
    testWidgets('ComBtn wraps interactive buttons in PressableScale and fires onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ComBtn(
                icon: const Icon(Icons.play_arrow),
                tooltip: 'Play',
                onTap: () => taps++,
              ),
              const ComBtn(
                icon: Icon(Icons.info_outline),
              ),
            ],
          ),
        ),
      );
      expect(find.byType(PressableScale), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('AppBarAni fades and slides in PiliBabel style, slides only in PiliPlus style', (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
      );
      await tester.pumpWidget(
        wrap(
          AppBarAni(
            controller: controller,
            isTop: true,
            isFullScreen: false,
            removeSafeArea: true,
            child: const SizedBox(height: 48, child: Text('TopBar')),
          ),
          key: const ValueKey('appbar-expressive'),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(AppBarAni),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBarAni),
          matching: find.byType(SlideTransition),
        ),
        findsOneWidget,
      );

      controller.value = 0.5;
      await tester.pump();
      controller.value = 1.0;
      await tester.pump();
      expect(find.text('TopBar'), findsOneWidget);

      AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
      await tester.pumpWidget(
        wrap(
          AppBarAni(
            controller: controller,
            isTop: false,
            isFullScreen: false,
            removeSafeArea: true,
            child: const SizedBox(height: 48, child: Text('BottomBar')),
          ),
          key: const ValueKey('appbar-classic'),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(AppBarAni),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(AppBarAni),
          matching: find.byType(SlideTransition),
        ),
        findsOneWidget,
      );
      expect(find.text('BottomBar'), findsOneWidget);
    });
  });
}
