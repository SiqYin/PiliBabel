import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/pages/setting/pages/color_select.dart';
import 'package:PiliPlus/pages/setting/pages/font_setting.dart';
import 'package:PiliPlus/pages/setting/pages/layout_motion_setting.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/login.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/about/view.dart';
import 'package:PiliPlus/pages/login/controller.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/pages/setting/ui_translate/view.dart';
import 'package:PiliPlus/pages/setting/widgets/multi_select_dialog.dart';
import 'package:PiliPlus/pages/webdav/view.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/prewarm_strings.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/extension/size_ext.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class _SettingsModel {
  final SettingType type;
  final String? subtitle;
  final Icon icon;

  const _SettingsModel({
    required this.type,
    this.subtitle,
    required this.icon,
  });
}

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  late SettingType _type = SettingType.privacySetting;

@override
void initState() {
  super.initState();
  // 设置是枢纽页：从这里能进二十多个子页，各子页里的确认框、清除缓存弹窗等
  // 都是「点开才渲染」。在这里先预热通用文案，用户继续往下点时译文已就绪。
  PrewarmStrings.warmSetting();
}
  final RxBool _noAccount = Accounts.account.isEmpty.obs;
  late bool _isPortrait;
  late ThemeData theme;

  /// 这里**只存原文**，不要在这里调 `uiTx()`。
  ///
  /// 这是 `static final`，初始化只发生一次；一旦在这里求值，译文就被冻进
  /// 这个列表里了——渲染处（下面那些 `Obx`）再 `uiTx()` 时输入已经是译文，
  /// 于是关闭 AI 翻译后**永远回不到原文**。译文统一留给渲染时那层 `Obx`
  /// 去取，那里会跟着 `revision` 刷新，开关翻译都能立刻跟上。
  static final List<_SettingsModel> _items = [
    const _SettingsModel(
      type: SettingType.privacySetting,
      subtitle: '黑名单',
      icon: Icon(Icons.privacy_tip_outlined),
    ),
    const _SettingsModel(
      type: SettingType.recommendSetting,
      subtitle: '推荐来源（web/app）、刷新保留内容、过滤器',
      icon: Icon(Icons.explore_outlined),
    ),
    const _SettingsModel(
      type: SettingType.dynamicsSetting,
      subtitle: '关键词过滤、屏蔽用户、带货动态屏蔽',
      icon: Icon(Icons.dynamic_feed_outlined),
    ),
    const _SettingsModel(
      type: SettingType.aiTranslateSetting,
      subtitle: '翻译引擎、应用语言与界面翻译',
      icon: Icon(Icons.auto_awesome),
    ),
    const _SettingsModel(
      type: SettingType.themeSetting,
      subtitle: '主题模式、动态取色、高对比度深色、调色板与配色风格',
      icon: Icon(Icons.palette_outlined),
    ),
    const _SettingsModel(
      type: SettingType.layoutMotionSetting,
      subtitle: 'PiliBabel 气泡风格 / PiliPlus 原风格、动效级别与悬浮底栏',
      icon: Icon(Icons.dashboard_customize_outlined),
    ),
    const _SettingsModel(
      type: SettingType.fontSetting,
      subtitle: '内置霞鹜文楷、系统字体与自定义字体，字重与字号',
      icon: Icon(Icons.text_fields),
    ),
    const _SettingsModel(
      type: SettingType.videoSetting,
      subtitle: '画质、音质、解码、缓冲、音频输出等',
      icon: Icon(Icons.video_settings_outlined),
    ),
    const _SettingsModel(
      type: SettingType.playSetting,
      subtitle: '双击/长按、全屏、后台播放、弹幕、字幕、底部进度条等',
      icon: Icon(Icons.touch_app_outlined),
    ),
    const _SettingsModel(
      type: SettingType.styleSetting,
      subtitle: '横屏适配（手机/平板）、侧栏、列宽、首页、动态红点、主题、字号、图片、HDR与动态照片识别、帧率等',
      icon: Icon(Icons.style_outlined),
    ),
    const _SettingsModel(
      type: SettingType.extraSetting,
      subtitle: '震动、搜索、收藏、ai视频总结、评论、代理、更新检查等',
      icon: Icon(Icons.extension_outlined),
    ),
    const _SettingsModel(
      type: SettingType.webdavSetting,
      icon: Icon(MdiIcons.databaseCogOutline),
    ),
    const _SettingsModel(
      type: SettingType.about,
      icon: Icon(Icons.info_outline),
    ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    theme = Theme.of(context);
    _isPortrait = MediaQuery.sizeOf(context).isPortrait;
  }

  @override
  Widget build(BuildContext context) {
    final isExpressive = AppDesignConfig.isExpressive;
    final topInset = isExpressive
        ? kToolbarHeight + MediaQuery.viewPaddingOf(context).top
        : 0.0;
    return BackdropGroup(
      child: SimpleScaffold(
        extendBodyBehindAppBar: isExpressive,
        appBar: GlassAppBar(
          title: _isPortrait
              ? Text(uiTx('设置'))
              : Obx(() => Text(uiTx(_type.title))),
        ),
        body: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: ViewSafeArea(
            top: !isExpressive,
            child: _isPortrait
            ? _buildList(theme)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: _buildList(theme),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  ),
                  Expanded(
                    flex: 6,
                    child: Obx(() {
                      final detailWidget = switch (_type) {
                        .privacySetting ||
                        .recommendSetting ||
                        .dynamicsSetting ||
                        .videoSetting ||
                        .playSetting ||
                        .styleSetting ||
                        .extraSetting => CommonSetting(
                          settingType: _type,
                          showAppBar: false,
                        ),
                        .aiTranslateSetting => const UiTranslateSettingPage(
                          showAppBar: false,
                        ),
                        .themeSetting => const ColorSelectPage(
                          showAppBar: false,
                        ),
                        .layoutMotionSetting => const LayoutMotionSettingPage(
                          showAppBar: false,
                        ),
                        .fontSetting => const FontSettingPage(
                          showAppBar: false,
                        ),
                        .webdavSetting => const WebDavSettingPage(
                          showAppBar: false,
                        ),
                        .about => const AboutPage(showAppBar: false),
                      };
                      final animate =
                          AppDesignConfig.isExpressive &&
                          AppDesignConfig.effectiveMotion(context) !=
                              AppMotionLevel.off;
                      if (!animate) {
                        return detailWidget;
                      }
                      return AnimatedSwitcher(
                        duration: AppMotion.duration(AppMotion.short, context),
                        switchInCurve: AppMotion.curve(
                          AppMotion.emphasized,
                          context,
                        ),
                        switchOutCurve: AppMotion.curve(
                          AppMotion.soft,
                          context,
                        ),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.02),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: KeyedSubtree(
                          key: ValueKey(_type),
                          child: detailWidget,
                        ),
                      );
                    }),
                  ),
                ],
              ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _noAccount.close();
    super.dispose();
  }

  void _toPage(SettingType type) {
    if (_isPortrait) {
      Get.to(
        () => switch (type) {
          .privacySetting ||
          .recommendSetting ||
          .dynamicsSetting ||
          .videoSetting ||
          .playSetting ||
          .styleSetting ||
          .extraSetting => CommonSetting(settingType: type),
          .aiTranslateSetting => const UiTranslateSettingPage(),
          .themeSetting => const ColorSelectPage(),
          .layoutMotionSetting => const LayoutMotionSettingPage(),
          .fontSetting => const FontSettingPage(),
          .webdavSetting => const WebDavSettingPage(),
          .about => const AboutPage(),
        },
      );
    } else {
      _type = type;
      setState(() {});
    }
  }

  Color? _getTileColor(ThemeData theme, SettingType type) {
    if (_isPortrait) {
      return null;
    } else {
      return type == _type ? theme.colorScheme.onInverseSurface : null;
    }
  }

  Widget _buildList(ThemeData theme) {
    final padding = MediaQuery.viewPaddingOf(context);
    TextStyle titleStyle = theme.textTheme.titleMedium!;
    TextStyle subTitleStyle = theme.textTheme.labelMedium!.copyWith(
      color: theme.colorScheme.outline,
    );

    Widget buildItemTile(_SettingsModel item, {required bool useTileColor}) {
      return ListTile(
        tileColor: useTileColor ? _getTileColor(theme, item.type) : null,
        onTap: () => _toPage(item.type),
        leading: item.icon,
        title: Obx(
          () => Text(uiTx(item.type.title), style: titleStyle),
        ),
        subtitle: item.subtitle == null
            ? null
            : Obx(
                () => Text(uiTx(item.subtitle!), style: subTitleStyle),
              ),
      );
    }

    return Obx(() {
      final isExpressive = AppDesignConfig.isExpressive;
      final noAccount = _noAccount.value;
      if (!isExpressive) {
        return ListView(
          padding: EdgeInsets.only(bottom: padding.bottom + 100),
          children: [
            _buildSearchItem(theme),
            ..._items
                .take(_items.length - 1)
                .map((item) => buildItemTile(item, useTileColor: true)),
            ListTile(
              onTap: () => LoginPageController.switchAccountDialog(context),
              leading: const Icon(Icons.switch_account_outlined),
              title: Text(uiTx('切换账号'), style: titleStyle),
            ),
            if (!noAccount)
              ListTile(
                leading: const Icon(Icons.logout_outlined),
                onTap: () => _logoutDialog(context),
                title: Text(uiTx('退出登录'), style: titleStyle),
              ),
            buildItemTile(_items.last, useTileColor: true),
          ],
        );
      }

      List<Widget> buildGroup(List<(SettingType?, Widget)> entries) {
        final count = entries.length;
        return [
          for (var i = 0; i < count; i++)
            BubbleCardItem(
              index: i,
              count: count,
              color: (!_isPortrait && entries[i].$1 == _type)
                  ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.72)
                  : null,
              child: entries[i].$2,
            ),
        ];
      }

      final group1 = _items
          .sublist(0, 3)
          .map((e) => (e.type, buildItemTile(e, useTileColor: false)))
          .toList();
      final group2 = _items
          .sublist(3, 7)
          .map((e) => (e.type, buildItemTile(e, useTileColor: false)))
          .toList();
      final group3 = _items
          .sublist(7, 11)
          .map((e) => (e.type, buildItemTile(e, useTileColor: false)))
          .toList();
      final group4 = <(SettingType?, Widget)>[
        (_items[11].type, buildItemTile(_items[11], useTileColor: false)),
        (
          null,
          ListTile(
            onTap: () => LoginPageController.switchAccountDialog(context),
            leading: const Icon(Icons.switch_account_outlined),
            title: Text(uiTx('切换账号'), style: titleStyle),
          ),
        ),
        if (!noAccount)
          (
            null,
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              onTap: () => _logoutDialog(context),
              title: Text(uiTx('退出登录'), style: titleStyle),
            ),
          ),
        (_items.last.type, buildItemTile(_items.last, useTileColor: false)),
      ];

      return ListView(
        padding: EdgeInsets.only(bottom: padding.bottom + 100),
        children: [
          _buildSearchItem(theme),
          ...buildGroup(group1),
          const SizedBox(height: 6),
          ...buildGroup(group2),
          const SizedBox(height: 6),
          ...buildGroup(group3),
          const SizedBox(height: 6),
          ...buildGroup(group4),
        ],
      );
    });
  }

  Future<void> _removeAccounts(Set<LoginAccount> accounts) async {
    await Accounts.deleteAll(accounts);
    if (mounted) _noAccount.value = Accounts.account.isEmpty;
  }

  static Future<LoginAccount?> _logoutWrapper(LoginAccount account) async {
    try {
      final res = await LoginHttp.logout(account);
      return res.isSuccess ? account : null;
    } catch (e, s) {
      Utils.reportError(e, s);
      return null;
    }
  }

  Future<void> _logoutDialog(BuildContext context) async {
    final result = await showExpressiveDialog<Set<LoginAccount>>(
      context: context,
      builder: (context) => MultiSelectDialog<LoginAccount>(
        title: uiTx('选择要登出的账号uid'),
        initValues: const Iterable.empty(),
        values: {
          for (final i in Accounts.account.values) i: i.mid.toString(),
        },
      ),
    );
    if (!context.mounted || result == null || result.isEmpty) return;

    showExpressiveDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(uiTx('提示')),
          content: Text(uiTxP('确认要退出以下账号登录吗\n\n{0}', [result.map((i) => i.mid).join('\n')]),
          ),
          actions: [
            TextButton(
              onPressed: Get.back,
              child: Text(uiTx('点错了'),
                style: TextStyle(color: theme.colorScheme.outline),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                _removeAccounts(result);
              },
              child: Text(uiTx('仅登出'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            TextButton(
              onPressed: () async {
                SmartDialog.showLoading();
                final res = await Future.wait(result.map(_logoutWrapper));
                SmartDialog.dismiss();
                final logoutAccounts = res.nonNulls.toSet();
                if (logoutAccounts.isEmpty) {
                  SmartDialog.showToast(uiTx('所选账号均退出登录失败'));
                } else {
                  Get.back();
                  _removeAccounts(logoutAccounts);
                  if (logoutAccounts.length != result.length) {
                    result.removeWhere(logoutAccounts.contains);
                    SmartDialog.showToast(
                      uiTxP('账号 {0} 退出登录失败', [
                        result.map((i) => i.mid).join(","),
                      ]),
                    );
                  }
                }
              },
              child: Text(uiTx('确认')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchItem(ThemeData theme) => Padding(
    padding: const EdgeInsets.only(
      left: 16,
      right: 16,
      bottom: 8,
    ),
    child: PressableScale(
      pressedScale: 0.97,
      enableHoverLift: false,
      child: Material(
        color: theme.colorScheme.onInverseSurface,
        borderRadius: const BorderRadius.all(Radius.circular(50)),
        child: InkWell(
          onTap: () => Get.toNamed('/settingsSearch'),
          borderRadius: const BorderRadius.all(Radius.circular(50)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    size: 18,
                    applyTextScaling: true,
                    Icons.search,
                  ),
                  Text(
                    uiTx(' 搜索'),
                    style: const TextStyle(height: 1),
                    strutStyle: const StrutStyle(height: 1, leading: 0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
