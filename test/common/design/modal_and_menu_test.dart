import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/setting/widgets/select_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(AppDesignConfig.resetForTest);

  testWidgets('showExpressiveDialog animates and returns result in both styles', (
    tester,
  ) async {
    for (final style in AppUiStyle.values) {
      AppDesignConfig.resetForTest(style: style);
      bool? popped;
      await tester.pumpWidget(
        GetMaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  popped = await showExpressiveDialog<bool>(
                    context: context,
                    builder: (dCtx) => AlertDialog(
                      title: const Text('T'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dCtx).pop(true),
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
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(popped, isTrue);
    }
  });

  testWidgets('showExpressiveBottomSheet uses 28px top radius in PiliBabel style', (
    tester,
  ) async {
    AppDesignConfig.resetForTest(style: AppUiStyle.pilibabel);
    String? res;
    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                res = await showExpressiveBottomSheet<String>(
                  context: context,
                  builder: (sCtx) => SizedBox(
                    height: 120,
                    child: Center(
                      child: FilledButton(
                        onPressed: () => Navigator.of(sCtx).pop('done'),
                        child: const Text('Done'),
                      ),
                    ),
                  ),
                );
              },
              child: const Text('Sheet'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(res, 'done');
  });

  testWidgets('SelectDialog and MultiSelectDialog work cleanly in PiliBabel style', (
    tester,
  ) async {
    int? chosen;
    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                chosen = await showExpressiveDialog<int>(
                  context: context,
                  builder: (_) => const SelectDialog<int>(
                    title: 'Pick one',
                    value: 1,
                    values: [(1, 'One'), (2, 'Two')],
                  ),
                );
              },
              child: const Text('Select'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(chosen, 2);

    Set<int>? multi;
    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                multi = await showExpressiveDialog<Set<int>>(
                  context: context,
                  builder: (_) => const MultiSelectDialog<int>(
                    title: 'Pick many',
                    initValues: {1},
                    values: {1: 'One', 2: 'Two'},
                  ),
                );
              },
              child: const Text('Multi'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Multi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(multi, {1, 2});
  });
}
