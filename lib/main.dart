import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/common/widgets/back_detector.dart';
import 'package:PiliPlus/common/widgets/custom_toast.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/common/widgets/scale_app.dart';
import 'package:PiliPlus/common/widgets/scroll_behavior.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/models/common/theme/theme_color_type.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/plugin/pl_player/utils/fullscreen.dart';
import 'package:PiliPlus/router/app_pages.dart';
import 'package:PiliPlus/services/account_service.dart';
import 'package:PiliPlus/services/download/download_collection_service.dart';
import 'package:PiliPlus/services/download/download_service.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/services/service_locator.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/theme_color_rotation_service.dart';
import 'package:PiliPlus/services/ui_translate/glossary_update_service.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/calc_window_position.dart';
import 'package:PiliPlus/utils/cdn_region.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/dns_proxy.dart';
import 'package:PiliPlus/utils/dns_resolver.dart';
import 'package:PiliPlus/utils/extension/core_palettes_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/font_utils.dart';
import 'package:PiliPlus/utils/json_file_handler.dart';
import 'package:PiliPlus/utils/max_screen_size.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/request_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:audio_service_mpris/audio_service_mpris.dart';
import 'package:catcher_2/catcher_2.dart';
import 'package:collection/collection.dart';
import 'package:dynamic_color/dynamic_color.dart' show DynamicColorPlugin;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:screen_brightness_platform_interface/screen_brightness_platform_interface.dart';
import 'package:window_manager/window_manager.dart' hide calcWindowPosition;
import 'package:PiliPlus/services/download/audio_cache_service.dart';
import 'package:PiliPlus/services/download/local_download_service.dart';
import 'package:PiliPlus/services/download/official_cache_migration/official_cache_bridge.dart';

WebViewEnvironment? webViewEnvironment;
Future<WebViewEnvironment?>? _webViewEnvFuture;

