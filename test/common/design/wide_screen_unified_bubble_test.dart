import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/pages/setting/pages/color_select.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    if (!Hive.isBoxOpen('setting')) {
      GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    }
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateEnabled = false;
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  setUp(() async {
    await GStorage.setting.clear();
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateEnabled = false;
    AppDesignConfig.resetForTest();
    ThemeColorRotationService.instance.resetForTest();
  });

  testWidgets('FloatingNavigationBar dynamically widens slots for long translated labels', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          bottomNavigationBar: Center(
            heightFactor: 1,
            child: FloatingNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: const [
                FloatingNavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'トップページ',
                ),
                FloatingNavigationDestination(
                  icon: Icon(Icons.dynamic_feed_outlined),
                  selectedIcon: Icon(Icons.dynamic_feed),
                  label: '投稿',
                ),
                FloatingNavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: '私の',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('トップページ'), findsOneWidget);

    final indicator = tester.widget<Positioned>(
      find.byKey(const ValueKey('floating_nav_active_indicator')),
    );
    expect(indicator.width, greaterThanOrEqualTo(92.0));
  });

  testWidgets('FloatingBubbleHideAnimator collapses without restarting on repeated ticks and expands on idle', (tester) async {
    final showBottomBar = true.obs;
    final observed = <double>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FloatingBubbleHideAnimator(
            showBottomBar: showBottomBar,
            topBarHeight: 56.0,
            builder: (_, progress) {
              observed.add(progress);
              return const SizedBox(width: 240, height: 64);
            },
            classicBuilder: (_) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(observed.last, 0.0);

    // Start collapse (simulating scroll wheel tick 1)
    showBottomBar.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final midProgress = observed.last;
    expect(midProgress, greaterThan(0.1));
    expect(midProgress, lessThan(0.9));

    // Repeated hidden signal mid-collapse should not reset progress backward
    showBottomBar
      ..value = true
      ..value = false;
    await tester.pump(const Duration(milliseconds: 60));
    expect(observed.last, greaterThanOrEqualTo(midProgress));

    await tester.pumpAndSettle();
    expect(observed.last, 1.0);

    // Expand back after idle
    showBottomBar.value = true;
    await tester.pumpAndSettle();
    expect(observed.last, 0.0);
  });

  testWidgets('ColorSelectPage expands never-repeat and steps controls when auto rotation is ON', (tester) async {
    ThemeColorRotationService.instance.initOnColdStart();

    await tester.pumpWidget(
      const GetMaterialApp(home: ColorSelectPage()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byKey(const ValueKey('auto_color_rotation_switch')), findsOneWidget);
    expect(find.byKey(const ValueKey('auto_color_rotation_never_repeat_switch')), findsOneWidget);
    expect(find.byKey(const ValueKey('auto_color_rotation_steps_input')), findsOneWidget);

    // Turn OFF auto rotation -> sub-controls collapse
    await tester.tap(find.byKey(const ValueKey('auto_color_rotation_switch')));
    await tester.pumpAndSettle();
    expect(Pref.autoColorRotation, isFalse);
    expect(find.byKey(const ValueKey('auto_color_rotation_never_repeat_switch')), findsNothing);
    expect(find.byKey(const ValueKey('auto_color_rotation_steps_input')), findsNothing);

    // Turn ON auto rotation -> sub-controls expand again
    await tester.tap(find.byKey(const ValueKey('auto_color_rotation_switch')));
    await tester.pumpAndSettle();
    expect(Pref.autoColorRotation, isTrue);
    expect(find.byKey(const ValueKey('auto_color_rotation_never_repeat_switch')), findsOneWidget);
    expect(find.byKey(const ValueKey('auto_color_rotation_steps_input')), findsOneWidget);

    // Update steps input to out-of-range value -> clamps to 100
    await tester.enterText(
      find.byKey(const ValueKey('auto_color_rotation_steps_input')),
      '250',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(Pref.autoColorRotationSteps, 100);
  });
}
