import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/services/ui_translate/subtitle_translation_proxy.dart';
import 'package:PiliPlus/services/ui_translate/translate_provider.dart'
    show HasHttpStatusCode;
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:socks5_proxy/socks_client.dart';

/// AI 接口请求异常，toString 输出带实际请求地址的用户可读文案
class AiApiException implements Exception, HasHttpStatusCode {
  final String url;
  @override
  final int? statusCode;
  final String detail;

  AiApiException({required this.url, this.statusCode, required this.detail});

  @override
  String toString() =>
      '请求 $url 出错'
      '${statusCode != null ? '（HTTP $statusCode）' : ''}'
      '：$detail';
}

class AiPromptTemplate {
  String name;
  String prompt;

  AiPromptTemplate({required this.name, required this.prompt});

  Map<String, dynamic> toJson() => {'name': name, 'prompt': prompt};

  factory AiPromptTemplate.fromJson(Map<String, dynamic> json) =>
      AiPromptTemplate(name: json['name'] ?? '', prompt: json['prompt'] ?? '');
}

/// 流式请求的连接池隔离等级：
/// - [interactive]：界面可见文本、搜索词、AI 对话（独立 12 连接池，低延迟优先）；
/// - [background]：字幕与弹幕批量预翻译（独立 6 连接池，与界面翻译物理隔离，
///   连接错误重置时也互不干扰）。
enum AiStreamPool { interactive, background }

