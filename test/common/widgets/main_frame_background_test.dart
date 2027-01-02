import 'package:PiliPlus/common/widgets/main_frame_background.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: child);

Finder _firstRepaintBoundary() => find
    .descendant(
      of: find.byType(MainFrameBackground),
      matching: find.byType(RepaintBoundary),
    )
    .first;

void main() {
  testWidgets('uses plain ColoredBox background and transparent Material host',
      (tester) async {
    const bg = Color(0xFFF7FBF8);
    MaterialInkController? inkHost;

    await tester.pumpWidget(
      _wrap(
        MainFrameBackground(
          backgroundColor: bg,
          child: Builder(
            builder: (context) {
              inkHost = Material.maybeOf(context);
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );

    final rootFinder = find.byType(MainFrameBackground);
    expect(rootFinder, findsOneWidget);

    final boxes = tester.widgetList<ColoredBox>(
      find.descendant(of: rootFinder, matching: find.byType(ColoredBox)),
    );
    expect(boxes.length, 1);
    expect(boxes.single.color, bg);

    final materials = tester.widgetList<Material>(
      find.descendant(of: rootFinder, matching: find.byType(Material)),
    );
    expect(materials.length, 1);
    expect(materials.single.type, MaterialType.transparency);
    expect(materials.single.color, isNull);

    // InkWell 等子组件能解析到透明的 Material 祖先。
    expect(inkHost, isNotNull);
  });

  testWidgets('RepaintBoundary key changes with background color and generation',
      (tester) async {
    await tester.pumpWidget(
      _wrap(const MainFrameBackground(backgroundColor: Color(0xFFF5F5F5), generation: 1)),
    );
    final rb1 = tester.widget<RepaintBoundary>(_firstRepaintBoundary());

    await tester.pumpWidget(
      _wrap(const MainFrameBackground(backgroundColor: Color(0xFFF5F5F5), generation: 2)),
    );
    final rb2 = tester.widget<RepaintBoundary>(_firstRepaintBoundary());
    expect(rb2.key, isNot(rb1.key));

    await tester.pumpWidget(
      _wrap(const MainFrameBackground(backgroundColor: Color(0xFFF6F6F6), generation: 2)),
    );
    final rb3 = tester.widget<RepaintBoundary>(_firstRepaintBoundary());
    expect(rb3.key, isNot(rb2.key));
  });

  testWidgets('preserves PageView active page across theme color and generation changes',
      (tester) async {
    final pageController = PageController(initialPage: 2);
    addTearDown(pageController.dispose);

    Widget buildHost(Color bg, int gen) => _wrap(
      MainFrameBackground(
        backgroundColor: bg,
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

    await tester.pumpWidget(buildHost(const Color(0xFF141218), 1));
    await tester.pumpAndSettle();
    expect(find.text('Mine'), findsOneWidget);
    expect(pageController.page?.round(), 2);
    final rbDark = tester.widget<RepaintBoundary>(_firstRepaintBoundary());

    // Simulate switching dark -> light theme and incrementing color generation.
    await tester.pumpWidget(buildHost(const Color(0xFFFEF7FF), 2));
    await tester.pumpAndSettle();
    final rbLight = tester.widget<RepaintBoundary>(_firstRepaintBoundary());

    expect(rbLight.key, isNot(rbDark.key));
    expect(pageController.page?.round(), 2);
    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });
}
