import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/pages/setting/pages/color_select.dart';
import 'package:PiliPlus/pages/setting/widgets/switch_item.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:dynamic_color/dynamic_color.dart' show DynamicColorPlugin;
import 'package:flutter/services.dart' show MethodCall;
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

  testWidgets('ColorSelectPage toggles dynamic color and auto rotation mutually without dangling timers', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(DynamicColorPlugin.channel, (MethodCall call) async {
      return Int64List.fromList(List<int>.filled(65, 0xFF4CAF50));
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(DynamicColorPlugin.channel, null);
    });
    ThemeColorRotationService.instance.initOnColdStart();

    await tester.pumpWidget(
      const GetMaterialApp(home: ColorSelectPage()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final dynamicFinder = find.byKey(const ValueKey('dynamic_color_switch'));
    final autoFinder = find.byKey(const ValueKey('auto_color_rotation_switch'));
    expect(dynamicFinder, findsOneWidget);
    expect(autoFinder, findsOneWidget);
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.dynamicColor, isFalse);

    // Rapidly toggle dynamic color ON -> auto rotation collapses immediately
    await tester.tap(dynamicFinder);
    await tester.pump(const Duration(milliseconds: 50));
    expect(Pref.dynamicColor, isTrue);
    expect(Pref.autoColorRotation, isFalse);

    // Toggle auto rotation back ON before debounced global theme flush
    await tester.tap(autoFinder);
    await tester.pump(const Duration(milliseconds: 50));
    expect(Pref.autoColorRotation, isTrue);
    expect(Pref.dynamicColor, isFalse);

    // Dispose page early to confirm pending theme timer flushes cleanly
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox.shrink()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    AppTransitionScheduler.resetForTest();
  });

  testWidgets('compact msgBadge is strictly centered inside 38x38 circular bubble shell', (tester) async {
    final account = _FakeAccountService()..isLogin.value = true;
    Get
      ..put<AccountService>(account)
      ..put<MainController>(_FakeMainController(account));
    addTearDown(() {
      Get
        ..delete<MainController>(force: true)
        ..delete<AccountService>(force: true);
    });

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: Container(
              key: const ValueKey('bubble_shell'),
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(width: 1),
              ),
              child: msgBadge(Get.find<MainController>(), compact: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final shellRect = tester.getRect(find.byKey(const ValueKey('bubble_shell')));
    final bellRect = tester.getRect(find.byIcon(Icons.notifications_none));
    expect(bellRect.size, const Size(20, 20));
    expect((bellRect.center.dx - shellRect.center.dx).abs(), lessThanOrEqualTo(0.5));
    expect((bellRect.center.dy - shellRect.center.dy).abs(), lessThanOrEqualTo(0.5));
  });

  testWidgets('AppTransitionScheduler debounces rapid updates and flushes cleanly', (tester) async {
    AppTransitionScheduler.resetForTest();
    var calls = 0;
    AppTransitionScheduler.scheduleAppUpdate(
      delay: const Duration(milliseconds: 260),
      beforeUpdate: () => calls++,
    );
    AppTransitionScheduler.scheduleAppUpdate(
      delay: const Duration(milliseconds: 260),
      beforeUpdate: () => calls++,
    );
    expect(AppTransitionScheduler.hasPendingUpdates, isTrue);
    expect(calls, 0);

    AppTransitionScheduler.flushAll();
    expect(AppTransitionScheduler.hasPendingUpdates, isFalse);
    expect(calls, 1);
    await tester.pump();
  });

  testWidgets('SetSwitchItem flips visual state immediately on tap', (tester) async {
    await tester.pumpWidget(
      const GetMaterialApp(
        home: Scaffold(
          body: SetSwitchItem(
            title: '测试开关',
            setKey: SettingBoxKey.isPureBlackTheme,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}

class _FakeAccountService extends AccountService {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _FakeMainController extends MainController {
  _FakeMainController(this._fakeAccount);
  final AccountService _fakeAccount;

  @override
  AccountService get accountService => _fakeAccount;

  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  void onReady() {}

  @override
  // ignore: must_call_super
  void onClose() {}
}
