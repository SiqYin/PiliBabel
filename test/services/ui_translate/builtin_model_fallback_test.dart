import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/services/ui_translate/translate_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeHttpError implements Exception, HasHttpStatusCode {
  _FakeHttpError(this.statusCode, [this.message = 'err']);
  @override
  final int? statusCode;
  final String message;

  @override
  String toString() => message;
}

void main() {
  group('BuiltinTranslateModel', () {
    test('缺省与未知值回退到 auto', () {
      expect(BuiltinTranslateModel.fromName(null), BuiltinTranslateModel.auto);
      expect(BuiltinTranslateModel.fromName(''), BuiltinTranslateModel.auto);
      expect(
        BuiltinTranslateModel.fromName('unknown_tier'),
        BuiltinTranslateModel.auto,
      );
    });

    test('fixedModelId 映射准确', () {
      expect(BuiltinTranslateModel.auto.fixedModelId, isNull);
      expect(
        BuiltinTranslateModel.fast2b.fixedModelId,
        BuiltinTranslate.model2b,
      );
      expect(
        BuiltinTranslateModel.balanced9b.fixedModelId,
        BuiltinTranslate.model9b,
      );
      expect(
        BuiltinTranslateModel.quality35b.fixedModelId,
        BuiltinTranslate.model35b,
      );
    });
  });

  group('BuiltinModelCircuitBreaker', () {
    test('auto 模式冷启动立即使用 Index-Translate-2B', () {
      final breaker = BuiltinModelCircuitBreaker();
      expect(
        breaker.resolveModel(BuiltinTranslateModel.auto),
        BuiltinTranslate.model2b,
      );
    });

    test('高档探活成功才提升，连续 2 次瞬时故障熔断回 2B', () async {
      var clock = DateTime(2026, 12, 24, 15, 0, 0);
      final breaker = BuiltinModelCircuitBreaker(now: () => clock);

      // 35B 失败、9B 成功 → 提升到 9B
      final promoted = await breaker.probePreferredModel(
        (id, _) async => id == BuiltinTranslate.model9b,
      );
      expect(promoted, BuiltinTranslate.model9b);
      expect(
        breaker.resolveModel(BuiltinTranslateModel.auto),
        BuiltinTranslate.model9b,
      );

      // 第 1 次瞬时故障：尚未达到阈值 2
      final f1 = breaker.recordFailure(BuiltinTranslate.model9b);
      expect(f1.demoted, isFalse);
      expect(f1.activeModel, BuiltinTranslate.model9b);

      // 第 2 次瞬时故障：熔断并自动降级回 2B
      final f2 = breaker.recordFailure(BuiltinTranslate.model9b);
      expect(f2.demoted, isTrue);
      expect(f2.activeModel, BuiltinTranslate.model2b);
      expect(breaker.isOpen(BuiltinTranslate.model9b), isTrue);

      // 冷却期（10 分钟）内不允许重复探测
      expect(breaker.canProbeNow(), isFalse);
      clock = clock.add(const Duration(minutes: 10));
      expect(breaker.canProbeNow(), isTrue);
      expect(breaker.isOpen(BuiltinTranslate.model9b), isFalse);

      // 冷却期满后再次探活成功 → 重新提升至 35B
      final promoted35 = await breaker.probePreferredModel(
        (id, _) async => id == BuiltinTranslate.model35b,
      );
      expect(promoted35, BuiltinTranslate.model35b);
    });

    test('兜底 2B 本身永不熔断', () {
      final breaker = BuiltinModelCircuitBreaker();
      for (var i = 0; i < 5; i++) {
        final res = breaker.recordFailure(BuiltinTranslate.model2b);
        expect(res.demoted, isFalse);
        expect(res.activeModel, BuiltinTranslate.model2b);
      }
      expect(breaker.isOpen(BuiltinTranslate.model2b), isFalse);
    });

    test('手动锁定档位不受熔断漂移影响', () {
      final breaker = BuiltinModelCircuitBreaker()
        ..recordFailure(BuiltinTranslate.model35b)
        ..recordFailure(BuiltinTranslate.model35b);
      expect(breaker.isOpen(BuiltinTranslate.model35b), isTrue);
      expect(
        breaker.resolveModel(BuiltinTranslateModel.quality35b),
        BuiltinTranslate.model35b,
      );
      expect(
        breaker.resolveModel(BuiltinTranslateModel.balanced9b),
        BuiltinTranslate.model9b,
      );
    });

    test('isTransientServerError 异常分类矩阵', () {
      final req = RequestOptions(path: '/v1/chat/completions');
      // 瞬时故障 -> true
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          TimeoutException('timed out'),
        ),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          const SocketException('reset'),
        ),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          const HttpException('closed'),
        ),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          DioException.receiveTimeout(timeout: const Duration(seconds: 25), requestOptions: req),
        ),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          DioException.badResponse(
            statusCode: 504,
            requestOptions: req,
            response: Response(requestOptions: req, statusCode: 504),
          ),
        ),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(429)),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(408)),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(502)),
        isTrue,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          _FakeHttpError(null, '无法连接'),
        ),
        isTrue,
      );

      // 非瞬时故障 -> false
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          DioException.requestCancelled(requestOptions: req, reason: 'watchdog'),
        ),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          _FakeHttpError(null, '请求已取消'),
        ),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          const FormatException('bad json'),
        ),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(
          StateError('disabled'),
        ),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(400)),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(401)),
        isFalse,
      );
      expect(
        BuiltinModelCircuitBreaker.isTransientServerError(_FakeHttpError(404)),
        isFalse,
      );
    });
  });
}
