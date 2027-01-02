import 'dart:async' show Timer;
import 'dart:convert' show base64, jsonDecode, jsonEncode, utf8;
import 'dart:io' show Platform;

import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/main.dart' show ensureWebViewEnvironment, webViewEnvironment;
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/common/design/design.dart';

/// 极验验证码弹窗，同时支持 v3（fullpage）与 v4（gcaptcha4）。
///
/// 非 Linux 端通过真实导航到 `https://passport.bilibili.com/robots.txt` 获取正确 origin，
/// 再经 `evaluateJavascript` 注入验证脚本并主动轮询 `window.__piliGt`。
/// Linux 端保留 `desktop_webview_window` 独立窗口实现并兼容 v3/v4。
class GeetestWebviewDialog extends StatefulWidget {
  const GeetestWebviewDialog(
    this.gt,
    this.challenge, {
    super.key,
    this.isV4 = true,
  });

  final String gt;
  final String challenge;
  final bool isV4;

  @override
  State<GeetestWebviewDialog> createState() => _GeetestWebviewDialogState();

  static Future<Map<String, dynamic>?> geetest(
    String gt,
    String challenge, {
    bool isV4 = true,
  }) {
    return showExpressiveDialog<Map<String, dynamic>>(
      context: Get.context!,
      builder: (context) => GeetestWebviewDialog(gt, challenge, isV4: isV4),
    );
  }
}

class _GeetestWebviewDialogState extends State<GeetestWebviewDialog> {
  static const _v4JsUri = 'https://static.geetest.com/v4/gt4.js';
  static const _v3JsUri =
      'https://static.geetest.com/static/js/fullpage.0.0.0.js';
  static const _v3ConfigUri = 'https://api.geetest.com/gettype.php';
  static const _carrierUri = 'https://passport.bilibili.com/robots.txt';

  static const String _probeJs = '''
(function(){
  try {
    return JSON.stringify({
      host: location.host,
      href: location.href,
      ready: document.readyState,
      gt: window.__piliGt || null
    });
  } catch (e) { return 'null'; }
})();
''';

  bool _done = false;
  bool _loading = true;
  String? _loadError;
  String _lastStep = '';
  String _lastHost = '';
  int _injectAttempts = 0;
  DateTime _lastInjectAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _pollTimer;

  Webview? _linuxWebview;
  bool _linuxWebviewLoading = true;
  bool _windowsEnvReady = !Platform.isWindows || webViewEnvironment != null;

