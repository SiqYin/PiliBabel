import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// 供 [BuiltinModelCircuitBreaker.isTransientServerError] 读取 HTTP 状态码，
/// 避免 `translate_provider.dart` 反向依赖 `ai_chat_service.dart` / 术语表。
abstract interface class HasHttpStatusCode {
  int? get statusCode;
}

/// 翻译引擎。
///
/// 两个引擎**共用同一份目标语言清单**（见 `app_language.dart`），差异只在
/// 「清单内的语言质量有官方保证」这条提示上，不在「能不能选」。
///
/// * [builtin]：B 站官方开源的 Index-Translate 免费公网接口。**无需密钥**，
///   装完即可翻译 —— 所有用户的默认值（含从旧版本升级上来的用户，见下）。
/// * [custom]：用户自填的 OpenAI 兼容接口（base URL / 密钥 / 模型）。
///
/// **升级行为**：provider 的默认值就是 [builtin]，所以从 0.3.x 升级到 1.0 的用户
/// 会自动切到官方模型；而他们原先填的 `uiTranslateApiUrl / ApiKey / Model`
/// **原样保留、不会被覆盖**，随时切回 [custom] 即可继续用。
enum TranslateProvider {
  builtin('B站官方模型'),
  custom('自备 API'),
  ;

  final String desc;

  const TranslateProvider(this.desc);

  /// 由枚举名反查。缺省（含旧版本存档里没有这个键）一律 [builtin]。
  static TranslateProvider fromName(String? name) {
    for (final e in values) {
      if (e.name == name) {
        return e;
      }
    }
    return TranslateProvider.builtin;
  }
}

/// 内置官方翻译模型档位。
///
/// * [auto]（默认）：冷启动立即使用实测最稳最快的 `Index-Translate-2B`，
///   后台异步低开销探测 `35B-A3B / 9B`；仅当高档模型在 8s 内健康响应时才提升，
///   连续 2 次瞬时服务端故障/超时立即熔断回 `2B`。
/// * [fast2b] / [balanced9b] / [quality35b]：手动锁定指定档位，不自动切换。
enum BuiltinTranslateModel {
  auto('自动（极速优先 / 智能降级）'),
  fast2b('极速稳定（Index-Translate-2B）'),
  balanced9b('均衡（Index-Translate-9B）'),
  quality35b('高质量（Index-Translate-35B-A3B）'),
  ;

  final String desc;

  const BuiltinTranslateModel(this.desc);

  /// 锁定档位对应的模型 ID；[auto] 返回 null。
  String? get fixedModelId => switch (this) {
    BuiltinTranslateModel.auto => null,
    BuiltinTranslateModel.fast2b => BuiltinTranslate.model2b,
    BuiltinTranslateModel.balanced9b => BuiltinTranslate.model9b,
    BuiltinTranslateModel.quality35b => BuiltinTranslate.model35b,
  };

  static BuiltinTranslateModel fromName(String? name) {
    for (final e in values) {
      if (e.name == name) {
        return e;
      }
    }
    return BuiltinTranslateModel.auto;
  }
}

/// 内置引擎的固定配置：B 站官方免费公网推理接口，完全兼容 OpenAI 规范，
/// **不需要 API Key**（`call_api.py` 官方示例同样不带头）。
abstract final class BuiltinTranslate {
  static const String apiUrl = 'https://index-translate.bilibili.com/v1';
  static const String model2b = 'Index-Translate-2B';
  static const String model9b = 'Index-Translate-9B';
  static const String model35b = 'Index-Translate-35B-A3B';
  static const String defaultFallbackModel = model2b;

  /// 兼容既有引用的默认模型常量（与 [BuiltinTranslateModel.auto] 冷启动一致）。
  static const String model = defaultFallbackModel;
  static const String apiKey = '';
}

/// 内置模型会话级熔断器与高档探活控制器（纯 Dart，可独立单测）。
class BuiltinModelCircuitBreaker {
  BuiltinModelCircuitBreaker({
    DateTime Function()? now,
    this.cooldown = defaultCooldown,
    this.failureThreshold = defaultFailureThreshold,
  }) : _now = now ?? DateTime.now;

  static const int defaultFailureThreshold = 2;
  static const Duration defaultCooldown = Duration(minutes: 10);
  static const Duration defaultProbeTimeout = Duration(seconds: 8);

  /// 高档模型探测优先级：先试 35B，再试 9B；全部不可用时保持 2B。
  static const List<String> preferredOrder = [
    BuiltinTranslate.model35b,
    BuiltinTranslate.model9b,
  ];

  final DateTime Function() _now;
  final Duration cooldown;
  final int failureThreshold;

