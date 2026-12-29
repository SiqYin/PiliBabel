import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/quality_downgrade_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppDesignConfig.resetForTest);

  Widget wrap(Widget child) => MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(
      body: Align(alignment: Alignment.bottomCenter, child: child),
    ),
  );

  group('QualityDowngradeBubble', () {
    testWidgets('PiliBabel 新风格展示提示文案、胶囊按钮并支持接受防重入', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
        blurEnabled: false,
      );
      var acceptCount = 0;
      var dismissCount = 0;

      await tester.pumpWidget(
        wrap(
          QualityDowngradeBubble(
            nextDesc: '720P 高清',
            onAccept: () => acceptCount++,
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('当前网速带不动该画质，是否降到 720P 高清？'), findsOneWidget);
      expect(find.text('降到 720P 高清'), findsOneWidget);
      expect(find.text('暂不'), findsOneWidget);

      await tester.tap(find.text('降到 720P 高清'));
      await tester.tap(find.text('降到 720P 高清'));
      await tester.pump();
      expect(acceptCount, 1);
      expect(dismissCount, 0);
    });

    testWidgets('点击暂不播放退场动画后触发 onDismiss', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
        blurEnabled: false,
      );
      var dismissCount = 0;

      await tester.pumpWidget(
        wrap(
          QualityDowngradeBubble(
            nextDesc: '480P',
            onAccept: () {},
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('暂不'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
      expect(dismissCount, 1);
    });

    testWidgets('倒计时结束自动收起并触发 onDismiss', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.pilibabel,
        motionLevel: AppMotionLevel.full,
        blurEnabled: false,
      );
      var dismissCount = 0;

      await tester.pumpWidget(
        wrap(
          QualityDowngradeBubble(
            nextDesc: '360P',
            displayDuration: const Duration(milliseconds: 300),
            onAccept: () {},
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 250));
      expect(dismissCount, 1);
    });

    testWidgets('PiliPlus 原风格回退简洁提示条且按钮正常响应', (tester) async {
      AppDesignConfig.resetForTest(
        style: AppUiStyle.piliplus,
        motionLevel: AppMotionLevel.off,
        blurEnabled: false,
      );
      var acceptCount = 0;
      var dismissCount = 0;

      await tester.pumpWidget(
        wrap(
          QualityDowngradeBubble(
            nextDesc: '720P',
            onAccept: () => acceptCount++,
            onDismiss: () => dismissCount++,
          ),
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.speed_outlined), findsOneWidget);
      expect(find.text('降到 720P'), findsOneWidget);
      expect(find.text('暂不'), findsOneWidget);

      await tester.tap(find.text('暂不'));
      await tester.pump();
      expect(dismissCount, 1);
      expect(acceptCount, 0);
    });
  });
}
