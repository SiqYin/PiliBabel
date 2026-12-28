import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/models/user/info.dart';
import 'package:PiliPlus/pages/setting/view.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/markdown_text.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    GStorage.userInfo = await Hive.openBox<UserInfoData>(
      'userInfo',
      bytes: Uint8List(0),
    );
    GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
    GStorage.localCache = await Hive.openBox('localCache', bytes: Uint8List(0));
    GStorage.historyWord = await Hive.openBox(
      'historyWord',
      bytes: Uint8List(0),
    );
    GStorage.video = await Hive.openBox('video', bytes: Uint8List(0));
    GStorage.watchProgress = await Hive.openBox<int>(
      'watchProgress',
      bytes: Uint8List(0),
    );
    GStorage.localHistory = await Hive.openBox<String>(
      'localHistory',
      bytes: Uint8List(0),
    );
    GStorage.reply = null;
    Accounts.account = await Hive.openBox('account', bytes: Uint8List(0));
    if (!Get.isRegistered<AccountService>()) {
      Get.put(AccountService());
    }
    if (!Get.isRegistered<UiTranslateService>()) {
      Get.put(UiTranslateService());
    }
  });

  setUp(AppDesignConfig.resetForTest);

  Widget wrapThemed(Widget child, {required Size size, Key? key}) {
    final scheme = colorThemeTypes[Pref.customColor].color.asColorSchemeSeed(
      Pref.schemeVariant,
      Brightness.light,
    );
    final theme = ThemeUtils.getThemeData(
      colorScheme: scheme,
      isDynamic: false,
    );
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        key: key,
        theme: theme,
        home: Scaffold(body: child),
      ),
    );
  }

  group('Update release filtering & Markdown parsing', () {
    test(
      'skips draft, prerelease=true, and dash-tagged releases on stable channel',
      () {
        final releases = [
          {'tag_name': 'v3.12.0-beta.2', 'draft': true, 'prerelease': true},
          {'tag_name': 'v3.12.0-beta.1', 'draft': false, 'prerelease': false},
          {'tag_name': 'v3.12.0-rc.1', 'draft': false, 'prerelease': true},
          {'tag_name': 'v3.11.4', 'draft': false, 'prerelease': false},
        ];
        expect(Update.isPreReleaseEntry(releases[0]), isTrue);
        expect(Update.isPreReleaseEntry(releases[1]), isTrue);
        expect(Update.isPreReleaseEntry(releases[2]), isTrue);
        expect(Update.isPreReleaseEntry(releases[3]), isFalse);

        final stablePick = Update.selectLatestRelease(
          releases,
          includePreRelease: false,
        );
        expect(stablePick?['tag_name'], 'v3.11.4');

        final betaPick = Update.selectLatestRelease(
          releases,
          includePreRelease: true,
        );
        expect(betaPick?['tag_name'], 'v3.12.0-beta.1');
      },
    );

    test('MarkdownText.toDialogText parses actual release-notes.md cleanly', () {
      final file = File('.github/release-notes.md');
      if (file.existsSync()) {
        final plain = MarkdownText.toDialogText(file.readAsStringSync());
        expect(plain, isNotEmpty);
        expect(plain, contains('3.12.0-beta.2'));
      }
    });
  });

  group('Home search bar Material & BubbleTabBar regression', () {
    testWidgets(
      'pill search bar Material never sets borderRadius and shape together',
      (tester) async {
        final tabController = TabController(length: 3, vsync: tester);
        addTearDown(tabController.dispose);

        for (final style in AppUiStyle.values) {
          AppDesignConfig.resetForTest(style: style);
          final isExpressive = AppDesignConfig.isExpressive;
          const borderRadius = AppShapes.pillBorderRadius;
          await tester.pumpWidget(
            wrapThemed(
              Column(
                children: [
                  SizedBox(
                    height: isExpressive ? 42 : 44,
                    child: Material(
                      borderRadius: isExpressive ? null : borderRadius,
                      shape: isExpressive
                          ? const RoundedRectangleBorder(
                              borderRadius: borderRadius,
                            )
                          : null,
                      child: const Center(child: Text('Search')),
                    ),
                  ),
                  BubbleTabBar(
                    controller: tabController,
                    tabs: const [
                      Tab(text: 'A'),
                      Tab(text: 'B'),
                      Tab(text: 'C'),
                    ],
                  ),
                  const BubbleSurfaceCard(child: Text('Card')),
                ],
              ),
              size: const Size(390, 844),
              key: ValueKey('search-bar-$style'),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('FloatingNavigationBar & SettingPage smoke', () {
    testWidgets('FloatingNavigationBar renders cleanly in all modes', (
      tester,
    ) async {
      for (final cfg in [
        (AppUiStyle.pilibabel, AppMotionLevel.full),
        (AppUiStyle.pilibabel, AppMotionLevel.reduced),
        (AppUiStyle.pilibabel, AppMotionLevel.off),
        (AppUiStyle.piliplus, AppMotionLevel.full),
      ]) {
        AppDesignConfig.resetForTest(style: cfg.$1, motionLevel: cfg.$2);
        await tester.pumpWidget(
          wrapThemed(
            FloatingNavigationBar(
              selectedIndex: 0,
              destinations: const [
                FloatingNavigationDestination(
                  icon: Icon(Icons.home),
                  label: '首页',
                ),
                FloatingNavigationDestination(
                  icon: Icon(Icons.person),
                  label: '我的',
                ),
              ],
            ),
            size: const Size(390, 844),
            key: ValueKey('fnav-$cfg'),
          ),
        );
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: 'FloatingNav failed for $cfg',
        );
      }
    });

    testWidgets('SettingPage renders cleanly in portrait & landscape', (
      tester,
    ) async {
      for (final size in [const Size(390, 844), const Size(1280, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final style in AppUiStyle.values) {
          AppDesignConfig.resetForTest(style: style);
          await tester.pumpWidget(
            wrapThemed(
              const SettingPage(),
              size: size,
              key: ValueKey('setting-$size-$style'),
            ),
          );
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: 'SettingPage failed for $size $style',
          );
        }
      }
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