  @override
  void initState() {
    super.initState();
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

  static Future<LoadingState<String>> _getV3Config(
    String gt,
    String challenge,
  ) async {
    final res = await Request().get<String>(
      _v3ConfigUri,
      queryParameters: {'gt': gt},
      options: Options(
        responseType: ResponseType.plain,
        extra: {'account': const NoAccount()},
      ),
    );
    if (res.data case final String data) {
      if (data.startsWith('(') && data.endsWith(')')) {
        final Map<String, dynamic> config;
        try {
          config = jsonDecode(data.substring(1, data.length - 1));
        } catch (e) {
          return Error(e.toString());
        }
        if (config['status'] == 'success') {
          return Success(
            jsonEncode(
              config['data'] as Map<String, dynamic>..addAll({
                'gt': gt,
                'challenge': challenge,
                'offline': false,
                'new_captcha': true,
                'product': 'bind',
                'width': '100%',
                'https': true,
                'protocol': 'https://',
              }),
            ),
          );
        } else {
          return Error(data);
        }
      }
    }
    return Error(res.data?.toString() ?? '');
  }

  String _injectV4() =>
      '''
(function(){
  if (window.__piliGt) { return; }
  var S = window.__piliGt = { step: 'inject-start', t: Date.now(), result: null, error: null };
  function setStep(s){ S.step = s; S.t = Date.now(); }
  function fail(m){ S.error = String(m); setStep('fail'); }
  window.onerror = function(m, src, line, col){ fail('jserror ' + m + ' @' + line + ':' + col); return false; };
  window.onunhandledrejection = function(e){ fail('reject ' + (e && e.reason)); };
  if (location.host !== 'passport.bilibili.com') { fail('wrong-origin ' + location.host); return; }
  setStep('inject-start ' + location.host + ' ' + document.characterSet);
  try {
    document.documentElement.innerHTML = '<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><style>html,body{margin:0;padding:0;background:#fff}#cap{width:100%;min-height:340px;display:flex;align-items:center;justify-content:center}#E{color:#e63946;font-size:14px;padding:12px;text-align:center}</style></head><body><div id="cap"></div><div id="E"></div></body>';
    setStep('dom-rebuilt ' + document.characterSet);
  } catch(e){ fail('dom-rebuild ' + e); }
  var s = document.createElement('script');
  s.charset = 'UTF-8';
  s.src = '$_v4JsUri';
  s.onload = function(){
    setStep('script-onload typeof=' + (typeof initGeetest4));
    if (typeof initGeetest4 !== 'function') { fail('initGeetest4 missing'); return; }
    try {
      initGeetest4({captchaId:'${widget.gt}', product:'bind', protocol:'https://', language:'zho', hideBar:[]}, function(c){
        setStep('init-callback');
        try { c.appendTo('#cap'); } catch(e){ fail('append ' + e); return; }
        setStep('appended');
        c.onSuccess(function(){
          try { S.result = c.getValidate(); setStep('success'); } catch(e){ fail('getValidate ' + e); }
        });
        c.onError(function(e){ fail('gt-error ' + JSON.stringify(e || {})); });
        c.onClose(function(){ S.closed = true; setStep('closed'); });
        c.onReady(function(){ setStep('ready'); });
        try { c.showCaptcha(); } catch(e){ fail('showCaptcha ' + e); }
        setStep('showCaptcha-called');
      });
    } catch(e){ fail('init-throw ' + e); }
  };
  s.onerror = function(){ fail('script-onerror'); };
  document.head.appendChild(s);
  setStep('script-appended');
})();
''';

  String _injectV3() =>
      '''
(function(){
  if (window.__piliGt) { return; }
  var S = window.__piliGt = { step: 'inject-start', t: Date.now(), result: null, error: null };
  function setStep(s){ S.step = s; S.t = Date.now(); }
  function fail(m){ S.error = String(m); setStep('fail'); }
  window.onerror = function(m, src, line, col){ fail('jserror ' + m + ' @' + line + ':' + col); return false; };
  if (location.host !== 'passport.bilibili.com') { fail('wrong-origin ' + location.host); return; }
  setStep('inject-start ' + location.host);
  try {
    document.documentElement.innerHTML = '<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><style>html,body{margin:0;padding:0;background:#fff}#E{color:#e63946;font-size:14px;padding:12px;text-align:center}</style></head><body><div id="E"></div></body>';
    setStep('dom-rebuilt');
  } catch(e){ fail('dom-rebuild ' + e); }
  var ts = Date.now();
  window['geetest_' + ts] = function(d){
    setStep('config-jsonp ' + (d && d.status));
    if (!d || d.status !== 'success') { fail('config-bad ' + JSON.stringify(d || {})); return; }
    var cfg = Object.assign({gt:'${widget.gt}', challenge:'${widget.challenge}', offline:false, new_captcha:true, product:'bind', width:'100%', https:true, protocol:'https://'}, d.data || {});
    try {
      var obj = Geetest(cfg);
      obj.onSuccess(function(){ S.result = obj.getValidate(); setStep('success'); });
      obj.onError(function(o){ fail('gt-error ' + JSON.stringify(o || {})); });
      obj.onClose(function(){ S.closed = true; setStep('closed'); });
      obj.onReady(function(){ setStep('ready'); obj.verify(); });
      setStep('geetest-created');
    } catch(e){ fail('geetest-throw ' + e); }
  };
  var s1 = document.createElement('script'); s1.charset = 'UTF-8'; s1.src = '$_v3JsUri';
  s1.onload = function(){
    setStep('fullpage-onload');
    var s2 = document.createElement('script'); s2.charset = 'UTF-8';
    s2.src = '$_v3ConfigUri?gt=${widget.gt}&callback=geetest_' + ts;
    s2.onerror = function(){ fail('config-onerror'); };
    document.head.appendChild(s2);
    setStep('config-appended');
  };
  s1.onerror = function(){ fail('script-onerror'); };
  document.head.appendChild(s1);
  setStep('script-appended');
})();
''';

  Future<void> _initLinuxWebview() async {
    late final String html;
    if (widget.isV4) {
      html =
          '<!DOCTYPE html><html><head><meta charset="utf-8"></head><body>'
          '<div id="cap"></div><div id="E"></div>'
          '<script src="$_v4JsUri"></script>'
          '<script>'
          'R=(n,o)=>webkit.messageHandlers.msgToNative.postMessage(n+":"+JSON.stringify(o));'
          'if(typeof initGeetest4!=="function"){R("error","gt4 missing");}'
          'else{initGeetest4({captchaId:"${widget.gt}",product:"bind",protocol:"https://",language:"zho",hideBar:[]},function(c){'
          'c.appendTo("#cap");c.onSuccess(()=>R("success",c.getValidate())).onError(e=>R("error",e)).onClose(()=>R("close",{}));c.showCaptcha();});}'
          '</script></body></html>';
    } else {
      final config = await _getV3Config(widget.gt, widget.challenge);
      if (!mounted) return;
      if (config is Error) {
        config.toast();
        Get.back();
        return;
      }
      html =
          '<!DOCTYPE html><html><head><meta charset="utf-8"></head><body>'
          '<script src="$_v3JsUri"></script>'
          '<script>'
          'R=(n,o)=>webkit.messageHandlers.msgToNative.postMessage(n+":"+JSON.stringify(o));'
          't=Geetest(${(config as Success<String>).response}).onSuccess(()=>R("success",t.getValidate())).onError(o=>R("error",o)).onClose(o=>R("close",o));t.onReady(()=>t.verify());'
          '</script></body></html>';
    }

    final webview = await WebviewWindow.create(
      configuration: CreateConfiguration(
        windowWidth: 320,
        windowHeight: 420,
        title: uiTx('验证码'),
      ),
    );
    _linuxWebview = webview;
    if (!mounted) {
      _closeLinuxWebview();
      return;
    }

    webview.addOnWebMessageReceivedCallback((msg) {
      final msgStr = msg.toString();
      if (msgStr.startsWith('success:')) {
        final dataStr = msgStr.substring('success:'.length);
        try {
          final data = jsonDecode(dataStr);
          Get.back(result: data);
        } catch (_) {}
      } else if (msgStr.startsWith('close:')) {
        Get.back();
      }
    });

    webview.onClose.whenComplete(() {
      if (mounted) {
        Get.back();
      }
    });

    webview.launch(
      'data:text/html;base64,${base64.encode(utf8.encode(html))}',
    );

    if (mounted) {
      setState(() => _linuxWebviewLoading = false);
    }
  }

  void _closeLinuxWebview() {
    _linuxWebview?.close();
    _linuxWebview = null;
  }

  Future<void> _inject(InAppWebViewController ctr) async {
    if (_done) return;
    _injectAttempts++;
    _lastInjectAt = DateTime.now();
    try {
      await ctr.evaluateJavascript(
        source: widget.isV4 ? _injectV4() : _injectV3(),
      );
    } catch (_) {}
  }

  void _startPolling(InAppWebViewController ctr) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _probe(ctr),
    );
    Timer(const Duration(seconds: 5), () {
      if (_done) return;
      if (_lastHost != 'passport.bilibili.com') {
        ctr.loadUrl(
          urlRequest: URLRequest(url: WebUri('https://passport.bilibili.com/')),
        );
      }
    });
  }

  void _setLoading(bool loading) {
    if (_loading == loading || !mounted) return;
    setState(() => _loading = loading);
  }

  void _setLoadError(String? message) {
    if (_loadError == message || !mounted) return;
    setState(() => _loadError = message);
  }

  Future<void> _probe(InAppWebViewController ctr) async {
    if (_done || !mounted) return;
    String? raw;
    try {
      final dynamic r = await ctr.evaluateJavascript(source: _probeJs);
      if (r is String) raw = r;
    } catch (_) {}
    if (raw == null || raw.isEmpty || raw == 'null') return;
    dynamic state;
    try {
      state = jsonDecode(raw);
    } catch (_) {
      return;
    }
    if (state is! Map) return;

    final String host = '${state['host']}';
    if (host != _lastHost) {
      _lastHost = host;
    }

    final dynamic gt = state['gt'];
    if (gt is Map) {
      final String step = '${gt['step']}';
      if (step != _lastStep) {
        _lastStep = step;
        if (step == 'appended' ||
            step == 'ready' ||
            step == 'showCaptcha-called' ||
            step == 'success') {
          _setLoading(false);
        } else if (step.startsWith('fail')) {
          _setLoading(false);
          _setLoadError('${gt['error'] ?? uiTx('验证码加载失败')}');
        }
      }
      final dynamic result = gt['result'];
      if (result is Map) {
        _finish(Map<String, dynamic>.from(result));
      } else if (gt['closed'] == true) {
        _finish(null);
      }
      return;
    }

    if (host == 'passport.bilibili.com' && _injectAttempts < 6 && !_done) {
      if (DateTime.now().difference(_lastInjectAt) >
          const Duration(milliseconds: 500)) {
        _inject(ctr);
      }
    }
  }

  void _finish(Map<String, dynamic>? result) {
    if (_done) return;
    _done = true;
    _pollTimer?.cancel();
    if (!mounted) return;
    Get.back(result: result);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _closeLinuxWebview();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isLinux) {
      return AlertDialog(
        title: Text(uiTx('验证码')),
        content: SizedBox(
          width: 320,
          height: 420,
          child: Center(
            child: _linuxWebviewLoading
                ? const CircularProgressIndicator()
                : Text(uiTx('请在弹出的新窗口中完成验证')),
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              uiTx('取消'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
        ],
      );
    }
    if (!_windowsEnvReady) {
      return const Center(child: CircularProgressIndicator());
    }
    return Stack(
      children: [
        InAppWebView(
          webViewEnvironment: webViewEnvironment,
          initialUrlRequest: URLRequest(url: WebUri(_carrierUri)),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            useHybridComposition: true,
            useShouldOverrideUrlLoading: false,
            userAgent: BrowserUa.mob,
            mixedContentMode: .MIXED_CONTENT_ALWAYS_ALLOW,
            incognito: false,
            allowFileAccess: false,
            allowsLinkPreview: false,
            allowContentAccess: false,
            useOnDownloadStart: false,
            geolocationEnabled: false,
            thirdPartyCookiesEnabled: true,
            sharedCookiesEnabled: true,
            saveFormData: false,
            safeBrowsingEnabled: false,
            isFraudulentWebsiteWarningEnabled: false,
            domStorageEnabled: true,
            databaseEnabled: true,
            cacheEnabled: true,
            horizontalScrollBarEnabled: false,
            verticalScrollBarEnabled: false,
            overScrollMode: .NEVER,
            pageZoom: 1,
          ),
          onWebViewCreated: (ctr) {
            _startPolling(ctr);
            ctr
              ..addJavaScriptHandler(
                handlerName: 'success',
                callback: (args) {
                  if (args.isNotEmpty) {
                    if (args[0] case Map<String, dynamic> data) {
                      _finish(data);
                      return;
                    }
                  }
                },
              )
              ..addJavaScriptHandler(
                handlerName: 'close',
                callback: (args) => _finish(null),
              );
          },
        ),
        if (_loading || _loadError != null)
          Positioned.fill(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_loadError == null)
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  else
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFE63946),
                      size: 28,
                    ),
                  const SizedBox(height: 14),
                  Text(
                    _loadError ?? uiTx('正在加载验证码…'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: _loadError == null
                          ? const Color(0xFF888888)
                          : const Color(0xFFE63946),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          left: 8,
          top: 8,
          child: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => _finish(null),
            tooltip: uiTx('关闭'),
          ),
        ),
      ],
    );
  }
}
