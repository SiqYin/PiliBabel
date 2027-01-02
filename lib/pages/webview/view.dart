import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:io' show Platform;

import 'package:PiliPlus/common/widgets/flutter/popup_menu.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart'
    show routeObserver;
import 'package:PiliPlus/common/widgets/selection_text.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/main.dart' show ensureWebViewEnvironment, webViewEnvironment;
import 'package:PiliPlus/models/common/enum_with_label.dart';
import 'package:PiliPlus/models/common/webview_menu_type.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/extension/string_ext.dart';
import 'package:PiliPlus/utils/linux_cookie_manager.dart';
import 'package:PiliPlus/utils/login_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:desktop_webview_window/desktop_webview_window.dart' as dww;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

final _prefixRegex = RegExp(r'^(?!(https?://))\S+://', caseSensitive: false);

enum _DWWState implements EnumWithLabel {
  active('已在新窗口中打开'),
  loading('正在启动窗口'),
  closed('窗口已关闭'),
  none(''),
  ;

  @override
  final String label;
  const _DWWState(this.label);
}

class WebviewPage extends StatefulWidget {
  const WebviewPage({
    super.key,
    this.url,
    this.oid,
    this.title,
    this.onArticlePublished,
  });

  final String? url;

  // note
  final int? oid;
  final String? title;

  /// 专栏投稿提交成功后回调，参数是新文章的 cvid。
  ///
  /// 由「专栏投稿」页传入：它需要知道新文章的 id 才能回列表刷新。
  /// 视频笔记等既有场景不传，保持原行为。
  final void Function(int cvid)? onArticlePublished;

  static Future<dww.Webview?> openLinux({
    required String url,
    String? title,
    int? oid,
    bool inApp = false,
    bool off = false,
    VoidCallback? onClose,
    VoidCallback? onFinish,
  }) async {
    if (!Platform.isLinux) return null;
    final shouldInjectCookie = LinuxCookieManager.isBiliDomain(url);
    final cookieJs = shouldInjectCookie
        ? LinuxCookieManager.generateCookieInjectionJs()
        : '';

    final userScripts = <dww.UserScript>[
      if (cookieJs.isNotEmpty)
        dww.UserScript(
          source: cookieJs,
          injectionTime: dww.UserScriptInjectionTime.documentStart,
          forAllFrames: true,
        ),
      if (url.startsWith('https://www.bilibili.com/h5/note-app'))
        const dww.UserScript(
          source: """
document.addEventListener('click', function(e) {
  var finishBtn = e.target && e.target.closest ? e.target.closest('.finish-btn') : null;
  if (finishBtn) {
    window.webkit.messageHandlers.msgToNative.postMessage('finishButtonClicked');
    return;
  }
  var infoBar = e.target && e.target.closest ? e.target.closest('.info-bar') : null;
  if (infoBar) {
    window.webkit.messageHandlers.msgToNative.postMessage('infoBarClicked');
    return;
  }
}, true);
""",
          injectionTime: dww.UserScriptInjectionTime.documentEnd,
          forAllFrames: true,
        ),
      if (url.startsWith('https://live.bilibili.com'))
        const dww.UserScript(
          source: """
(function() {
  function injectStyle() {
    if (document.getElementById('pili-live-style')) return;
    var s = document.createElement('style');
    s.id = 'pili-live-style';
    s.textContent = 'div.open-app-btn.bili-btn-warp {display:none !important;} #app__display-area > div.control-panel {display:none !important;}';
    (document.head || document.documentElement).appendChild(s);
  }
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', injectStyle);
  } else {
    injectStyle();
  }
})();
""",
          injectionTime: dww.UserScriptInjectionTime.documentStart,
          forAllFrames: true,
        ),
    ];

    try {
      final webview = await dww.WebviewWindow.create(
        configuration: dww.CreateConfiguration(
          windowWidth: 1080,
          windowHeight: 760,
          title: title ?? url,
          userScripts: userScripts,
        ),
      );

      webview
        ..setOnUrlRequestCallback((u) {
          if (u == url) {
            return false;
          }
          final uri = Uri.tryParse(u);
          final isCustomScheme = _prefixRegex.hasMatch(u);

          if (!inApp && uri != null) {
            PiliScheme.routePush(uri, selfHandle: true, off: off).then((
              hasMatch,
            ) {
              if (!hasMatch && isCustomScheme) {
                PageUtils.launchURL(u);
              }
            });
            if (isCustomScheme) {
              return true;
            }
          } else if (isCustomScheme) {
            PageUtils.launchURL(u);
            return true;
          }
          return false;
        })
        ..addOnWebMessageReceivedCallback((msg) {
          final msgStr = msg.toString();
          if (msgStr == 'finishButtonClicked') {
            if (onFinish != null) {
              onFinish();
            } else {
              webview.close();
            }
          } else if (msgStr == 'infoBarClicked') {
            final uri = Uri.tryParse(url);
            final targetOid = uri?.queryParameters['oid'] ?? oid?.toString();
            if (targetOid != null) {
              PiliScheme.videoPush(int.parse(targetOid), null);
            }
          }
        });

      webview.onClose.whenComplete(() {
        onClose?.call();
      });

      webview.launch(url);
      return webview;
    } catch (e) {
      if (kDebugMode) debugPrint('Linux Webview open error: $e');
      SmartDialog.showToast(uiTxP('无法启动网页窗口: {0}', [e]));
      return null;
    }
  }