/// 延遲初始化 Windows Edge WebView2 環境，避免在冷啟動 `runApp()` 前阻塞主視窗顯示
/// （約 0.5–2 秒）。僅在真正打開 WebView 或背景預熱時執行一次。
Future<WebViewEnvironment?> ensureWebViewEnvironment() {
  if (!Platform.isWindows) return Future.value(null);
  if (webViewEnvironment != null) return Future.value(webViewEnvironment);
  return _webViewEnvFuture ??= () async {
    try {
      if (await WebViewEnvironment.getAvailableVersion() != null) {
        webViewEnvironment = await WebViewEnvironment.create(
          settings: WebViewEnvironmentSettings(
            userDataFolder: path.join(appSupportDirPath, 'flutter_inappwebview'),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('WebViewEnvironment init error: $e');
    }
    return webViewEnvironment;
  }();
}

EdgeInsets? tmpPadding;

Future<void> _initDownPath() async {
  if (PlatformUtils.isDesktop) {
    final customDownPath = Pref.downloadPath;
    if (customDownPath != null && customDownPath.isNotEmpty) {
      try {
        final dir = Directory(customDownPath);
        if (!dir.existsSync()) {
          await dir.create(recursive: true);
        }
        downloadPath = customDownPath;
      } catch (e) {
        downloadPath = defDownloadPath;
        await GStorage.setting.delete(SettingBoxKey.downloadPath);
        if (kDebugMode) {
          debugPrint('download path error: $e');
        }
      }
    } else {
      downloadPath = defDownloadPath;
    }
  } else if (Platform.isAndroid) {
    final externalStorageDirPath = (await getExternalStorageDirectory())?.path;
    downloadPath = externalStorageDirPath != null
        ? path.join(externalStorageDirPath, PathUtils.downloadDir)
        : defDownloadPath;
  } else {
    downloadPath = defDownloadPath;
  }
}

Future<void> _initTmpPath() async {
  tmpDirPath = (await getTemporaryDirectory()).path;
}

/// 便携版标记文件名。打便携包时在 exe 同目录放一个同名的空文件，应用启动即
/// 判定为便携模式，把全部数据（hive 配置 / 图片缓存 / WebView 数据 / 默认下载
/// 目录）都落到 exe 同目录下的 [_portableDataDirName] 里，实现「解压即用、拷走
/// 带走」。便携包与安装包是同一份 exe，只能靠这个标记文件区分，安装版不含它。
const _portableMarkerName = 'portable';

/// 便携模式下的数据目录名（位于 exe 同目录）。
const _portableDataDirName = 'PiliBabelData';

Future<void> _initAppPath() async {
  // 便携模式优先：exe 同目录存在标记文件时，数据目录改用 exe 旁的 data 文件夹，
  // 不再写入 %APPDATA%\com.example\PiliBabel。仅 Windows 启用（对应便携 zip）。
  if (Platform.isWindows) {
    try {
      final exeDir = path.dirname(Platform.resolvedExecutable);
      if (File(path.join(exeDir, _portableMarkerName)).existsSync()) {
        final dataDir = Directory(path.join(exeDir, _portableDataDirName));
        if (!dataDir.existsSync()) {
          dataDir.createSync(recursive: true);
        }
        appSupportDirPath = dataDir.path;
        return;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('portable detection error: $e');
    }
  }
  appSupportDirPath = (await getApplicationSupportDirectory()).path;
}

void main() async {
  ScaledWidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await _initAppPath();
  try {
    await GStorage.init();
  } catch (e) {
    await Utils.copyText(e.toString());
    if (kDebugMode) debugPrint('GStorage init error: $e');
    exit(0);
  }
  // 调色板删过重复色，下标表变了：先把老用户存的下标迁移到新表，
  // 否则他们的主题色会静默变成另一个颜色（详见 migrateColorPalette 注释）。
  migrateColorPalette();
  ThemeColorRotationService.instance
    ..initOnColdStart()
    ..attachLifecycleObserver();
  AppDesignConfig.initFromPref();
  await DevicePerfDetector.runFirstInstallCheckIfNeeded();
  ScaledWidgetsFlutterBinding.instance.scaleFactor = Pref.uiScale;

  // Flutter 的 build / layout 异常此前没有任何记录：release 版只会把出错的那块
  // 子树画成一块灰（`RenderErrorBox`，背景 0xF0C0C0C0）。用户看到「凭空多出一块
  // 灰」，我们手里却一条线索都没有 —— 信息流卡片上那种灰块就是这么来的。
  // 这里统一接到项目自己的 logger：开了「日志」开关就会进 Catcher2 与设置里的日志页。
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logger.e(
      'FlutterError: ${details.exception}',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  // 不再画那块灰色板砖：release 下渲染成空，让那一格自然缺失，好过糊一大块灰
  // 把整张卡片弄脏。异常本身已由上面的 onError 记录下来，排查不依赖这个占位。
  // debug 保留默认红框 —— 开发时正需要看见堆栈。
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const SizedBox.shrink();
  }
  await Future.wait([
    _initDownPath(),
    _initTmpPath(),
    CacheManager.ensureInitialized(),
    FontUtils.init(),
  ]);
  Get
    ..lazyPut(AccountService.new)
    ..lazyPut(DownloadService.new)
        ..lazyPut(AudioCacheService.new)
        ..lazyPut(LocalDownloadService.new)
    ..put(DownloadCollectionService())
    ..put(UiTranslateService())
    ..put(GlossaryUpdateService());
  HttpOverrides.global = _CustomHttpOverrides();

  if (PlatformUtils.isMobile) {
    if (Platform.isAndroid) MaxScreenSize.init();
    await Future.wait([
      ?defaultBrowseOrientationMode(),
      setupServiceLocator(),
    ]);
  } else if (Platform.isWindows) {
    // 不再在 runApp() 前同步等待 Edge WebView2 建立，改為首幀後背景懶載入。
    await setupServiceLocator();
  } else if (Platform.isMacOS) {
    await setupServiceLocator();
  } else if (Platform.isLinux) {
    AudioServiceMpris.init(
      identity: Constants.appName,
      canControl: true,
      canPlay: true,
      canPause: true,
      canGoNext: true,
      canGoPrevious: true,
    );
    await setupServiceLocator();
  }

  // 自解析层（对标官方 HTTPDNS）：官方把解析收在自研网络引擎与自家 HTTPDNS 里，
  // Flutter 侧没有 DNS 钩子，所以用本机解析代理拿到同等控制力——先起来再建连接池，
  // 池子里才会把 HTTP/2 通道也指向它。起不来就不设代理，退回系统解析，不影响请求。
  await DnsProxy.instance.start();
  DnsResolver.warm(const [
    'api.bilibili.com',
    'app.bilibili.com',
    'grpc.biliapi.net',
  ]);

  Request();
  Request.setCookie();
  RequestUtils.syncHistoryStatus();

  // 线路地区识别：按本机 IP 判断该优先走大陆镜像还是海外节点，直接决定点播
  // 取流会不会被对境外限速的大陆镜像饿死（表现为画面卡住而声音照常）。
  // 首次启动识别一次、7 天后自动重识；不阻塞启动，失败静默退回默认策略。
  unawaited(CdnRegionResolver.ensureDetected());

  // 连接预热：提前对 api / app 两个主域名建连（DNS+TCP+TLS，HTTP/2 下后续
  // 请求直接复用），省掉首屏每路请求的握手往返。不阻塞启动，失败静默。
  unawaited(Request.prewarm());

  SmartDialog.config.toast = SmartConfigToast(displayType: .onlyRefresh);

  // ESC 全平台注册：平板/手机外接键盘也可用（PageRoute 默认不消费 escape）
  FocusManager.instance.addEarlyKeyEventHandler(onAppKeyEvent);

  if (PlatformUtils.isMobile) {
    SystemChrome.setEnabledSystemUIMode(.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        statusBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
    );
    if (Platform.isAndroid) {
      unawaited(OfficialCacheBridge.autoRequestShizukuOnStartup());
      FlutterDisplayMode.supported.then((mode) {
        final String? storageDisplay = GStorage.setting.get(
          SettingBoxKey.displayMode,
        );
        DisplayMode? displayMode;
        if (storageDisplay != null) {
          displayMode = mode.firstWhereOrNull(
            (e) => e.toString() == storageDisplay,
          );
        }
        FlutterDisplayMode.setPreferredMode(displayMode ?? DisplayMode.auto);
      });
    } else {
      ScreenBrightnessPlatform.instance.setAutoReset(false);
    }
  } else if (PlatformUtils.isDesktop) {
    await windowManager.ensureInitialized();

    final windowOptions = WindowOptions(
      // Linux 的 workArea 不含顶栏、窗口间隙与标题栏，固定 400×720 最小尺寸
      // 可能把窗口顶出屏幕（Wayland 平铺合成器尤其明显）。其余平台维持原行为。
      minimumSize: Platform.isLinux ? null : const Size(400, 720),
      skipTaskbar: false,
      titleBarStyle: Pref.showWindowTitleBar
          ? TitleBarStyle.normal
          : TitleBarStyle.hidden,
      title: Constants.appName,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      final windowSize = Pref.windowSize;
      final (:bounds, :shouldMaximize) = await calcWindowBounds(windowSize);
      await windowManager.setBounds(bounds);
      if (Platform.isLinux && await windowManager.isFullScreen()) {
        await windowManager.setFullScreen(false);
      }
      if (Pref.isWindowMaximized || (Platform.isLinux && shouldMaximize)) {
        await windowManager.maximize();
      }
      await windowManager.show();
      await windowManager.focus();
    });
  }

  if (Pref.dynamicColor) {
    await MyApp.initPlatformState();
  }

  if (Pref.enableLog) {
    // 异常捕获 logo记录
    final customParameters = {
      'Build Time': DateFormatUtils.format(
        BuildConfig.buildTime,
        format: DateFormatUtils.longFormatDs,
      ),
      'Commit Hash': BuildConfig.commitHash,
      'MPV Api Version':
          '${NativePlayer.apiVersion >> 16}.${NativePlayer.apiVersion & 0xFFFF}',
    };
    final fileHandler = await JsonFileHandler.init();

    Catcher2(
      [?fileHandler, const ConsoleHandler()],
      const MyApp(),
      logger: logger,
      customParameters: customParameters,
    );
  } else {
    runApp(const MyApp());
  }

  if (Platform.isWindows) {
    // 首幀渲染啟動後於背景預熱 WebView2，既不阻塞視窗顯示也縮短首次打開網頁的等待。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(ensureWebViewEnvironment());
    });
  }
}

const double kDesktopFramelessDragBarHeight = 24.0;

MediaQueryData applyDesktopFramelessTopInset(
  MediaQueryData data, {
  double dragBarHeight = kDesktopFramelessDragBarHeight,
}) {
  final topPad = math.max(data.padding.top, dragBarHeight);
  final topViewPad = math.max(data.viewPadding.top, dragBarHeight);
  if (topPad == data.padding.top && topViewPad == data.viewPadding.top) {
    return data;
  }
  return data.copyWith(
    padding: data.padding.copyWith(top: topPad),
    viewPadding: data.viewPadding.copyWith(top: topViewPad),
  );
}

KeyEventResult onAppKeyEvent(KeyEvent event) {
  if (event is KeyDownEvent) {
    if (event.logicalKey == .escape) {
      onAppBack();
      return .handled;
    }
    if (PlatformUtils.isDesktop &&
        event.logicalKey == LogicalKeyboardKey.keyK) {
      final keyboard = HardwareKeyboard.instance;
      final primaryPressed = Platform.isMacOS
          ? keyboard.isMetaPressed
          : keyboard.isControlPressed;
      if (primaryPressed && !keyboard.isAltPressed && !keyboard.isShiftPressed) {
        if (!PlPlayerController.anyFullScreen.value &&
            !SmartDialog.checkExist() &&
            Get.currentRoute != '/search') {
          Get.toNamed('/search');
          return .handled;
        }
      }
    }
  }
  return .ignored;
}

void onAppBack() {
  if (SmartDialog.checkExist()) {
    SmartDialog.dismiss();
    return;
  }
  Get.key.currentState?.maybePop();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static ColorScheme? _light, _dark;

  /// 动态取色得到的亮/暗配色；未成功取色时为 null。
  ///
  /// 暴露给主题设置页做预览用：预览必须和实际生效的配色同源，
  /// 否则开启动态取色后预览会与真实界面不符。
  static (ColorScheme?, ColorScheme?) get dynamicColorSchemes =>
      (_light, _dark);

  static (ThemeData, ThemeData) getAllTheme() {
    final dynamicColor =
        _light != null &&
        _dark != null &&
        Pref.dynamicColor &&
        !Pref.autoColorRotation;
    late final brandColor = ThemeColorRotationService.instance
        .effectiveSeedColor();
    late final variant = Pref.schemeVariant;
    return (
      ThemeUtils.lightTheme = ThemeUtils.getThemeData(
        colorScheme: dynamicColor
            ? _light!
            : brandColor.asColorSchemeSeed(variant, .light),
        isDynamic: dynamicColor,
      ),
      ThemeUtils.darkTheme = ThemeUtils.getThemeData(
        isDark: true,
        colorScheme: dynamicColor
            ? _dark!
            : brandColor.asColorSchemeSeed(variant, .dark),
        isDynamic: dynamicColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (light, dark) = getAllTheme();
    return GetMaterialApp(
      title: Constants.appName,
      theme: light,
      darkTheme: dark,
      themeMode: ThemeUtils.themeMode = Pref.themeMode,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      locale: const Locale("zh", "CN"),
      fallbackLocale: const Locale("zh", "CN"),
      supportedLocales: const [Locale("zh", "CN"), Locale("en", "US")],
      initialRoute: '/',
      getPages: Routes.getPages,
      defaultTransition: Pref.pageTransition,
      builder: FlutterSmartDialog.init(
        toastBuilder: CustomToast.new,
        loadingBuilder: LoadingWidget.new,
        notifyStyle: const FlutterSmartNotifyStyle(
          warningBuilder: NotifyWarning.new,
        ),
        builder: _builder,
      ),
      navigatorObservers: [
        routeObserver,
        FlutterSmartDialog.observer,
      ],
      scrollBehavior: PlatformUtils.isDesktop
          ? const CustomScrollBehavior()
          : null,
    );
  }

  // 修复后的 Builder 方法
  static Widget _builder(BuildContext context, Widget? child) {
    final uiScale = Pref.uiScale;
    var mediaQuery = MediaQuery.of(context);
    final textScaler = TextScaler.linear(Pref.defaultTextScale);

    // 修复 HyperOS 小窗/自由窗口模式下 MediaQuery 异常上报接近整个窗口
    // 高度的安全区 padding，导致内容被顶出屏幕只剩底栏的问题。
    // 参考: https://github.com/flutter/flutter/issues/161086
    if (Platform.isAndroid) {
      final sizeHeight = mediaQuery.size.height;
      final viewPadding = mediaQuery.viewPadding;
      final topAbnormal = viewPadding.top > sizeHeight * 0.4;
      final bottomAbnormal = viewPadding.bottom > sizeHeight * 0.4;
      if (topAbnormal || bottomAbnormal) {
        mediaQuery = mediaQuery.copyWith(
          padding: mediaQuery.padding.copyWith(
            top: topAbnormal ? 0 : mediaQuery.padding.top,
            bottom: bottomAbnormal ? 0 : mediaQuery.padding.bottom,
          ),
          viewPadding: viewPadding.copyWith(
            top: topAbnormal ? 0 : viewPadding.top,
            bottom: bottomAbnormal ? 0 : viewPadding.bottom,
          ),
        );
      }
    }
    // -----------------------------------------------------------------------

    if (uiScale != 1.0) {
      child = MediaQuery(
        data: mediaQuery.copyWith(
          textScaler: textScaler,
          size: mediaQuery.size / uiScale,
          padding: tmpPadding ?? mediaQuery.padding / uiScale,
          viewInsets: mediaQuery.viewInsets / uiScale,
          viewPadding: tmpPadding ?? mediaQuery.viewPadding / uiScale,
          devicePixelRatio: mediaQuery.devicePixelRatio * uiScale,
        ),
        child: child!,
      );
    } else {
      child = MediaQuery(
        data: mediaQuery.copyWith(
          textScaler: textScaler,
          padding: tmpPadding ?? mediaQuery.padding,
          viewPadding: tmpPadding ?? mediaQuery.viewPadding,
        ),
        child: child!,
      );
    }
    // RTL 镜像（3.7.9）：界面语言为从右向左书写（阿拉伯语/希伯来语/维吾尔语
    // 及各 arab/hebr 文字变体）时，整层切到 RTL——Flutter 会自动镜像导航、
    // 列表、对齐与 padding；图片、视频等实际内容不参与镜像。播放器内部
    // （时间轴/手势）单独强制 LTR，见 pl_player 的 view。
    //
    // 切换翻转动画（3.8.2 单树两阶段）：镜像↔非镜像切换时整层绕 Y 轴翻转。
    // 3.8.1 曾用 AnimatedSwitcher 双子树方案——过渡期间新旧两棵树同时挂着
    // 同一个 Navigator（同一个 GlobalKey），重复挂载直接黑屏。现改为单树
    // 两阶段：先把当前画面压到侧面（0→π/2），在侧面瞬间原地换
    // Directionality，再展开回正面（π/2→0）；全程只有一棵树，Navigator
    // 不重复挂载、页面状态不丢。
    // 标题栏隐藏（无边框窗口）后没有系统标题栏可抓，在窗口顶部留一条透明拖动区：
    // 拖动移动窗口、双击最大化/还原。原生全屏时整窗已占满屏幕，不叠加。
    if (PlatformUtils.isDesktop && !Pref.showWindowTitleBar) {
      final content = child;
      child = Obx(() {
        if (PlPlayerController.anyFullScreen.value) {
          return content;
        }
        return Stack(
          children: [
            Positioned.fill(
              child: Builder(
                builder: (ctx) => MediaQuery(
                  data: applyDesktopFramelessTopInset(MediaQuery.of(ctx)),
                  child: content,
                ),
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: kDesktopFramelessDragBarHeight,
              child: DragToMoveArea(child: SizedBox.expand()),
            ),
          ],
        );
      });
    }

    return _DirectionFlip(
      rtl: appLanguageByCode(Pref.uiTranslateLang).isRtl,
      onBack: onAppBack,
      child: child,
    );
  }

  /// from [DynamicColorBuilderState.initPlatformState]
  static Future<bool> initPlatformState() async {
    if (_light != null || _dark != null) return true;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      final colors = await DynamicColorPlugin.channel.invokeMethod(
        DynamicColorPlugin.methodName,
      );

      if (colors != null) {
        final corePalettes = CorePalettesExt.fromList(colors.toList());
        if (kDebugMode) {
          debugPrint('dynamic_color: Core palette detected.');
        }
        _light = corePalettes.toColorScheme();
        _dark = corePalettes.toColorScheme(brightness: Brightness.dark);
        return true;
      }
    } on PlatformException {
      if (kDebugMode) {
        debugPrint('dynamic_color: Failed to obtain core palette.');
      }
    }

    try {
      final Color? accentColor = await DynamicColorPlugin.getAccentColor();

      if (accentColor != null) {
        if (kDebugMode) {
          debugPrint('dynamic_color: Accent color detected.');
        }
        final variant = Pref.schemeVariant;
        _light = accentColor.asColorSchemeSeed(variant, .light);
        _dark = accentColor.asColorSchemeSeed(variant, .dark);
        return true;
      }
    } on PlatformException {
      if (kDebugMode) {
        debugPrint('dynamic_color: Failed to obtain accent color.');
      }
    }
    if (kDebugMode) {
      debugPrint('dynamic_color: Dynamic color not detected on this device.');
    }
    GStorage.setting.put(SettingBoxKey.dynamicColor, false);
    return false;
  }
}

/// 镜像切换的单树两阶段翻转（3.8.2）。
///
/// 同一个子树（含 Navigator）自始至终只挂载一次：先把整层绕 Y 轴压到侧面
/// （cos→0 视觉消失），在这一瞬间 setState 换 Directionality——Directionality
/// 只是 inherited 依赖重建， Navigator 与页面状态不动；再从侧面展开回正面。
/// 对比 3.8.1 的 AnimatedSwitcher 方案（新旧两棵树并存导致 GlobalKey 重复→黑屏）。
class _DirectionFlip extends StatefulWidget {
  const _DirectionFlip({
    required this.rtl,
    required this.onBack,
    required this.child,
  });

  final bool rtl;
  final VoidCallback onBack;
  final Widget child;

  @override
  State<_DirectionFlip> createState() => _DirectionFlipState();
}

class _DirectionFlipState extends State<_DirectionFlip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  bool _shownRtl = false;
  bool _flipping = false;

  @override
  void initState() {
    super.initState();
    _shownRtl = widget.rtl;
  }

  @override
  void didUpdateWidget(covariant _DirectionFlip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 方向变化时触发翻转；翻转进行中不重复触发，循环体会在下一个侧面瞬间
    // 读到最新的 widget.rtl，连续切换也收敛到最终方向。
    if (widget.rtl != oldWidget.rtl && !_flipping) {
      _flip();
    }
  }

  Future<void> _flip() async {
    _flipping = true;
    try {
      while (mounted && widget.rtl != _shownRtl) {
        _ctrl.stop();
        // 半程一：正面压到侧面（edge-on，画面宽度→0）。
        await _ctrl.animateTo(
          0.5,
          duration: const Duration(milliseconds: 225),
          curve: Curves.easeInCubic,
        );
        if (!mounted) return;
        // 侧面瞬间原地换向：换的只是 Directionality，树不重建。
        setState(() => _shownRtl = widget.rtl);
        // 半程二：从侧面展开回正面（新方向）。
        await _ctrl.animateTo(
          0.0,
          duration: const Duration(milliseconds: 225),
          curve: Curves.easeOutCubic,
        );
        if (!mounted) return;
      }
    } finally {
      _flipping = false;
      if (mounted) setState(() {}); // 刷新 IgnorePointer
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final angle = _ctrl.value * 3.14159265;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()..rotateY(angle),
          child: IgnorePointer(
            // 翻转期间画面处于压扁/镜像中态，屏蔽误触。
            ignoring: _flipping,
            child: Directionality(
              textDirection:
                  _shownRtl ? TextDirection.rtl : TextDirection.ltr,
              child: BackDetector(
                onBack: widget.onBack,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CustomHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    // ..maxConnectionsPerHost = 32
    /// The default value is 15 seconds.
    //   ..idleTimeout = const Duration(seconds: 15);
    if (kDebugMode || Pref.badCertificateCallback) {
      client.badCertificateCallback = (cert, host, port) => true;
    }
    // 解析统一收口：dart:io 的 HttpClient 没有可注入的 DNS 钩子（HTTP/2 的
    // ConnectionManager 更是自己建 socket），所以用 findProxy 把请求交给本机
    // 解析代理，由它按自解析结果连上游。TLS 端到端不变，SNI/Host/直链签名不受影响。
    //
    // 但自解析隧道有硬性开销：每条 CONNECT 都要重新自解析 + 建连 + TLS，上游连接
    // 也不复用，实测整体比直连慢 2~3 倍。全程 HTTPS + SNI 的前提下自解析的抗劫持
    // 收益很小，所以默认直连（Pref.netDirect）优先保证速度；需要时可在设置里切回。
    if (Pref.netDirect) return client;
    final spec = DnsProxy.proxySpec;
    if (spec != null) {
      client.findProxy = (uri) {
        final host = uri.host;
        if (host.isEmpty ||
            host == 'localhost' ||
            host == '127.0.0.1' ||
            host == '::1' ||
            DnsResolver.isDohHost(host)) {
          return 'DIRECT';
        }
        return spec;
      };
    }
    return client;
  }
}
