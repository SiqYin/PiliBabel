import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/models/common/font/app_font.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/android_helper.dart';

import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class AboutPage extends StatefulWidget {
  const AboutPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final currentVersion =
      '${BuildConfig.versionName}+${BuildConfig.versionCode}';
  RxString cacheSize = ''.obs;

  late int _pressCount = 0;

  @override
  void initState() {
    super.initState();
    getCacheSize();
  }

  @override
  void dispose() {
    cacheSize.close();
    super.dispose();
  }

  void getCacheSize() {
    CacheManager.loadApplicationCache().then((res) {
      if (mounted) {
        cacheSize.value = CacheManager.formatSize(res);
      }
    });
  }

  void _showDialog() => showExpressiveDialog(
    context: context,
    builder: (context) => AlertDialog(
      constraints: Style.dialogFixedConstraints,
      content: TextField(
        autofocus: true,
        onSubmitted: (value) {
          Get.back();
          if (value.isNotEmpty) {
            PiliScheme.routePushFromUrl(value);
          }
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const style = TextStyle(fontSize: 15);
    final outline = theme.colorScheme.outline;
    final subTitleStyle = TextStyle(fontSize: 13, color: outline);
    final showAppBar = widget.showAppBar;
    final padding = MediaQuery.viewPaddingOf(context);
    final isExpressive = AppDesignConfig.isExpressive;
    final topGlassInset = (showAppBar && isExpressive)
        ? kToolbarHeight + padding.top
        : 0.0;
    return BackdropGroup(
      child: SimpleScaffold(
        extendBodyBehindAppBar: showAppBar && isExpressive,
        appBar: showAppBar ? GlassAppBar(title: Text(uiTx('关于'))) : null,
        body: ListView(
          padding: EdgeInsets.only(
            left: showAppBar ? padding.left : 0,
            right: showAppBar ? padding.right : 0,
            top: topGlassInset,
            bottom: padding.bottom + 100,
          ),
        children: [
          GestureDetector(
            onTap: () {
              if (++_pressCount == 5) {
                _pressCount = 0;
                _showDialog();
              }
            },
            onSecondaryTap: PlatformUtils.isDesktop ? _showDialog : null,
            child: Image.asset(
              width: 150,
              height: 150,
              excludeFromSemantics: true,
              cacheWidth: 150.cacheSize(context),
              Assets.logo,
            ),
          ),
          ListTile(
            title: Text(
              Constants.appName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge!.copyWith(
                height: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Column(
              children: [
                Text(
                  'A third-party Bilibili client with AI-powered translation',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: outline),
                ),
                const SizedBox(height: 6),
                Text(
                  'Babel — tearing down the language barrier, so everyone '
                  'can enjoy bilibili in their own language.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: outline,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About PiliBabel',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                const Text(
                  'PiliBabel is an independent, open-source, third-party '
                  'Bilibili client — a fork of PiliNara, which is itself a '
                  'fork of PiliPlus → PiliPala. It keeps everything those '
                  'clients offer and adds one thing on top: AI interface & '
                  'content translation, so the whole app speaks the language '
                  'you choose.\n\n'
                  'Translation works out of the box on bilibili\'s own free '
                  'model — no API key, no sign-up, nothing to configure.',
                  style: TextStyle(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 10),
                const Text(
                  '• Built-in model first: bilibili\'s own Index-Translate is '
                  'the default and needs no key; switch to your own '
                  'OpenAI-compatible endpoint any time, and it stays fully '
                  'independent of the AI video summary endpoint.\n'
                  '• Translate once: every string is translated exactly once '
                  'and cached locally, so it never re-translates on reopen.\n'
                  '• One list, 151 + 6: bilibili\'s official 151-language '
                  'inventory plus six it does not cover — Traditional '
                  'Chinese, Wu in both scripts, Taiwan Hokkien, Zhuang and '
                  'Tâi-gí — each kept as its own entry, marked as such.\n'
                  '• Deep coverage: UI labels, video titles & UP names, '
                  'comments (hyperlinks preserved and still clickable), '
                  'dynamics, feed, and live danmaku (off by default).',
                  style: TextStyle(fontSize: 13, height: 1.6),
                ),
                const SizedBox(height: 10),
                Text(
                  'Unofficial — not affiliated with, endorsed by, or '
                  'sponsored by bilibili. For learning & testing only; '
                  'please delete it within 24 hours of download. No cracked '
                  'or paywall-bypassing content. Licensed under GPL-3.0.',
                  style: TextStyle(fontSize: 12, height: 1.5, color: outline),
                ),
              ],
            ),
          ),
          ListTile(
            onTap: () => Update.checkUpdate(false),
            onLongPress: () => Utils.copyText(currentVersion),
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => Utils.copyText(currentVersion),
            title: Text(uiTx('当前版本')),
            leading: const Icon(Icons.commit_outlined),
            trailing: Text(
              currentVersion,
              style: subTitleStyle,
            ),
          ),
          ListTile(
            title: Text(
              '''
Build Time: ${DateFormatUtils.format(BuildConfig.buildTime, format: DateFormatUtils.longFormatDs)}
Commit Hash: ${BuildConfig.commitHash}''',
              style: const TextStyle(fontSize: 14),
            ),
            leading: const Icon(Icons.info_outline),
            onTap: () => PageUtils.launchURL(
              '${Constants.sourceCodeUrl}/commit/${BuildConfig.commitHash}',
            ),
            onLongPress: () => Utils.copyText(BuildConfig.commitHash),
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => Utils.copyText(BuildConfig.commitHash),
          ),
          Divider(
            thickness: 1,
            height: 30,
            color: theme.colorScheme.outlineVariant,
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(Constants.sourceCodeUrl),
            leading: const Icon(Icons.code),
            title: const Text('Source Code (PiliBabel)'),
            subtitle: Text(Constants.sourceCodeUrl, style: subTitleStyle),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(Constants.upstreamCodeUrl),
            leading: const Icon(Icons.code),
            title: const Text('Upstream (PiliNara)'),
            subtitle: Text(Constants.upstreamCodeUrl, style: subTitleStyle),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(Constants.originalUpstreamCodeUrl),
            leading: const Icon(Icons.code),
            title: const Text('Original Upstream (PiliPlus)'),
            subtitle: Text(
              Constants.originalUpstreamCodeUrl,
              style: subTitleStyle,
            ),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(AppFont.bundledHomepage),
            leading: const Icon(Icons.text_fields),
            title: Text(
              uiTxP('内置字体：{0}', [AppFont.bundledLabel]),
              style: const TextStyle(fontFamily: AppFont.bundledFamily),
            ),
            subtitle: Text(
              'LXGW WenKai · SIL Open Font License 1.1',
              style: subTitleStyle,
            ),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(AppFont.bundledMongolianHomepage),
            leading: const Icon(Icons.translate),
            title: Text(
              uiTxP('按需字体：{0}', [AppFont.bundledMongolianLabel]),
            ),
            subtitle: Text(
              'Noto Sans Mongolian · SIL Open Font License 1.1',
              style: subTitleStyle,
            ),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(AppFont.bundledShavianHomepage),
            leading: const Icon(Icons.translate),
            title: Text(
              uiTxP('按需字体：{0}', [AppFont.bundledShavianLabel]),
            ),
            subtitle: Text(
              'Noto Sans Shavian · SIL OFL 1.1 · ReadLex MIT · CMUdict BSD · FrequencyWords CC BY-SA 4.0',
              style: subTitleStyle,
            ),
          ),
          if (Platform.isAndroid)
            ListTile(
              onTap: PiliAndroidHelper.openLinkVerifySettings,
              leading: const Icon(MdiIcons.linkBoxOutline),
              title: Text(uiTx('打开受支持的链接')),
              trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
            ),
          ListTile(
            onTap: () =>
                PageUtils.launchURL('${Constants.sourceCodeUrl}/issues'),
            leading: const Icon(Icons.feedback_outlined),
            title: Text(uiTx('问题反馈')),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
          ),
          ListTile(
            onTap: () => Get.toNamed('/logs'),
            onLongPress: LoggerUtils.clearLogs,
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : LoggerUtils.clearLogs,
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(uiTx('错误日志')),
            subtitle: Text(uiTx('长按清除日志'), style: subTitleStyle),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
          ),
          ListTile(
            onTap: () {
              if (cacheSize.value.isNotEmpty) {
                showConfirmDialog(
                  context: context,
                  title: Text(uiTx('提示')),
                  content: Text(uiTx('该操作将清除图片及网络请求缓存数据，确认清除？')),
                  onConfirm: () async {
                    SmartDialog.showLoading(msg: uiTx('正在清除...'));
                    try {
                      await CacheManager.clearLibraryCache();
                      SmartDialog.showToast(uiTx('清除成功'));
                    } catch (err) {
                      SmartDialog.showToast(err.toString());
                    } finally {
                      SmartDialog.dismiss();
                    }
                    getCacheSize();
                  },
                );
              }
            },
            leading: const Icon(Icons.delete_outline),
            title: Text(uiTx('清除缓存')),
            subtitle: Obx(
              () => Text(uiTxP('图片及网络缓存 {0}', [cacheSize.value]),
                style: subTitleStyle,
              ),
            ),
          ),
          ListTile(
            title: Text(uiTx('导入/导出登录信息')),
            leading: const Icon(Icons.import_export_outlined),
            onTap: () => showImportExportDialog<Map<String, dynamic>>(
              context,
              title: uiTx('登录信息'),
              localFileName: () => 'account',
              onExport: () =>
                  Utils.jsonEncoder.convert(Accounts.account.toMap()),
              onImport: Accounts.importJsonAccount,
            ),
          ),
          ListTile(
            title: Text(uiTx('导入/导出设置')),
            dense: false,
            leading: const Icon(Icons.import_export_outlined),
            onTap: () => showImportExportDialog<Map<String, dynamic>>(
              context,
              title: uiTx('设置'),
              localFileName: () => 'setting_${DeviceUtils.platformName}',
              onExport: GStorage.exportAllSettings,
              onImport: GStorage.importAllJsonSettings,
            ),
          ),
          ListTile(
            title: Text(uiTx('重置所有设置')),
            leading: const Icon(Icons.settings_backup_restore_outlined),
            onTap: () => showExpressiveDialog(
              context: context,
              builder: (context) {
                return SimpleDialog(
                  clipBehavior: Clip.hardEdge,
                  title: Text(uiTx('是否重置所有设置？')),
                  children: [
                    DialogOption(
                      onPressed: () async {
                        Get.back();
                        await Future.wait([
                          GStorage.setting.clear(),
                          GStorage.video.clear(),
                        ]);
                        SmartDialog.showToast(uiTx('重置成功'));
                      },
                      child: Text(uiTx('重置可导出的设置'), style: style),
                    ),
                    DialogOption(
                      onPressed: () async {
                        Get.back();
                        await GStorage.clear();
                        SmartDialog.showToast(uiTx('重置成功'));
                      },
                      child: Text(uiTx('重置所有数据（含登录信息）'), style: style),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      ),
    );
  }
}
