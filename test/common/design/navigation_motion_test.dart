import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide NavigationIndicator;

void main() {
  setUp(AppDesignConfig.resetForTest);

  testWidgets('BubbleTabBar renders pill track in PiliBabel style and falls back in PiliPlus style', (
    tester,
  ) async {
    int tapped = -1;
    await tester.pumpWidget(
      GetMaterialApp(
        home: DefaultTabController(
          length: 3,
          child: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  BubbleTabBar(
                    controller: DefaultTabController.of(context),
                    isScrollable: true,
                    tabAlignment: TabAlignment.center,
                    onTap: (i) => tapped = i,
                    tabs: const [
                      Tab(text: '推荐'),
                      Tab(text: '热门'),
                      Tab(text: '番剧'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('热门'));
    await tester.pumpAndSettle();
    expect(tapped, 1);

    AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
    await tester.pumpAndSettle();
    await tester.tap(find.text('番剧'));
    await tester.pumpAndSettle();
    expect(tapped, 2);
  });

  testWidgets('BubbleTabBar supports RTL scrollable layout cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DefaultTabController(
            length: 3,
            child: Builder(
              builder: (context) => Scaffold(
                body: BubbleTabBar(
                  controller: DefaultTabController.of(context),
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: const [
                    Tab(text: 'Tab 1'),
                    Tab(text: 'Tab 2'),
                    Tab(text: 'Tab 3'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tab 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FloatingNavigationBar uses sliding AnimatedPositioned pill in PiliBabel style', (
    tester,
  ) async {
    int selected = 0;
    await tester.pumpWidget(
      GetMaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: FloatingNavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (i) => setState(() => selected = i),
              destinations: const [
                FloatingNavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: '首页',
                ),
                FloatingNavigationDestination(
                  icon: Icon(Icons.dynamic_feed_outlined),
                  selectedIcon: Icon(Icons.dynamic_feed),
                  label: '动态',
                ),
                FloatingNavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(AnimatedPositioned), findsOneWidget);

    final initialLeft = tester
        .widget<AnimatedPositioned>(find.byType(AnimatedPositioned))
        .left!;
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    final movedLeft = tester
        .widget<AnimatedPositioned>(find.byType(AnimatedPositioned))
        .left!;
    expect(movedLeft, greaterThan(initialLeft));

    // Switch to PiliPlus style: reverts to per-slot NavigationIndicator
    AppDesignConfig.resetForTest(style: AppUiStyle.piliplus);
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedPositioned), findsNothing);
    expect(find.byType(NavigationIndicator), findsWidgets);
  });
}