  @override
  State<WebviewPage> createState() => _WebviewPageState();
}

class _WebviewPageState extends State<WebviewPage> with RouteAware {
  late final String _url;
  late final String userAgent;
  late final RxString _title;
  final RxDouble _progress = 1.0.obs;
  bool _inApp = false;
  bool _off = false;

  InAppWebViewController? _webViewController;

  dww.Webview? _linuxWebview;
  late final Rx<_DWWState> _dwwState = Rx(.none);
  bool _windowsEnvReady = !Platform.isWindows || webViewEnvironment != null;

  @override
  void initState() {
    super.initState();
    final parameters = Get.parameters;
    _url = (widget.url ?? parameters['url']!).http2https;
    _title = _url.obs;
    userAgent = switch (parameters['uaType']) {
      'pc' => BrowserUa.pc,
      'mob' => BrowserUa.mob,
      _ => BrowserUa.platform,
    };
    if (Get.arguments case final Map map) {
      _inApp = map['inApp'] ?? false;
      _off = map['off'] ?? false;
    }

    if (Platform.isAndroid && widget.url == null) {
      routeObserver.subscribe(this, Get.routing.route as GetPageRoute);
    }

    if (Platform.isLinux) {
      _initLinuxWebview();
    } else if (!_windowsEnvReady) {
      ensureWebViewEnvironment().whenComplete(() {
        if (mounted) {
          setState(() => _windowsEnvReady = true);
        }
      });
    }
  }

  @override
  void dispose() {
    if (Platform.isAndroid && widget.url == null) {
      routeObserver.unsubscribe(this);
    }
    if (Platform.isLinux) _closeLinuxWebview();
    _webViewController = null;
    super.dispose();
  }

  bool _isPop = false;
  @override
  void didPop() {
    setState(() {
      _webViewController = null;
      _isPop = true;
    });
    super.didPop();
  }

  void _closeLinuxWebview({bool close = true}) {
    if (close) _linuxWebview?.close();
    _linuxWebview = null;
    _dwwState.value = .closed;
  }

  Future<void> _initLinuxWebview() async {
    _dwwState.value = .loading;

    var webview = await WebviewPage.openLinux(
      url: _url,
      title: widget.title ?? _title.value,
      oid: widget.oid,
      inApp: _inApp,
      off: _off,
      onFinish: () {
        if (mounted) Get.back();
      },
      onClose: () {
        _closeLinuxWebview(close: false);
        if (mounted) Get.back();
      },
    );

    if (!mounted) {
      webview?.close();
      webview = null;
      return;
    }

    _linuxWebview = webview;
    _dwwState.value = webview != null ? .active : .closed;
  }