class AiChatService {
  static Dio? _sharedInteractiveDio;
  static Dio? _sharedBackgroundDio;
  // 应用生命周期内的全局网络变化监听，用于在切网时重建连接池。
  // ignore: cancel_subscriptions
  static StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  /// 直连流式请求共享 Keep-Alive 客户端，避免逐条翻译重复 TCP+TLS 握手。
  /// 每条请求的超时通过局部 [Options] 传入，绝不改写共享 `client.options`。
  static Dio _getSharedStreamClient([
    AiStreamPool pool = AiStreamPool.interactive,
  ]) {
    final isBackground = pool == AiStreamPool.background;
    final existing = isBackground
        ? _sharedBackgroundDio
        : _sharedInteractiveDio;
    if (existing != null) return existing;
    final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15)))
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => HttpClient()
          ..connectionTimeout = const Duration(seconds: 15)
          ..idleTimeout = const Duration(seconds: 30)
          ..maxConnectionsPerHost = isBackground ? 6 : 12,
      );
    if (isBackground) {
      _sharedBackgroundDio = dio;
    } else {
      _sharedInteractiveDio = dio;
    }
    if (_connectivitySub == null) {
      try {
        _connectivitySub = Connectivity().onConnectivityChanged.listen((_) {
          resetStreamClient();
        });
      } catch (_) {
        // 无平台通道（如纯单元测试环境）下跳过网络变化监听。
      }
    }
    return dio;
  }

  /// 关闭并重建直连流式连接池（传 null 时同时重建交互池与后台池）。
  static void resetStreamClient([AiStreamPool? pool]) {
    if (pool == null || pool == AiStreamPool.interactive) {
      final old = _sharedInteractiveDio;
      _sharedInteractiveDio = null;
      if (old != null) old.close(force: true);
    }
    if (pool == null || pool == AiStreamPool.background) {
      final old = _sharedBackgroundDio;
      _sharedBackgroundDio = null;
      if (old != null) old.close(force: true);
    }
  }

  static Dio _subtitleProxyClient(SubtitleTranslationProxy proxy) {
    final httpClient = HttpClient()..idleTimeout = const Duration(seconds: 15);
    if (proxy.type == SubtitleTranslationProxyType.http) {
      httpClient.findProxy = (_) => 'PROXY ${proxy.host}:${proxy.port}';
      if (proxy.username != null && proxy.password != null) {
        httpClient.authenticateProxy = (host, port, scheme, realm) async {
          httpClient.addProxyCredentials(
            host,
            port,
            realm ?? '',
            HttpClientBasicCredentials(proxy.username!, proxy.password!),
          );
          return true;
        };
      }
    } else {
      SocksTCPClient.assignToHttpClient(
        httpClient,
        [
          ProxySettings(
            InternetAddress(proxy.host),
            proxy.port,
            username: proxy.username,
            password: proxy.password,
          ),
        ],
      );
    }
    return Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () => httpClient,
      );
  }

  static Options _options({Duration? receiveTimeout, String? apiKey}) {
    final key = apiKey ?? Pref.aiApiKey;
    final timeout = receiveTimeout ?? const Duration(seconds: 60);
    return Options(
      headers: {
        'Content-Type': 'application/json',
        if (key.isNotEmpty) 'Authorization': 'Bearer $key',
      },
      sendTimeout: timeout,
      receiveTimeout: timeout,
    );
  }

  /// 版本路径由用户填写，不自动拼接（各服务商版本段不同：
  /// /v1、/v1beta/openai、/api/v3 等），仅补全 /models、/chat/completions。
  /// 传入 [url] 时基于该地址（供界面翻译使用独立接口），否则用视频总结地址。
  static String _baseUrl([String? url]) {
    var u = (url ?? Pref.aiApiUrl).trimRight();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// 是否已配置可用的自定义 OpenAI 兼容 API（接口地址与模型均非空）。
  static bool get isCustomApiConfigured {
    try {
      return Pref.aiApiUrl.trim().isNotEmpty && Pref.aiModel.trim().isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static String _snippet(String s, [int max = 300]) {
    s = s.trim();
    return s.length <= max ? s : '${s.substring(0, max)}…';
  }

  /// 提取错误响应的可读信息：优先 OpenAI 风格 error.message，否则返回原文
  static Future<String> _responseText(Response? response) async {
    dynamic data = response?.data;
    if (data is ResponseBody) {
      try {
        data = await utf8.decodeStream(data.stream);
      } catch (_) {
        return '';
      }
    }
    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (_) {
        return data;
      }
    }
    if (data is Map) {
      final err = data['error'];
      if (err is Map && err['message'] != null) {
        return err['message'].toString();
      }
      if (err != null) return err.toString();
      if (data['message'] != null) return data['message'].toString();
      return jsonEncode(data);
    }
    return data?.toString() ?? '';
  }

  /// 记录到错误日志（设置-关于-错误日志，受"启用日志"开关控制）后返回原异常
  static AiApiException _logged(AiApiException ex, [StackTrace? stackTrace]) {
    logger.e('AI 请求失败', error: ex, stackTrace: stackTrace);
    return ex;
  }

  /// 将 Dio 异常翻译为带实际请求地址的 [AiApiException]
  static Future<AiApiException> _requestError(
    String url,
    DioException e,
  ) async {
    String detail;
    if (e.type == DioExceptionType.badResponse) {
      detail = _snippet(await _responseText(e.response));
      if (detail.isEmpty) detail = uiTx('服务器返回错误');
    } else {
      detail = switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => uiTx('连接超时'),
        DioExceptionType.badCertificate => uiTx('证书校验失败'),
        DioExceptionType.cancel => uiTx('请求已取消'),
        _ => uiTxP('无法连接（{0}）', [e.message ?? e.error ?? e.type.name]),
      };
    }
    return _logged(
      AiApiException(
        url: url,
        statusCode: e.response?.statusCode,
        detail: detail,
      ),
      e.stackTrace,
    );
  }

  /// Fetch model list from {base}/models
  static Future<List<String>> fetchModels({
    String? apiUrl,
    String? apiKey,
  }) async {
    final baseUrl = _baseUrl(apiUrl);
    if (baseUrl.isEmpty) throw Exception(uiTx('请先配置 API 地址'));
    final url = '$baseUrl/models';
    final Response res;
    try {
      res = await Dio().get(
        url,
        options: _options(
          receiveTimeout: const Duration(seconds: 30),
          apiKey: apiKey,
        ),
      );
    } on DioException catch (e) {
      throw await _requestError(url, e);
    }
    final data = res.data;
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => e['id']?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    throw _logged(
      AiApiException(
        url: url,
        statusCode: res.statusCode,
        detail:
            '响应不是模型列表，请检查接口地址与版本路径'
            '${data == null ? '' : '（${_snippet(data.toString(), 200)}）'}',
      ),
    );
  }

  /// 非流式一次性补全，返回完整文本。供界面翻译等需要整段结果的场景使用。
  static Future<String> complete(
    List<Map<String, String>> messages, {
    String? model,
    Duration? receiveTimeout,
  }) async {
    final baseUrl = _baseUrl();
    if (baseUrl.isEmpty) throw Exception(uiTx('请先配置 API 地址'));
    final useModel = model ?? Pref.aiModel;
    if (useModel.isEmpty) throw Exception('请先选择模型');

    final url = '$baseUrl/chat/completions';
    final Response res;
    try {
      res = await Dio().post(
        url,
        data: jsonEncode({
          'model': useModel,
          'messages': messages,
          'stream': false,
        }),
        options: _options(
          receiveTimeout: receiveTimeout ?? const Duration(seconds: 120),
        ),
      );
    } on DioException catch (e) {
      throw await _requestError(url, e);
    }

    final data = res.data;
    if (data is Map) {
      final choices = data['choices'];
      if (choices is List && choices.isNotEmpty) {
        final message = choices[0]['message'];
        if (message is Map && message['content'] is String) {
          return message['content'] as String;
        }
      }
      throw _logged(
        AiApiException(
          url: url,
          statusCode: res.statusCode,
          detail:
              '响应格式异常，未找到 choices[0].message.content'
              '（${_snippet(data.toString(), 200)}）',
        ),
      );
    }
    throw _logged(
      AiApiException(
        url: url,
        statusCode: res.statusCode,
        detail: '响应不是 JSON 对象，请检查接口地址与版本路径',
      ),
    );
  }

  /// Stream chat completion from {base}/chat/completions
  /// Returns a stream of content strings (each token/chunk)
  static Stream<String> streamChat({
    required List<Map<String, String>> messages,
    String? model,
    Map<String, dynamic>? extraBody,
    String? apiUrl,
    String? apiKey,
    Duration? receiveTimeout,
    SubtitleTranslationProxy? subtitleProxy,
    CancelToken? cancelToken,
    AiStreamPool pool = AiStreamPool.interactive,
  }) async* {
    final baseUrl = _baseUrl(apiUrl);
    if (baseUrl.isEmpty) throw Exception(uiTx('请先配置 API 地址'));
    final useModel = model ?? Pref.aiModel;
    if (useModel.isEmpty) throw Exception('请先选择模型');

    final url = '$baseUrl/chat/completions';
    final requestTimeout = receiveTimeout ?? const Duration(minutes: 10);
    final opts = _options(
      receiveTimeout: requestTimeout,
      apiKey: apiKey,
    )..responseType = ResponseType.stream;
    final useShared = subtitleProxy == null;
    final client = useShared
        ? _getSharedStreamClient(pool)
        : _subtitleProxyClient(subtitleProxy);
    if (!useShared) {
      client.options
        ..connectTimeout = requestTimeout
        ..sendTimeout = requestTimeout
        ..receiveTimeout = requestTimeout;
    }

    Response<ResponseBody> response;
    try {
      response = await client.post<ResponseBody>(
        url,
        data: jsonEncode({
          'model': useModel,
          'messages': messages,
          'stream': true,
          ...?extraBody,
        }),
        options: opts,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (useShared) {
        if (e.type == DioExceptionType.connectionError ||
            e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          resetStreamClient(pool);
        }
      } else {
        client.close(force: true);
      }
      throw await _requestError(url, e);
    }

    try {
      final stream = response.data!.stream;

      // 记录是否出现过 SSE data 行：200 但响应不是 SSE（如填错地址时服务器
      // 返回 HTML 页面或完整 JSON）会静默产出空回复，需在流结束后报错
      var sawData = false;
      final nonSse = StringBuffer();
      await for (final line
          in stream
              .cast<List<int>>()
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        if (!trimmed.startsWith('data:')) {
          if (!sawData && nonSse.length < 300) nonSse.writeln(trimmed);
          continue;
        }
        sawData = true;
        final data = trimmed.replaceFirst('data:', '').trim();
        if (data == '[DONE]') return;
        if (data.isEmpty) continue;
        try {
          final json = jsonDecode(data) as Map<String, dynamic>;
          final choices = json['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            final delta = choices[0]['delta'] as Map<String, dynamic>?;
            final content = delta?['content'] as String?;
            if (content != null) {
              yield content;
            }
          }
        } catch (e) {
          if (kDebugMode) debugPrint('SSE parse error: $e');
        }
      }
      if (!sawData) {
        final contentType = response.headers.value(Headers.contentTypeHeader);
        throw _logged(
          AiApiException(
            url: url,
            statusCode: response.statusCode,
            detail:
                '未返回流式响应，请检查接口地址与版本路径'
                '${contentType == null ? '' : '（content-type: $contentType）'}'
                '${nonSse.isEmpty ? '' : '：${_snippet(nonSse.toString())}'}',
          ),
        );
      }
    } on DioException catch (e) {
      if (useShared &&
          (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout)) {
        resetStreamClient(pool);
      }
      throw await _requestError(url, e);
    } finally {
      if (!useShared) client.close(force: true);
    }
  }

  // --- Template CRUD ---

  static final List<AiPromptTemplate> defaultTemplates = [
    AiPromptTemplate(
      name: '概貌总结',
      prompt:
          '请对这个视频内容进行概貌总结。考虑到视频可能较长，请避免过度省略。\n'
          '要求：\n'
          '1. 【核心主旨】用 1-2 句话精准概括视频的核心价值与主题。\n'
          '2. 【高光时刻】列出 3-5 个最具争议、最有趣或最重要的核心观点。\n'
          '3. 【时间线速览】按时间顺序，提供一个简明的目录式大纲，每个条目必须以时间戳 `[mm:ss]` 开头。\n'
          '4. 结构必须极其清晰，便于用户在 10 秒内判断是否值得观看全片。',
    ),
    AiPromptTemplate(
      name: '详细分析',
      prompt:
          '请对这个视频进行极具深度的拆解分析。请克服长文本的省略倾向，尽可能保留具体细节、案例和逻辑推演。\n'
          '要求：\n'
          '1. 【结构脉络】根据视频的话题转换，将其划分为几个清晰的章节，每个章节必须标明时间跨度（如 `[01:00] - [15:30]`）。\n'
          '2. 【深度提取】在每个章节下，详细阐述其核心观点、使用的论据（如有案例请务必写出）。\n'
          '3. 【内在逻辑】分析各章节之间的关联，说明主讲人是如何一步步推导结论的。\n'
          '4. 【精粹总结】在末尾给出该视频的最终结论或可执行的启示。\n'
          '注意：全程必须高频使用 `[mm:ss]` 时间戳进行锚定，以便我随时点击溯源。',
    ),
  ];

  static List<AiPromptTemplate> getTemplates() {
    final raw = Pref.aiPromptTemplates;
    if (raw.isEmpty) return defaultTemplates;
    try {
      final list = jsonDecode(raw) as List;
      var templates = list
          .map((e) => AiPromptTemplate.fromJson(e as Map<String, dynamic>))
          .toList();
      var changed = false;
      // Remove deprecated templates
      final beforeRemove = templates.length;
      templates.removeWhere((t) => t.name == '准备问答');
      if (templates.length != beforeRemove) changed = true;
      // Sync default templates: add missing, update changed content
      final defaultMap = {for (final t in defaultTemplates) t.name: t};
      for (var i = 0; i < templates.length; i++) {
        final defaultT = defaultMap[templates[i].name];
        if (defaultT != null && templates[i].prompt != defaultT.prompt) {
          templates[i] = defaultT;
          changed = true;
        }
      }
      final existingNames = templates.map((e) => e.name).toSet();
      for (final t in defaultTemplates) {
        if (!existingNames.contains(t.name)) {
          templates.add(t);
          changed = true;
        }
      }
      if (changed) saveTemplates(templates);
      return templates;
    } catch (_) {
      return defaultTemplates;
    }
  }

  static void saveTemplates(List<AiPromptTemplate> templates) {
    Pref.aiPromptTemplates = jsonEncode(
      templates.map((e) => e.toJson()).toList(),
    );
  }
}
