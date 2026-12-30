import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/models_new/space/space/card.dart';
import 'package:PiliPlus/models_new/space/space/images.dart';
import 'package:PiliPlus/models_new/space/space/level_info.dart';
import 'package:PiliPlus/models_new/space/space/official_verify.dart';
import 'package:PiliPlus/models_new/space/space/pr_info.dart';
import 'package:PiliPlus/pages/member/widget/user_info_card.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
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
    if (!Hive.isBoxOpen('localCache')) {
      GStorage.localCache = await Hive.openBox('localCache', bytes: Uint8List(0));
    }
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateEnabled = true;
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  setUp(() async {
    await GStorage.setting.clear();
    Pref.uiTranslatePromptRevision = 11;
    Pref.uiTranslateEnabled = true;
    AppDesignConfig.resetForTest();
  });

  test('pinned translations disambiguate 主页, 动态, and 投稿 across core languages', () {
    for (final lang in ['ja', 'ko', 'en', 'zh-Hant']) {
      Pref.uiTranslateLang = lang;
      final home = uiTx('主页');
      final feed = uiTx('动态');
      final uploads = uiTx('投稿');
      expect(feed, isNot(equals(uploads)), reason: 'lang=$lang collision');
      expect(home, isNot(equals(feed)), reason: 'lang=$lang home/feed');
      expect(home, isNot(equals(uploads)), reason: 'lang=$lang home/uploads');
    }
    Pref.uiTranslateLang = 'ja';
    expect(uiTx('主页'), 'ホーム');
    expect(uiTx('动态'), 'フィード');
    expect(uiTx('投稿'), '投稿');
  });

  test('AppLayoutMetrics classifies phone landscape accurately', () {
    expect(AppLayoutMetrics.isPhoneLandscape(const Size(390, 844)), isFalse);
    expect(AppLayoutMetrics.isPhoneLandscape(const Size(844, 390)), isTrue);
    expect(AppLayoutMetrics.isPhoneLandscape(const Size(780, 360)), isTrue);
    expect(AppLayoutMetrics.isPhoneLandscape(const Size(1280, 800)), isFalse);
    expect(AppLayoutMetrics.isPhoneLandscape(const Size(1440, 900)), isFalse);

    expect(AppLayoutMetrics.navBarHeight(const Size(844, 390)), 52.0);
    expect(AppLayoutMetrics.navBarHeight(const Size(390, 844)), 64.0);
    expect(AppLayoutMetrics.navBarHeight(const Size(1280, 800)), 64.0);

    expect(AppLayoutMetrics.bottomFeedPadding(const Size(844, 390)), 76.0);
    expect(AppLayoutMetrics.bottomFeedPadding(const Size(390, 844)), 100.0);
  });

  testWidgets('FloatingNavigationBar renders compact 52px bar without overflow on phone landscape', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(844, 390);
    Pref.uiTranslateEnabled = false;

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
                  label: 'フィード',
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
    final navSize = tester.getSize(find.byType(FloatingNavigationBar));
    expect(navSize.height, lessThanOrEqualTo(56.0));
    expect(find.text('トップページ'), findsOneWidget);
    expect(find.text('フィード'), findsOneWidget);
    expect(find.text('私の'), findsOneWidget);
  });

  testWidgets('FloatingNavigationBar fits tight 720x360 phone landscape without overflow', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(720, 360);
    Pref.uiTranslateEnabled = false;

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          bottomNavigationBar: Center(
            heightFactor: 1,
            child: FloatingNavigationBar(
              selectedIndex: 1,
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
                  label: 'フィード',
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
  });

  testWidgets('UserInfoCard translates officialVerify and prInfo and reacts to revision updates', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(420, 900);

    Pref.uiTranslateEnabled = false;
    Pref.uiTranslateLang = 'ja';
    final service = UiTranslateService.to;

    final verify = OfficialVerify.fromJson({
      'type': 0,
      'desc': 'bilibili 知名UP主',
      'splice_title': 'bilibili UP主认证：知名UP主',
    });
    final pr = SpacePrInfo(
      '纪念内容提示',
      null,
      null,
      null,
      '#333333',
      '#EEEEEE',
      '#CCCCCC',
      '#222222',
    );
    final card = SpaceCard(
      mid: '482213447',
      name: '电光一闪',
      face: '',
      fans: 1000,
      attention: 10,
      levelInfo: LevelInfo(currentLevel: 6, identity: 0),
      officialVerify: verify,
      prInfo: pr,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: UserInfoCard(
              isOwner: false,
              card: card,
              images: SpaceImages(),
              relation: 0,
              onFollow: () {},
              remark: '',
              onEditRemark: () {},
              headerControllerBuilder: PageController.new,
              showLiveMedalWall: () {},
              charges: null,
              chargeCount: null,
              guards: null,
              guardCount: null,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('bilibili UP主认证：知名UP主'), findsOneWidget);
    expect(find.text('纪念内容提示'), findsOneWidget);

    // Verify UserInfoCard's top-level Obx is subscribed to UiTranslateService.to.revision
    final obxFinder = find.descendant(
      of: find.byType(UserInfoCard),
      matching: find.byType(Obx),
    ).first;
    final obxElement = tester.element(obxFinder);
    expect(obxElement.dirty, isFalse);
    service.revision.value++;
    expect(obxElement.dirty, isTrue);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  test('FloatingBubbleMotion.evaluateTopBar mirrors bottom bubble keyframes', () {
    const h = 56.0;
    final start = FloatingBubbleMotion.evaluateTopBar(0.0, fullHeight: h);
    expect(start.dy, 0.0);
    expect(start.scale, 1.0);
    expect(start.contentReveal, 1.0);
    expect(start.slotHeight, h);
    expect(start.shellOpacity, 1.0);
    expect(start.ignorePointer, isFalse);

    final bottomApex = FloatingBubbleMotion.evaluate(
      FloatingBubbleMotion.apexProgress,
      fullWidth: 280,
      fullHeight: 64,
    );
    final topApex = FloatingBubbleMotion.evaluateTopBar(
      FloatingBubbleMotion.apexProgress,
      fullHeight: h,
    );
    expect(bottomApex.dy, lessThan(0));
    expect(topApex.dy, greaterThan(0));
    expect(topApex.contentReveal, 0.0);
    expect(topApex.ignorePointer, isTrue);

    final end = FloatingBubbleMotion.evaluateTopBar(1.0, fullHeight: h);
    expect(end.dy, lessThan(0));
    expect(end.slotHeight, 0.0);
    expect(end.shellOpacity, 0.0);
  });

  testWidgets('FloatingBubbleHideAnimator synchronizes top and bottom progress from shared barOffset', (tester) async {
    final barOffset = RxDouble(0.0);
    double? lastTopProgress;
    double? lastBottomProgress;

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FloatingBubbleHideAnimator(
                barOffset: barOffset,
                topBarHeight: 56.0,
                classicBuilder: (_) => const SizedBox(height: 56),
                builder: (_, progress) {
                  lastTopProgress = progress;
                  final frame = FloatingBubbleMotion.evaluateTopBar(
                    progress,
                    fullHeight: 56.0,
                  );
                  return SizedBox(height: frame.slotHeight);
                },
              ),
              FloatingBubbleHideAnimator(
                barOffset: barOffset,
                topBarHeight: 56.0,
                classicBuilder: (_) => const SizedBox(height: 64),
                builder: (_, progress) {
                  lastBottomProgress = progress;
                  return const SizedBox(height: 64);
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(lastTopProgress, 0.0);
    expect(lastBottomProgress, 0.0);

    barOffset.value = 56.0;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    expect(lastTopProgress, closeTo(lastBottomProgress!, 0.001));
    expect(lastTopProgress, greaterThan(0.0));
    expect(lastTopProgress, lessThan(1.0));

    await tester.pumpAndSettle();
    expect(lastTopProgress, 1.0);
    expect(lastBottomProgress, 1.0);

    barOffset.value = 0.0;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 195));
    expect(lastTopProgress, closeTo(lastBottomProgress!, 0.001));
    await tester.pumpAndSettle();
    expect(lastTopProgress, 0.0);
    expect(lastBottomProgress, 0.0);
  });

  test('phone player orientation scope refcounts and restores browse orientation', () {
    resetPhonePlayerOrientationScopeForTest();
    var lockCalls = 0;
    var restoreCalls = 0;

    // Tablet or horizontalScreen=true does NOT enter phone player scope
    expect(
      enterPhonePlayerOrientationScope(
        horizontalScreen: true,
        isFullScreen: false,
        isAndroidOverride: true,
        isTabletOverride: false,
        onLockPortrait: () => lockCalls++,
      ),
      isFalse,
    );
    expect(
      enterPhonePlayerOrientationScope(
        horizontalScreen: false,
        isFullScreen: false,
        isAndroidOverride: true,
        isTabletOverride: true,
        onLockPortrait: () => lockCalls++,
      ),
      isFalse,
    );
    expect(hasActivePhonePlayerOrientationScope, isFalse);
    expect(lockCalls, 0);

    // Non-tablet Android phone enters scope, locks portrait, and refcounts nested players
    final scope1 = enterPhonePlayerOrientationScope(
      horizontalScreen: false,
      isFullScreen: false,
      isAndroidOverride: true,
      isTabletOverride: false,
      onLockPortrait: () => lockCalls++,
    );
    expect(scope1, isTrue);
    expect(hasActivePhonePlayerOrientationScope, isTrue);
    expect(lockCalls, 1);

    final scope2 = enterPhonePlayerOrientationScope(
      horizontalScreen: false,
      isFullScreen: false,
      isAndroidOverride: true,
      isTabletOverride: false,
      onLockPortrait: () => lockCalls++,
    );
    expect(scope2, isTrue);
    expect(lockCalls, 2);

    // Leaving first nested player keeps portrait scope active until last player exits
    exitPhonePlayerOrientationScope(
      enteredScope: scope2,
      onRestoreBrowse: () => restoreCalls++,
    );
    expect(hasActivePhonePlayerOrientationScope, isTrue);
    expect(restoreCalls, 0);

    // Returning to player while not fullscreen re-locks portrait
    restorePhonePlayerOrientationIfNeeded(
      enteredScope: scope1,
      isFullScreen: true,
      onLockPortrait: () => lockCalls++,
    );
    expect(lockCalls, 2);
    restorePhonePlayerOrientationIfNeeded(
      enteredScope: scope1,
      isFullScreen: false,
      onLockPortrait: () => lockCalls++,
    );
    expect(lockCalls, 3);

    // Leaving last player restores browse orientation
    exitPhonePlayerOrientationScope(
      enteredScope: scope1,
      onRestoreBrowse: () => restoreCalls++,
    );
    expect(hasActivePhonePlayerOrientationScope, isFalse);
    expect(restoreCalls, 1);

    // Double-exit (e.g. didPop followed by dispose) is strictly idempotent
    exitPhonePlayerOrientationScope(
      enteredScope: false,
      onRestoreBrowse: () => restoreCalls++,
    );
    expect(hasActivePhonePlayerOrientationScope, isFalse);
    expect(restoreCalls, 1);
  });

  test('shouldPlPlayerHandleOrientation guards browse pages against PiP portrait lock', () {
    resetPhonePlayerOrientationScopeForTest();

    // On Android phone browse pages (no player scope, not fullscreen), player sensor must NOT override orientation
    expect(
      shouldPlPlayerHandleOrientation(
        horizontalScreen: false,
        isFullScreen: false,
        isAndroidOverride: true,
      ),
      isFalse,
    );

    // When fullscreen is active, player handles orientation
    expect(
      shouldPlPlayerHandleOrientation(
        horizontalScreen: false,
        isFullScreen: true,
        isAndroidOverride: true,
      ),
      isTrue,
    );

    // When horizontalScreen=true (tablet/foldable), player handles orientation
    expect(
      shouldPlPlayerHandleOrientation(
        horizontalScreen: true,
        isFullScreen: false,
        isAndroidOverride: true,
      ),
      isTrue,
    );

    // When a video/live detail page holds the scope, player sensor handles auto-fullscreen
    final entered = enterPhonePlayerOrientationScope(
      horizontalScreen: false,
      isFullScreen: false,
      isAndroidOverride: true,
      isTabletOverride: false,
      onLockPortrait: () {},
    );
    expect(entered, isTrue);
    expect(
      shouldPlPlayerHandleOrientation(
        horizontalScreen: false,
        isFullScreen: false,
        isAndroidOverride: true,
      ),
      isTrue,
    );
    exitPhonePlayerOrientationScope(
      enteredScope: entered,
      onRestoreBrowse: () {},
    );
    expect(
      shouldPlPlayerHandleOrientation(
        horizontalScreen: false,
        isFullScreen: false,
        isAndroidOverride: true,
      ),
      isFalse,
    );
  });
}