  String _activeAutoModel = BuiltinTranslate.defaultFallbackModel;
  final Map<String, int> _consecutiveFailures = <String, int>{};
  final Map<String, DateTime> _openUntil = <String, DateTime>{};
  DateTime? _lastProbeAttemptAt;
  bool _probing = false;

  String get activeAutoModel => _activeAutoModel;
  bool get isProbing => _probing;

  /// 按用户档位解析实际要请求的模型 ID。
  String resolveModel(BuiltinTranslateModel pref) =>
      pref.fixedModelId ?? _activeAutoModel;

  /// 指定高档模型当前是否处于熔断冷却期。
  bool isOpen(String modelId) {
    final until = _openUntil[modelId];
    if (until == null) return false;
    if (!_now().isBefore(until)) {
      _openUntil.remove(modelId);
      return false;
    }
    return true;
  }

  /// 是否允许在后台发起一轮高档模型探活。
  bool canProbeNow() {
    if (_probing) return false;
    if (_activeAutoModel == preferredOrder.first) return false;
    final last = _lastProbeAttemptAt;
    if (last != null && _now().difference(last) < cooldown) return false;
    return true;
  }

  void recordSuccess(String modelId) {
    _consecutiveFailures.remove(modelId);
    _openUntil.remove(modelId);
  }

  /// 记录一次瞬时服务端失败。
  ///
  /// 兜底模型 [BuiltinTranslate.defaultFallbackModel] 自身不熔断；
  /// 高档模型连续失败达到 [failureThreshold] 次时熔断 [cooldown]，
  /// 并将 [_activeAutoModel] 降级回 [BuiltinTranslate.defaultFallbackModel]。
  ({bool demoted, String activeModel}) recordFailure(String modelId) {
    if (modelId == BuiltinTranslate.defaultFallbackModel) {
      return (demoted: false, activeModel: _activeAutoModel);
    }
    final count = (_consecutiveFailures[modelId] ?? 0) + 1;
    if (count >= failureThreshold) {
      _consecutiveFailures.remove(modelId);
      _openUntil[modelId] = _now().add(cooldown);
      if (_activeAutoModel == modelId) {
        _activeAutoModel = BuiltinTranslate.defaultFallbackModel;
        return (demoted: true, activeModel: _activeAutoModel);
      }
      return (demoted: false, activeModel: _activeAutoModel);
    }
    _consecutiveFailures[modelId] = count;
    return (demoted: false, activeModel: _activeAutoModel);
  }

  /// 非阻塞探测高档模型：仅当探测在 [timeout] 内返回 true 才提升当前活跃模型。
  Future<String> probePreferredModel(
    Future<bool> Function(String modelId, Duration timeout) probeFn, {
    Duration timeout = defaultProbeTimeout,
    bool force = false,
  }) async {
    if (_probing) return _activeAutoModel;
    if (!force && !canProbeNow()) return _activeAutoModel;
    _probing = true;
    _lastProbeAttemptAt = _now();
    try {
      for (final candidate in preferredOrder) {
        if (candidate == _activeAutoModel) break;
        if (!force && isOpen(candidate)) continue;
        var ok = false;
        try {
          ok = await probeFn(candidate, timeout);
        } catch (_) {
          ok = false;
        }
        if (ok) {
          recordSuccess(candidate);
          _activeAutoModel = candidate;
          return _activeAutoModel;
        }
        _consecutiveFailures.remove(candidate);
        _openUntil[candidate] = _now().add(cooldown);
      }
    } finally {
      _probing = false;
    }
    return _activeAutoModel;
  }

  void reset() {
    _consecutiveFailures.clear();
    _openUntil.clear();
    _lastProbeAttemptAt = null;
    _activeAutoModel = BuiltinTranslate.defaultFallbackModel;
  }

  /// 判断异常是否属于「服务端/链路瞬时故障」（只有这类故障才允许触发熔断降级）。
  static bool isTransientServerError(Object error) {
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.cancel => false,
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => true,
        DioExceptionType.badResponse => _isTransientStatus(
          error.response?.statusCode,
        ),
        _ => false,
      };
    }
    if (error is FormatException || error is StateError) return false;
    if (error is TimeoutException ||
        error is SocketException ||
        error is HttpException) {
      return true;
    }
    if (error is HasHttpStatusCode) {
      final code = error.statusCode;
      if (code != null) return _isTransientStatus(code);
      final msg = error.toString().toLowerCase();
      if (msg.contains('已取消') || msg.contains('cancel')) return false;
      return true;
    }
    return false;
  }

  static bool _isTransientStatus(int? code) {
    if (code == null) return false;
    return code == 408 || code == 429 || code >= 500;
  }
}
