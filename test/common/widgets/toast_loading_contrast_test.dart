import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/quality_downgrade_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color fg, Color bg) {
  final l1 = fg.computeLuminance();
  final l2 = bg.computeLuminance();
  final bright = l1 > l2 ? l1 : l2;
  final dark = l1 > l2 ? l2 : l1;
  return (bright + 0.05) / (dark + 0.05);
}

Color _resolvedColor(Color? c) => c ?? Colors.transparent;

void main() {
  setUp(() {
    AppDesignConfig.resetForTest();
    CustomToast.toastOpacity = 1.0;
  });

  group('Video HUD & Loading bubble contrast (Items 1 & 2)', () {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final blurEnabled in [true, false]) {
        final modeLabel = '${brightness.name}, blur=$blurEnabled';

        testWidgets(
          'CustomToast text maintains high contrast over black and white ($modeLabel)',
          (tester) async {
            AppDesignConfig.resetForTest(blurEnabled: blurEnabled);
            final theme = brightness == Brightness.light
                ? ThemeData.light(useMaterial3: true)
                : ThemeData.dark(useMaterial3: true);

            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: const Scaffold(
                  backgroundColor: Colors.black,
                  body: Center(
                    child: CustomToast('当前线路过慢，已切换到备用线路'),
                  ),
                ),
              ),
            );
            await tester.pump();

            final glass = tester.widget<GlassSurface>(find.byType(GlassSurface));
            final fill = _resolvedColor(glass.overrideColor);
            final text = tester.widget<Text>(
              find.text('当前线路过慢，已切换到备用线路'),
            );
            final fg = _resolvedColor(text.style?.color);

            for (final backdrop in [Colors.black, Colors.white]) {
              final effBg = Color.alphaBlend(fill, backdrop);
              final effFg = Color.alphaBlend(fg, effBg);
              expect(
                _contrastRatio(effFg, effBg),
                greaterThanOrEqualTo(7.0),
                reason:
                    'CustomToast contrast failed for $modeLabel over $backdrop',
              );
            }
          },
        );

        testWidgets(
          'LoadingWidget spinner & text stay readable over black, white, and scrim ($modeLabel)',
          (tester) async {
            AppDesignConfig.resetForTest(blurEnabled: blurEnabled);
            final theme = brightness == Brightness.light
                ? ThemeData.light(useMaterial3: true)
                : ThemeData.dark(useMaterial3: true);

            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: const Scaffold(
                  backgroundColor: Colors.black,
                  body: Center(child: LoadingWidget('发送中...')),
                ),
              ),
            );
            await tester.pump();

            final glass = tester.widget<GlassSurface>(find.byType(GlassSurface));
            final fill = _resolvedColor(glass.overrideColor);
            final spinner = tester.widget<CircularProgressIndicator>(
              find.byType(CircularProgressIndicator),
            );
            final spinnerColor =
                (spinner.valueColor as AlwaysStoppedAnimation<Color>).value;
            final text = tester.widget<Text>(find.text('发送中...'));
            final textColor = _resolvedColor(text.style?.color);

            final scrimOverWhite = Color.alphaBlend(
              const Color(0x80000000),
              Colors.white,
            );
            for (final backdrop in [
              Colors.black,
              Colors.white,
              scrimOverWhite,
            ]) {
              final effBg = Color.alphaBlend(fill, backdrop);
              final effText = Color.alphaBlend(textColor, effBg);
              final effSpinner = Color.alphaBlend(spinnerColor, effBg);
              expect(
                _contrastRatio(effText, effBg),
                greaterThanOrEqualTo(7.0),
                reason: 'Loading text failed for $modeLabel over $backdrop',
              );
              expect(
                _contrastRatio(effSpinner, effBg),
                greaterThanOrEqualTo(5.5),
                reason: 'Loading spinner failed for $modeLabel over $backdrop',
              );
            }
          },
        );

        testWidgets(
          'NotifyWarning icon & text stay readable over black and white ($modeLabel)',
          (tester) async {
            AppDesignConfig.resetForTest(blurEnabled: blurEnabled);
            final theme = brightness == Brightness.light
                ? ThemeData.light(useMaterial3: true)
                : ThemeData.dark(useMaterial3: true);

            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: const Scaffold(
                  backgroundColor: Colors.black,
                  body: Center(child: NotifyWarning('警告')),
                ),
              ),
            );
            await tester.pump();

            final glass = tester.widget<GlassSurface>(find.byType(GlassSurface));
            final fill = _resolvedColor(glass.overrideColor);
            final icon = tester.widget<Icon>(
              find.byIcon(Icons.warning_amber_rounded),
            );
            final text = tester.widget<Text>(find.text('警告'));
            final iconColor = _resolvedColor(icon.color);
            final textColor = _resolvedColor(text.style?.color);

            for (final backdrop in [Colors.black, Colors.white]) {
              final effBg = Color.alphaBlend(fill, backdrop);
              expect(
                _contrastRatio(Color.alphaBlend(textColor, effBg), effBg),
                greaterThanOrEqualTo(7.0),
              );
              expect(
                _contrastRatio(Color.alphaBlend(iconColor, effBg), effBg),
                greaterThanOrEqualTo(7.0),
              );
            }
          },
        );

        testWidgets(
          'QualityDowngradeBubble text and buttons stay readable over black and white ($modeLabel)',
          (tester) async {
            AppDesignConfig.resetForTest(blurEnabled: blurEnabled);
            final theme = brightness == Brightness.light
                ? ThemeData.light(useMaterial3: true)
                : ThemeData.dark(useMaterial3: true);

            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: Scaffold(
                  backgroundColor: Colors.black,
                  body: Center(
                    child: QualityDowngradeBubble(
                      nextDesc: '720P',
                      onAccept: () {},
                      onDismiss: () {},
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();

            final glass = tester.widget<GlassSurface>(find.byType(GlassSurface));
            final fill = _resolvedColor(glass.overrideColor);
            final msgText = tester.widget<Text>(
              find.text('当前网速带不动该画质，是否降到 720P？'),
            );
            final dismissBtn = tester.widget<TextButton>(
              find.byType(TextButton),
            );
            final acceptBtn = tester.widget<FilledButton>(
              find.byType(FilledButton),
            );

            final msgColor = _resolvedColor(msgText.style?.color);
            final dismissFg = dismissBtn.style!.foregroundColor!.resolve({});
            final acceptBg = acceptBtn.style!.backgroundColor!.resolve({});
            final acceptFg = acceptBtn.style!.foregroundColor!.resolve({});

            for (final backdrop in [Colors.black, Colors.white]) {
              final effBg = Color.alphaBlend(fill, backdrop);
              expect(
                _contrastRatio(Color.alphaBlend(msgColor, effBg), effBg),
                greaterThanOrEqualTo(7.0),
              );
              expect(
                _contrastRatio(
                  Color.alphaBlend(_resolvedColor(dismissFg), effBg),
                  effBg,
                ),
                greaterThanOrEqualTo(5.5),
              );
              final resolvedAcceptBg = Color.alphaBlend(
                _resolvedColor(acceptBg),
                effBg,
              );
              expect(
                _contrastRatio(
                  Color.alphaBlend(_resolvedColor(acceptFg), resolvedAcceptBg),
                  resolvedAcceptBg,
                ),
                greaterThanOrEqualTo(4.5),
              );
            }
          },
        );
      }
    }
  });
}
