import 'package:PiliPlus/common/design/design.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'dart:async' show Completer;
import 'dart:convert' show json, utf8;
import 'dart:io' show HttpClient, HttpStatus, Platform;

import 'package:collection/collection.dart';
import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/markdown_text.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Update {
  /// 自动检查的节流窗口：回前台/启动可能多次触发，避免频繁请求与重复弹窗。
  static const Duration _autoCheckMinInterval = Duration(minutes: 15);
  static DateTime? _lastAutoCheckAt;

  /// 本进程内已提示过（弹出更新对话框）的版本 tag，避免同版本重复弹。
  static String? _lastNotifiedTag;

  /// 延迟二次检查仍失败时是否已轻提示过，避免每次启动刷屏。
  static bool _autoFailureToastShown = false;

  /// 是否已有自动检查在途，避免并发重复请求与弹窗竞态。
  static bool _isAutoChecking = false;

  /// 本进程最近一次自动检查是否已成功取得有效响应。
  static bool _lastAutoCheckSucceeded = false;

  @visibleForTesting
  static bool shouldSkipForcedAutoRetry({
    required bool isAuto,
    required bool force,
  }) =>
      isAuto &&
      force &&
      (_lastAutoCheckSucceeded || _lastNotifiedTag != null);

  @visibleForTesting
  static void resetStateForTest() {
    _lastAutoCheckAt = null;
    _lastNotifiedTag = null;
    _autoFailureToastShown = false;
    _isAutoChecking = false;
    _lastAutoCheckSucceeded = false;
  }

  // 检查更新
  static Future<void> checkUpdate([
    bool isAuto = true,
    bool force = false,
  ]) async {
    if (kDebugMode) return;
    if (isAuto && _isAutoChecking) return;
    if (shouldSkipForcedAutoRetry(isAuto: isAuto, force: force)) return;
    // 自动检查节流：非 force 时，距上次自动检查不足窗口则跳过。
    // 回前台(AppLifecycleState.resumed) 与启动二次重查都走这里，靠它去抖；
    // 延迟二次重查传 force=true 以绕过节流、覆盖「启动瞬间网络未就绪」。
    if (isAuto && !force) {
      final now = DateTime.now();
      if (_lastAutoCheckAt != null &&
          now.difference(_lastAutoCheckAt!) < _autoCheckMinInterval) {
        return;
      }
    }
    if (isAuto) {
      _lastAutoCheckAt = DateTime.now();
      _isAutoChecking = true;
    } else {
      SmartDialog.dismiss();
    }
    try {
      // 有界退避重试：覆盖「启动瞬间网络/代理尚未就绪」的窗口。更新检查本是
      // fire-and-forget 的异步任务，这里多等几秒换来的是不再因为一次瞬时失败而
      // 丢掉整个版本的更新提示（连续多版「收不到弹窗」的根因之一）。
      final res = await _fetchReleasesWithRetry();
      final bool includePreRelease = Pref.preReleaseUpdate;
      dynamic data;
      if (_isEmptyPayload(res)) {
        // GitHub REST API 触发 403/429 限流或代理超时时，仅在稳定渠道尝试免配额网页 302 回退
        if (!includePreRelease) {
          data = await _fetchLatestReleaseViaWebRedirect();
        }
        if (data == null) {
          if (!isAuto) {
            SmartDialog.showToast(uiTx('检查更新失败，GitHub接口未返回数据，请检查网络'));
          } else {
            _logCheckFailed();
            // 失败可见化：延迟二次(force)仍拉取失败时轻提示一次，不再完全静默；
            // 首次(启动)失败保持静默，给网络/代理自愈留时间。
            if (force && !_autoFailureToastShown) {
              _autoFailureToastShown = true;
              SmartDialog.showToast(
                uiTx('检查更新失败，请检查网络；可在「设置 - 检查更新」中重试'),
              );
            }
          }
          return;
        }
      } else {
        data = selectLatestRelease(
          res.data as List,
          includePreRelease: includePreRelease,
        );
      }
      if (isAuto) _lastAutoCheckSucceeded = true;
      if (data == null) {
        if (!isAuto) {
          SmartDialog.showToast(uiTx('已是最新版本'));
        }
        return;
      }
      // 判据改成**版本号比较**，不再只比 created_at 与构建时刻。
      //
      // 原来那一行是 `BuildConfig.buildTime >= created_at` 就判「已是最新」。
      // buildTime 是 CI 构建那一刻的秒级时间戳（lib/scripts/build.ps1 写入
      // pili_release.json），于是有两个必然的坑：
      //   1. 任何比线上 Release 更晚构建的包（本地构建、debug 包、CI 重跑、
      //      或者只是时区/时钟偏差）都会被判成「比线上新」，永远不提示更新；
      //   2. 时间戳完全不看版本号，而「谁更新」本质上是版本号的语义。
      // 版本号才是唯一正确依据：tag_name 形如 v3.3.6，与当前 versionName 逐段比。
      // 只有版本号解析不出来（本地构建的 SNAPSHOT）时才退回原来的时间戳判据，
      // 免得把本地包的更新检查也一起关掉。
      final latestTag = '${data['tag_name']}';
      final cmp = _compareVersion(latestTag, BuildConfig.versionName);
      final bool hasUpdate;
      if (cmp != null) {
        hasUpdate = cmp > 0;
      } else {
        final int latest = DateTime.parse(
          data['created_at'],
        ).millisecondsSinceEpoch ~/ 1000;
        hasUpdate = BuildConfig.buildTime < latest;
      }
      if (!hasUpdate) {
        if (!isAuto) {
          SmartDialog.showToast(uiTx('已是最新版本'));
        }
      } else if (isAuto &&
          (Pref.skipVersion == data['tag_name'] ||
              _lastNotifiedTag == data['tag_name'])) {
        // 用户已选择跳过此版本，或本进程已提示过该版本：静默忽略，避免回前台/二次检查重复弹窗
      } else {
        if (isAuto) _lastNotifiedTag = '${data['tag_name']}';
        Map<String, dynamic>? bestAsset;
        if (Platform.isAndroid) {
          bestAsset = await _findBestAsset(data);
        }
        SmartDialog.show(
          animationType: SmartAnimationType.centerScale_otherSlide,
          animationTime: AppMotion.duration(AppMotion.medium),
          builder: (context) => GlassDialogBackdrop(
            child: buildUpdateDialog(
              context,
              data: data,
              isAuto: isAuto,
              bestAsset: bestAsset,
            ),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('failed to check update: $e');
    } finally {
      if (isAuto) _isAutoChecking = false;
    }
  }

  /// 解析最可靠的 Release 详情页地址（绝不返回空串）。
  @visibleForTesting
  static String resolveReleasePageUrl(Map data) {
    final htmlUrl = data['html_url'];
    if (htmlUrl is String && htmlUrl.trim().isNotEmpty) {
      return htmlUrl.trim();
    }
    final tag = '${data['tag_name'] ?? ''}'.trim();
    if (tag.isNotEmpty) {
      return '${Constants.sourceCodeUrl}/releases/tag/$tag';
    }
    return '${Constants.sourceCodeUrl}/releases/latest';
  }

  /// 解析下载或跳转目标 URL：若显式传入 [url] 则直接采用；否则尝试匹配
  /// [data]['assets']；一旦 assets 缺失、为空或无匹配项，一律回退至
  /// [resolveReleasePageUrl]，绝不静默无响应。
  @visibleForTesting
  static String resolveDownloadUrl(
    Map data, {
    String? ext,
    String? url,
    required String platform,
    List<String> androidAbis = const [],
  }) {
    if (url != null && url.trim().isNotEmpty) {
      return url.trim();
    }
    final rawAssets = data['assets'];
    if (rawAssets is List && rawAssets.isNotEmpty) {
      final targets = platform == 'android' ? androidAbis : <String>[platform];
      for (final target in targets) {
        if (target.isEmpty) continue;
        for (final item in rawAssets) {
          if (item is! Map) continue;
          final name = item['name'];
          final downloadUrl = item['browser_download_url'];
          if (name is! String ||
              downloadUrl is! String ||
              downloadUrl.trim().isEmpty) {
            continue;
          }
          if (name.contains(target) &&
              (ext == null || ext.isEmpty || name.endsWith(ext))) {
            return downloadUrl.trim();
          }
        }
      }
    }
    return resolveReleasePageUrl(data);
  }

  /// 构造统一的更新提示弹窗：正文仅展示版本号与更新说明（移除额外 commit
  /// 跳转文本），所有跳转统一由右下角按钮触发且始终有有效目标链接。
  @visibleForTesting
  static Widget buildUpdateDialog(
    BuildContext context, {
    required Map data,
    required bool isAuto,
    Map<String, dynamic>? bestAsset,
    void Function(Map data, {String? ext, String? url})? onDownloadTap,
    VoidCallback? onDismiss,
    VoidCallback? onSkip,
  }) {
    final colorScheme = ColorScheme.of(context);
    final releasePageUrl = resolveReleasePageUrl(data);
    final rawAssets = data['assets'];
    final hasAssets = rawAssets is List && rawAssets.isNotEmpty;
    final triggerDownload = onDownloadTap ?? onDownload;
    final dismiss = onDismiss ?? SmartDialog.dismiss;
    final skip =
        onSkip ??
        () {
          SmartDialog.dismiss();
          GStorage.setting.put(SettingBoxKey.skipVersion, data['tag_name']);
        };

    Widget downloadBtn(String text, {String? ext, String? url}) => TextButton(
      onPressed: () => triggerDownload(data, ext: ext, url: url),
      child: Text(text),
    );

    // 正文是 GitHub 的 Markdown 原文，**必须先压成纯文本**，否则
    // `**`、`` ` ``、`###` 这些排版符号会直接显示出来，也会被送去翻译
    // （见 MarkdownText）。
    final plainBody = MarkdownText.toDialogText('${data['body'] ?? ''}');

    Widget buildDialog() => AlertDialog(
      title: Text(uiTx('🎉 发现新版本 ')),
      content: SizedBox(
        height: 280,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${data['tag_name']}',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              // 走**高优先级**队列：这个弹窗是用户一进 App 就看到的，
              // 不能和主界面几十条文案排队（见 txUrgent）。
              Text(
                uiTxUrgent(
                  plainBody.isEmpty
                      ? '检测到新版本，点击右下角按钮前往 GitHub 查看并下载更新。'
                      : plainBody,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (isAuto)
          TextButton(
            onPressed: skip,
            child: Text(
              uiTx('不再提醒'),
              style: TextStyle(color: colorScheme.outline),
            ),
          ),
        TextButton(
          onPressed: dismiss,
          child: Text(
            uiTx('取消'),
            style: TextStyle(color: colorScheme.outline),
          ),
        ),
        if (!hasAssets)
          downloadBtn('Github', url: releasePageUrl)
        else if (Platform.isWindows) ...[
          downloadBtn('zip', ext: 'zip'),
          downloadBtn('exe', ext: 'exe'),
        ] else if (Platform.isLinux) ...[
          downloadBtn('rpm', ext: 'rpm'),
          downloadBtn('deb', ext: 'deb'),
          downloadBtn('targz', ext: 'tar.gz'),
        ] else if (Platform.isAndroid) ...[
          if (bestAsset != null)
            downloadBtn(
              uiTxP('下载 APK ({0})', [bestAsset['name']]),
              url: bestAsset['browser_download_url'],
            )
          else
            downloadBtn('Github', url: releasePageUrl),
        ] else
          downloadBtn('Github', url: releasePageUrl),
      ],
    );

    return Get.isRegistered<UiTranslateService>()
        ? Obx(buildDialog)
        : buildDialog();
  }

  // 下载适用于当前系统的安装包（任何情况下都保证跳转至有效链接，绝不静默失效）
  static Future<void> onDownload(Map data, {String? ext, String? url}) async {
    SmartDialog.dismiss();
    if (url != null && url.trim().isNotEmpty) {
      PageUtils.launchURL(url.trim());
      return;
    }
    try {
      final androidAbis = Platform.isAndroid
          ? (await DeviceInfoPlugin().androidInfo).supportedAbis
          : const <String>[];
      final targetUrl = resolveDownloadUrl(
        data,
        ext: ext,
        url: url,
        platform: Platform.operatingSystem,
        androidAbis: androidAbis,
      );
      PageUtils.launchURL(targetUrl);
    } catch (e) {
      if (kDebugMode) debugPrint('download error: $e');
      PageUtils.launchURL(resolveReleasePageUrl(data));
    }
  }

  /// 带**有界退避重试**的更新拉取：最多 [kMaxUpdateRetries] 轮，间隔逐轮拉长。
  ///
  /// 目的：更新检查在启动时只被调一次（fire-and-forget），若那一次恰好撞上
  /// DnsProxy→GitHub 隧道抖动 / 网络瞬时未就绪，旧逻辑就直接静默失败，整个安装
  /// 周期再无机会。这里把它变成多轮重试，覆盖「启动瞬间链路未热」的窗口，
  /// 显著提高收到更新提示的命中率；代价仅是多等最多约十几秒（后台异步，不影响 UI）。
  static const int _kMaxUpdateRetries = 3;

  @visibleForTesting
  static bool isRateLimitedResponse(Response? res) =>
      res != null &&
      (res.statusCode == HttpStatus.forbidden ||
          res.statusCode == HttpStatus.tooManyRequests);

  static Future<Response> _fetchReleasesWithRetry() async {
    Response? last;
    for (var attempt = 0; attempt < _kMaxUpdateRetries; attempt++) {
      last = await _fetchReleases();
      if (!_isEmptyPayload(last)) {
        return last; // 非空即成功，第一时间返回
      }
      if (isRateLimitedResponse(last)) {
        // 已被 GitHub 限流（403/429），立刻止损避免继续消耗配额
        _logCheckFailed();
        return last;
      }
      _logCheckFailed();
      if (attempt < _kMaxUpdateRetries - 1) {
        // 退避间隔：500ms / 2000ms / 4500ms（平方递增），给瞬时网络/代理自愈留时间
        await Future<void>.delayed(
          Duration(milliseconds: 500 * (attempt + 1) * (attempt + 1)),
        );
      }
    }
    // 全部轮次都失败：返回最后一次的结果（可能仍为空），调用方据此静默/提示
    return last!;
  }

  /// 更新检查失败留痕：release 版 debugPrint 被裁剪，这里至少把失败次数打进
  /// kDebugMode 的日志，方便 debug 构建定位。真正的失败可观测依赖调用方（见
  /// checkUpdate 的 isAuto 分支处理）。
  static void _logCheckFailed() {
    if (kDebugMode) debugPrint('update check failed');
  }

  /// 拉 GitHub Releases。**多路并发赛马**：任一路**最早拿到非空 releases 列表即胜**。
  ///
  /// 背景（连续多版「收不到更新弹窗」的真根因之一）：更新检查在依赖单条网络请求，
  /// 而 App 默认开 HTTP/2，更新请求被套进为 B 站调优的本机 DnsProxy 隧道（init.dart
  /// `_createPool` 把连接池 proxy 指向 127.0.0.1 本机代理），api.github.com 也要绕这
  /// 一圈代理才到 GitHub。隧道里任何一环抖动都会让这唯一一次请求静默失败。
  ///
  /// 这次改成**并行赛马**而不是「先等 dio 完整失败再串行直连」：
  /// - 路1：dio 主链路（保留 HTTP/2 + 共享连接池，正常时最快）；
  /// - 路2：裸 HttpClient `findProxy=DIRECT` 直连（绕开本机代理与连接池）。
  ///
  /// 实现为**真正的先到先得**：用 [Completer]，任一路返回非空结果就立刻 complete 返回，
  /// 不等另一路 settle。注意不能用 `Future.wait`——它要等**所有** future 完成，只要直连
  /// 那路慢（甚至挂到 15s 超时），即使 dio 半秒就返回也会被拖到十几秒才弹窗。这正是
  /// 「进 APP 后 5~10 秒才弹更新」的根因，这里把它修成极速：谁先有数据谁胜。
  static Future<Response> _fetchReleases() {
    final completer = Completer<Response>();
    var done = false;
    void settle(Response? r) {
      if (done) return; // 已有人胜出，忽略其余晚到结果
      if (r != null && !_isEmptyPayload(r)) {
        done = true;
        completer.complete(r);
      }
    }

    void fail() {
      if (done) return;
      done = true;
      completer.complete(
        Response(
          data: const <String, dynamic>{'message': 'releases fetch failed'},
          statusCode: -1,
          requestOptions: RequestOptions(path: Api.latestApp),
        ),
      );
    }

    var settled = 0;
    const total = 2;
    void onSettled(Response? r) {
      settle(r);
      settled++;
      // 两路都到齐且都是空：没有可用结果，按失败处理
      if (settled == total && !done) fail();
    }

    _safeFetchViaDio().then(
      onSettled,
      onError: (_) => onSettled(null),
    );
    _safeFetchDirect().then(
      onSettled,
      onError: (_) => onSettled(null),
    );
    return completer.future;
  }

  /// 路1：走 dio 主链路（HTTP/2 + 连接池）。任何异常都转为失败 Response，不抛出。
  /// 显式加 10s 超时：兼容移动网络与代理链路。
  static Future<Response?> _safeFetchViaDio() async {
    try {
      final options = Options(
        headers: {
          'user-agent': BrowserUa.mob,
          'accept': 'application/vnd.github+json',
        },
        extra: {'account': const NoAccount()},
      );
      final res = await Request()
          .get(Api.latestApp, options: options)
          .timeout(const Duration(seconds: 10));
      return res;
    } catch (e) {
      // Request().get 通常已把 DioException 转成 Map Response，这里兜住其余异常
      if (kDebugMode) debugPrint('update via dio failed: $e');
      return null;
    }
  }

  /// 路2：裸 HttpClient 直连（绕过本机解析代理与 HTTP/2 连接池）。异常自行吞掉。
  static Future<Response?> _safeFetchDirect() async {
    try {
      return await _fetchReleasesDirect().timeout(
        const Duration(seconds: 12),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('update direct failed: $e');
      return null;
    }
  }

  static bool _isEmptyPayload(Response res) =>
      res.data is Map || res.data == null || (res.data is List && res.data.isEmpty);

  /// 直连 GitHub（绕过本机解析代理与 HTTP/2 连接池）。
  static Future<Response> _fetchReleasesDirect() async {
    final uri = Uri.parse(Api.latestApp);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10)
      ..idleTimeout = const Duration(seconds: 5)
      // 关键：强制直连。main.dart 里给所有 HttpClient 都挂了 findProxy 指向
      // 本机代理，这里显式覆盖回 DIRECT，才能真的绕开那条链路。
      ..findProxy = ((_) => 'DIRECT');
    try {
      final req = await client.getUrl(uri).timeout(
        const Duration(seconds: 10),
      );
      req.headers
        ..set('user-agent', BrowserUa.mob)
        ..set('accept', 'application/vnd.github+json');
      final res = await req.close().timeout(const Duration(seconds: 15));
      if (res.statusCode != HttpStatus.ok) {
        return Response(
          data: <String, dynamic>{'message': 'http ${res.statusCode}'},
          statusCode: res.statusCode,
          requestOptions: RequestOptions(path: Api.latestApp),
        );
      }
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      return Response(
        data: json.decode(body),
        statusCode: res.statusCode,
        requestOptions: RequestOptions(path: Api.latestApp),
      );
    } catch (_) {
      return Response(
        data: const <String, dynamic>{'message': 'direct fetch failed'},
        statusCode: -1,
        requestOptions: RequestOptions(path: Api.latestApp),
      );
    } finally {
      client.close(force: true);
    }
  }

  /// 从 GitHub `/releases/latest` 的 302 Location 头解析稳定版标签。
  @visibleForTesting
  static String? parseTagFromRedirectLocation(String? location) {
    if (location == null || location.isEmpty) return null;
    final match = RegExp(r'/releases/tag/([^/?#]+)').firstMatch(location);
    if (match == null) return null;
    final raw = match.group(1);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Uri.decodeComponent(raw);
    } catch (_) {
      return raw;
    }
  }

  /// 免 REST API 配额兜底：并发请求 `github.com/.../releases/latest`（不跟随重定向），
  /// 从 `Location` 提取最新正式版 tag，并尝试拉取对应 tag 的 `.github/release-notes.md`
  /// 填充弹窗更新说明（零 REST API 配额）。
  static Future<Map<String, dynamic>?> _fetchLatestReleaseViaWebRedirect() {
    final completer = Completer<Map<String, dynamic>?>();
    var done = false;
    var settled = 0;
    const total = 2;

    void finishWithTag(String? tag) {
      if (done) return;
      if (tag != null && tag.isNotEmpty) {
        done = true;
        _fetchReleaseNotesForTag(tag).then(
          (notes) {
            completer.complete(<String, dynamic>{
              'tag_name': tag,
              'draft': false,
              'prerelease': tag.contains('-'),
              'body': notes,
              'html_url': '${Constants.sourceCodeUrl}/releases/tag/$tag',
              'assets': const <Map<String, dynamic>>[],
            });
          },
          onError: (_) {
            completer.complete(<String, dynamic>{
              'tag_name': tag,
              'draft': false,
              'prerelease': tag.contains('-'),
              'body': '',
              'html_url': '${Constants.sourceCodeUrl}/releases/tag/$tag',
              'assets': const <Map<String, dynamic>>[],
            });
          },
        );
        return;
      }
      settled++;
      if (settled == total && !done) {
        done = true;
        completer.complete(null);
      }
    }

    _fetchWebRedirectTagViaDio().then(
      finishWithTag,
      onError: (_) => finishWithTag(null),
    );
    _fetchWebRedirectTagDirect().then(
      finishWithTag,
      onError: (_) => finishWithTag(null),
    );
    return completer.future;
  }

  /// 免 REST API 配额拉取对应 tag 的 `.github/release-notes.md`（Dio/直连竞速，4s 超时）。
  static Future<String> _fetchReleaseNotesForTag(String tag) {
    final url =
        'https://raw.githubusercontent.com/SiqYin/PiliBabel/$tag/.github/release-notes.md';
    final completer = Completer<String>();
    var done = false;
    var settled = 0;
    const total = 2;

    void onResult(String? text) {
      if (done) return;
      if (text != null && text.trim().isNotEmpty) {
        done = true;
        completer.complete(text.trim());
        return;
      }
      settled++;
      if (settled == total && !done) {
        done = true;
        completer.complete('');
      }
    }

    Request.dio
        .get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            headers: {'user-agent': BrowserUa.mob},
            extra: {'account': const NoAccount()},
          ),
        )
        .timeout(const Duration(seconds: 4))
        .then(
          (res) => onResult(res.statusCode == HttpStatus.ok ? res.data : null),
          onError: (_) => onResult(null),
        );

    () async {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 4)
        ..idleTimeout = const Duration(seconds: 2)
        ..findProxy = ((_) => 'DIRECT');
      try {
        final req = await client
            .getUrl(Uri.parse(url))
            .timeout(const Duration(seconds: 4));
        req.headers.set('user-agent', BrowserUa.mob);
        final res = await req.close().timeout(const Duration(seconds: 4));
        if (res.statusCode != HttpStatus.ok) return null;
        return await res
            .transform(utf8.decoder)
            .join()
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        return null;
      } finally {
        client.close(force: true);
      }
    }().then(onResult, onError: (_) => onResult(null));

    return completer.future;
  }

  static Future<String?> _fetchWebRedirectTagViaDio() async {
    try {
      const url = '${Constants.sourceCodeUrl}/releases/latest';
      final res = await Request.dio
          .head(
            url,
            options: Options(
              followRedirects: false,
              validateStatus: (s) => s != null && s < 400,
              headers: {'user-agent': BrowserUa.mob},
              extra: {'account': const NoAccount()},
            ),
          )
          .timeout(const Duration(seconds: 8));
      return parseTagFromRedirectLocation(res.headers.value('location'));
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _fetchWebRedirectTagDirect() async {
    final uri = Uri.parse('${Constants.sourceCodeUrl}/releases/latest');
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..idleTimeout = const Duration(seconds: 5)
      ..findProxy = ((_) => 'DIRECT');
    try {
      final req = await client.headUrl(uri).timeout(
        const Duration(seconds: 8),
      );
      req
        ..followRedirects = false
        ..headers.set('user-agent', BrowserUa.mob);
      final res = await req.close().timeout(const Duration(seconds: 8));
      return parseTagFromRedirectLocation(res.headers.value('location'));
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// 从 GitHub Releases 列表中选出首个符合渠道策略的发布项。
  ///
  /// 除了 GitHub 的 `prerelease` / `draft` 标记外，只要 tag 含 `-`
  ///（如 `-beta.1`、`-alpha`、`-rc`）也会被视为预发布：即使某次 CI 漏标
  /// `prerelease: true`，稳定渠道用户也不会误收到测试版推送。
  static bool isPreReleaseEntry(dynamic entry) {
    if (entry is! Map) return true;
    if (entry['draft'] == true || entry['prerelease'] == true) return true;
    final tag = '${entry['tag_name'] ?? ''}';
    return tag.contains('-');
  }

  static dynamic selectLatestRelease(
    List releases, {
    required bool includePreRelease,
  }) {
    for (final entry in releases) {
      if (entry is! Map) continue;
      if (entry['draft'] == true) continue;
      if (includePreRelease || !isPreReleaseEntry(entry)) {
        return entry;
      }
    }
    return null;
  }

  /// 比较两个版本号字符串：返回 >0 表示 [a] 比 [b] 新，0 表示相同，<0 表示更旧；
  /// 任一侧解析不出数字段时返回 **null**（调用方据此退回时间戳判据）。
  ///
  /// - 先逐段比较数字部分（前缀 `v` 与 `+buildNumber` 不参与）；
  /// - 数字相同时识别语义化预发布标识（`dev`/`alpha`/`beta`/`preview`/`pre`/`rc`）：
  ///   正式版高于预发布（如 `v3.12.0` > `3.12.0-beta.7`），而 CI 给 Android 拼接的
  ///   commit 短哈希（如 `3.12.0-abc123456`）仍视作与 `v3.12.0` 相等（返回 `0`）。
  @visibleForTesting
  static int? compareVersion(String a, String b) {
    final va = _parseVersion(a);
    final vb = _parseVersion(b);
    if (va == null || vb == null) return null;
    final len = va.length > vb.length ? va.length : vb.length;
    for (var i = 0; i < len; i++) {
      final x = i < va.length ? va[i] : 0;
      final y = i < vb.length ? vb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    final pa = _parsePreReleaseQualifier(a);
    final pb = _parsePreReleaseQualifier(b);
    if (pa == null && pb == null) return 0;
    if (pa == null) return 1;
    if (pb == null) return -1;
    if (pa.$1 != pb.$1) return pa.$1.compareTo(pb.$1);
    return pa.$2.compareTo(pb.$2);
  }

  static int? _compareVersion(String a, String b) => compareVersion(a, b);

  static const Map<String, int> _preReleaseRanks = {
    'dev': 0,
    'alpha': 1,
    'beta': 2,
    'preview': 3,
    'pre': 4,
    'rc': 5,
  };

  static (int, int)? _parsePreReleaseQualifier(String src) {
    final match = RegExp(
      r'-(dev|alpha|beta|preview|pre|rc)(?:[.\-]?(\d+))?(?=$|[+\-])',
      caseSensitive: false,
    ).firstMatch(src);
    if (match == null) return null;
    final label = match.group(1)!.toLowerCase();
    final rank = _preReleaseRanks[label];
    if (rank == null) return null;
    final numPart = int.tryParse(match.group(2) ?? '') ?? 0;
    return (rank, numPart);
  }

  /// 从 `v3.3.6` / `3.3.6-abc123` / `3.3.6+6307` 里取出数字段 [3, 3, 6]。
  static List<int>? _parseVersion(String src) {
    final match = RegExp(r'(\d+(?:\.\d+)*)').firstMatch(src);
    if (match == null) return null;
    final parts = match.group(1)!.split('.');
    final out = <int>[];
    for (final part in parts) {
      final v = int.tryParse(part);
      if (v == null) return null;
      out.add(v);
    }
    return out.isEmpty ? null : out;
  }

  static Future<Map<String, dynamic>?> _findBestAsset(Map data) async {
    final List assets = data['assets'] ?? [];
    if (assets.isEmpty) return null;

    if (Platform.isAndroid) {
      final AndroidDeviceInfo androidInfo =
          await DeviceInfoPlugin().androidInfo;
      final List<String> abis = androidInfo.supportedAbis;
      for (final String abi in abis) {
        final asset = assets.firstWhereOrNull(
          (e) => e['name'].toString().toLowerCase().contains(abi.toLowerCase()),
        );
        if (asset != null) return asset;
      }
      // fallback to universal if available
      return assets.firstWhereOrNull(
        (e) => e['name'].toString().toLowerCase().contains('universal'),
      );
    }
    return null;
  }
}
