import 'package:PiliPlus/common/widgets/media_feature_badges.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child, {TextDirection direction = TextDirection.ltr}) {
    return MaterialApp(
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SizedBox(
            width: 240,
            height: 160,
            child: Stack(children: [child]),
          ),
        ),
      ),
    );
  }

  testWidgets('positions unified micro-badges at top-left matching cover buttons', (
    tester,
  ) async {
    var liveTaps = 0;
    var hdrTaps = 0;
    await tester.pumpWidget(
      wrap(
        MediaFeatureBadges(
          showLive: true,
          showHdr: true,
          onToggleLive: () => liveTaps++,
          onToggleHdr: () => hdrTaps++,
        ),
      ),
    );

    final pos = tester.widget<Positioned>(find.byType(Positioned));
    expect(pos.top, 6);
    expect(pos.left, 7);
    expect(pos.right, isNull);

    final liveContainer = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(liveContainer.constraints?.minHeight, 19);
    expect(
      (liveContainer.decoration as BoxDecoration).color,
      Colors.black54,
    );

    await tester.tap(find.byIcon(Icons.motion_photos_on_rounded));
    await tester.tap(find.text('HDR'));
    expect(liveTaps, 1);
    expect(hdrTaps, 1);
  });

  testWidgets('Live badge lights up orange and expands to 23px when active', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const MediaFeatureBadges(
          showLive: true,
          showHdr: false,
          isLiveActive: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final container = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(
      (container.decoration as BoxDecoration).color,
      MediaFeatureBadges.liveOrange,
    );
    expect(container.constraints?.minHeight, 23);
    expect(find.byIcon(Icons.motion_photos_auto_rounded), findsOneWidget);
  });

  testWidgets('mirrors badges to top-right in RTL direction', (tester) async {
    await tester.pumpWidget(
      wrap(
        const MediaFeatureBadges(showLive: true, showHdr: true),
        direction: TextDirection.rtl,
      ),
    );

    final pos = tester.widget<Positioned>(find.byType(Positioned));
    expect(pos.top, 6);
    expect(pos.right, 7);
    expect(pos.left, isNull);
  });
}