  List<Widget> get _actions {
    return [
      StaticPopupMenuButton<WebviewMenuItem>(
        onSelected: _handleMenuItem,
        itemBuilder: (context) => <PopupMenuEntry<WebviewMenuItem>>[
          ...WebviewMenuItem.values
              .take(WebviewMenuItem.values.length - 1)
              .map(
                (item) => PopupMenuItem(
                  value: item,
                  child: Text(uiTx(item.title)),
                ),
              ),
          const PopupMenuDivider(),
          PopupMenuItem(
            value: WebviewMenuItem.goBack,
            child: Text(
              uiTx(WebviewMenuItem.goBack.title),
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    ];
  }

  Future<void> _handleMenuItem(WebviewMenuItem item) async {
    switch (item) {
      case WebviewMenuItem.refresh:
        if (Platform.isLinux) {
          _linuxWebview?.reload();
        } else {
          _webViewController?.reload();
        }
        break;
      case WebviewMenuItem.copy:
        if (Platform.isLinux) {
          Utils.copyText(_url);
        } else {
          WebUri? uri = await _webViewController?.getUrl();
          if (uri != null) {
            Utils.copyText(uri.toString());
          }
        }
        break;
      case WebviewMenuItem.openInBrowser:
        if (Platform.isLinux) {
          PageUtils.launchURL(_url);
        } else {
          WebUri? uri = await _webViewController?.getUrl();
          if (uri != null) {
            PageUtils.launchURL(uri.toString());
          }
        }
        break;
      case WebviewMenuItem.clearCache:
        try {
          // desktop_webview_window 的 clearAll 方法会销毁所有 GTK 窗口
          if (Platform.isLinux) {
            await LinuxCookieManager.deleteAllCookies();
            _closeLinuxWebview();
            SmartDialog.showToast(uiTx('已清理缓存并关闭窗口'));
            if (mounted) {
              Get.back();
            }
          } else {
            await InAppWebViewController.clearAllCache();
            await _webViewController?.clearHistory();
            SmartDialog.showToast(uiTx('已清理'));
          }
        } catch (e) {
          SmartDialog.showToast(e.toString());
        }
        break;
      case WebviewMenuItem.goBack:
        if (Platform.isLinux) {
          _linuxWebview?.back();
        } else {
          if (await _webViewController?.canGoBack() == true) {
            _webViewController?.goBack();
          } else {
            Get.back();
          }
        }
        break;
      case WebviewMenuItem.resetCookie:
        if (Platform.isLinux) {
          if (LinuxCookieManager.isBiliDomain(_url)) {
            final js = LinuxCookieManager.generateCookieInjectionJs();
            if (js.isNotEmpty) {
              await _linuxWebview?.evaluateJavaScript(js);
            }
          }
          _linuxWebview?.reload();
        } else {
          await LoginUtils.setWebCookie();
        }
        SmartDialog.showToast(uiTx('设置成功，刷新或重新打开网页'));
        break;
    }
  }

  Widget _buildLinuxView(BuildContext context) {
    // 记笔记页
    if (widget.url != null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            _title.value.isNotEmpty ? _title.value : _url,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: _actions,
      ),
      body: Center(
        child: Obx(
          () => Text(uiTx(_dwwState.value.label),
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isLinux) {
      return _buildLinuxView(context);
    }
    return Scaffold(
      appBar: widget.url != null
          ? null
          : AppBar(
              title: Obx(
                () => Text(
                  _title.value.isNotEmpty ? _title.value : _url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: Size.zero,
                child: Obx(
                  () => _progress.value < 1
                      ? LinearProgressIndicator(value: _progress.value)
                      : const SizedBox.shrink(),
                ),
              ),
              actions: _isPop ? null : _actions,
            ),
      body: _isPop
          ? null
          : !_windowsEnvReady
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              top: false,
              child: InAppWebView(
                webViewEnvironment: webViewEnvironment,
                initialSettings: InAppWebViewSettings(
                  clearCache: true,
                  javaScriptEnabled: true,
                  forceDark: ForceDark.AUTO,
                  useHybridComposition: true,
                  algorithmicDarkeningAllowed: true,
                  useShouldOverrideUrlLoading: true,
                  userAgent: userAgent,
                  mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                ),
                initialUrlRequest: URLRequest(
                  url: WebUri.uri(Uri.tryParse(_url) ?? Uri()),
                ),
                onWebViewCreated: (InAppWebViewController controller) {
                  _webViewController = controller
                    ..addJavaScriptHandler(
                      handlerName: 'finishButtonClicked',
                      callback: (args) {
                        Get.back();
                      },
                    )
                    ..addJavaScriptHandler(
                      handlerName: 'infoBarClicked',
                      callback: (args) async {
                        WebUri? uri = await controller.getUrl();
                        if (uri != null) {
                          String? oid = uri.queryParameters['oid'];
                          if (oid != null) {
                            PiliScheme.videoPush(int.parse(oid), null);
                          }
                        }
                      },
                    )
                    // 专栏投稿成功：把新文章的 cvid 交回给投稿页去刷新列表。
                    ..addJavaScriptHandler(
                      handlerName: 'articlePublished',
                      callback: (args) {
                        final cvid = int.tryParse(
                          args.isNotEmpty ? args.first.toString() : '',
                        );
                        if (cvid != null) {
                          widget.onArticlePublished?.call(cvid);
                        }
                      },
                    );
                },
                onProgressChanged: (controller, progress) {
                  _progress.value = progress / 100;
                },
                onTitleChanged: (controller, title) {
                  _title.value = title ?? '';
                },
                onCloseWindow: (controller) => Get.back(),
                onLoadStop: (controller, uri) {
                  final url = uri.toString();
                  // 专栏投稿：hook fetch/XHR，从提交接口的响应里取回新文章的 cvid。
                  // B站的投稿接口是 POST /x/article/add，成功响应里带 cvid。
                  if (widget.onArticlePublished != null &&
                      (url.contains('member.bilibili.com/article') ||
                          url.contains('member.bilibili.com/read'))) {
                    controller.evaluateJavascript(
                      source: r"""
(function(){
  if (window.__pilipublishHooked) return;
  window.__pilipublishHooked = true;
  function notify(cvid){
    if (cvid) {
      window.flutter_inappwebview.callHandler(
        'articlePublished', String(cvid));
    }
  }
  var origFetch = window.fetch;
  window.fetch = function(input, init){
    var url = typeof input === 'string' ? input : (input && input.url) || '';
    return origFetch.apply(this, arguments).then(function(resp){
      if (url.indexOf('/x/article/add') >= 0) {
        try {
          resp.clone().json().then(function(j){
            var d = j && j.data ? j.data : {};
            // 成功时 data.cvid 是新文章 id
            if (j && j.code === 0 && d && d.cvid) notify(d.cvid);
          }).catch(function(){});
        } catch(e) {}
      }
      return resp;
    });
  };
})();
""",
                    );
                  }
                  if (url.startsWith('https://www.bilibili.com/h5/note-app')) {
                    controller
                      ..evaluateJavascript(
                        source: """
document.querySelector('.finish-btn').addEventListener('click', function() {
    window.flutter_inappwebview.callHandler('finishButtonClicked');
});
""",
                      )
                      ..evaluateJavascript(
                        source: """
document.querySelector('.info-bar').addEventListener('click', function() {
    window.flutter_inappwebview.callHandler('infoBarClicked');
});
""",
                      );
                  } else if (url.startsWith('https://live.bilibili.com')) {
                    controller.evaluateJavascript(
                      source: '''
document.styleSheets[0].insertRule('div.open-app-btn.bili-btn-warp {display:none;}', 0);
document.styleSheets[0].insertRule('#app__display-area > div.control-panel {display:none;}', 0);
                  ''',
                    );
                  }
                  // _webViewController?.evaluateJavascript(
                  //   source: '''
                  //     document.querySelector('#internationalHeader').remove();
                  //     document.querySelector('#message-navbar').remove();
                  //   ''',
                  // );
                },
                onDownloadStartRequest: Platform.isAndroid
                    ? (controller, request) {
                        showExpressiveDialog(
                          context: context,
                          builder: (context) {
                            String suggestedFilename = request.suggestedFilename
                                .toString();
                            final fileSize = CacheManager.formatSize(
                              request.contentLength,
                            );
                            try {
                              suggestedFilename = Uri.decodeComponent(
                                suggestedFilename,
                              );
                            } catch (e) {
                              if (kDebugMode) debugPrint(e.toString());
                            }
                            final url = request.url.toString();
                            return AlertDialog(
                              title: Text(uiTxP('下载文件: {0} ?', [suggestedFilename]),
                                style: const TextStyle(fontSize: 18),
                              ),
                              content: SelectionText(url),
                              actions: [
                                TextButton(
                                  onPressed: Get.back,
                                  child: Text(uiTx('取消'),
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Get.back();
                                    PageUtils.launchURL(url);
                                  },
                                  child: Text(uiTxP('确定 ({0})', [fileSize])),
                                ),
                              ],
                            );
                          },
                        );
                        _progress.value = 1;
                      }
                    : null,
                shouldInterceptAjaxRequest: (controller, ajaxRequest) async {
                  String url = ajaxRequest.url.toString();
                  if (url.startsWith('//api.bilibili.com/x/note/add') &&
                      widget.title != null) {
                    return ajaxRequest
                      ..data = ajaxRequest.data.toString().replaceFirst(
                        '&title=--&',
                        '&title=${widget.title}&',
                      );
                  }
                  return null;
                },
                shouldInterceptRequest: (controller, request) async {
                  String url = request.url.toString();
                  if (url.startsWith(
                    'https://passport.bilibili.com/x/passport-login/web',
                  )) {
                    _progress.value = 1;
                    return WebResourceResponse();
                  }
                  return null;
                },
                shouldOverrideUrlLoading: (controller, navigationAction) async {
                  if (!_inApp) {
                    final hasMatch = await PiliScheme.routePush(
                      navigationAction.request.url?.uriValue ?? Uri(),
                      selfHandle: true,
                      off: _off,
                    );
                    // if (kDebugMode) debugPrint('webview: [$url], [$hasMatch]');
                    if (hasMatch) {
                      _progress.value = 1;
                      return .CANCEL;
                    }
                  }
                  final url = navigationAction.request.url.toString();
                  if (_prefixRegex.hasMatch(url)) {
                    if (context.mounted) {
                      final snackBar = SnackBar(
                        persist: false,
                        showCloseIcon: true,
                        content: Text(uiTx('当前网页将要打开外部链接，是否打开')),
                        action: SnackBarAction(
                          label: uiTx('打开'),
                          onPressed: () => PageUtils.launchURL(url),
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(snackBar);
                    }
                    _progress.value = 1;
                    return .CANCEL;
                  }

                  return .ALLOW;
                },
              ),
            ),
    );
  }
}
