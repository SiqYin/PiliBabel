import 'package:PiliPlus/common/design/design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() {
    AppDesignConfig.style.value = AppUiStyle.pilibabel;
    AppDesignConfig.motionLevel.value = AppMotionLevel.full;
    AppDesignConfig.blurEnabled.value = true;
    AppDesignConfig.glassIntensity.value = AppGlassIntensity.standard;
  });

  testWidgets('showExpressiveDialog expands, applies glass theme, and collapses on dismiss', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showExpressiveDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Glass Dialog'),
                      content: const Text('Hello'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    // Mid-expand: dialog should be mounted inside GlassDialogBackdrop and scaled < 1.0.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('Glass Dialog'), findsOneWidget);
    expect(find.byType(GlassDialogBackdrop), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Glass Dialog'), findsOneWidget);

    // Clicking Cancel should trigger smooth collapse (still present mid-reverse).
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Glass Dialog'), findsOneWidget);

    // Fully dismissed after reverse transition completes.
    await tester.pumpAndSettle();
    expect(find.text('Glass Dialog'), findsNothing);
  });
}
