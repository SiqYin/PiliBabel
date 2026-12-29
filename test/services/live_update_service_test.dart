import 'package:PiliPlus/services/live_update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(LiveUpdateService.resetForTest);

  group('LiveUpdateService', () {
    test('computePercent handles bounds, overflow and zero total safely', () {
      expect(LiveUpdateService.computePercent(0, 0), 0);
      expect(LiveUpdateService.computePercent(50, 0), 0);
      expect(LiveUpdateService.computePercent(-10, 100), 0);
      expect(LiveUpdateService.computePercent(45, 100), 45);
      expect(LiveUpdateService.computePercent(120, 100), 100);
      expect(LiveUpdateService.computePercent(100, 100), 100);
    });

    test('throttles rapid download updates within 500ms and bypasses on terminal events', () async {
      final calls = <(String, Map<String, dynamic>)>[];
      var now = DateTime(2026, 12, 29, 12, 0, 0);
      LiveUpdateService.clock = () => now;
      LiveUpdateService.testInvoker = (method, args) async {
        calls.add((method, Map<String, dynamic>.from(args)));
        return true;
      };

      await LiveUpdateService.updateDownloadProgress(
        title: 'Demo',
        downloadedBytes: 10,
        totalBytes: 100,
        stageLabel: '正在缓存视频',
        queueRemaining: 2,
      );
      expect(calls.length, 1);
      expect(calls.last.$1, 'liveUpdateProgress');
      expect(calls.last.$2['shortText'], '10% · +2');
      expect(calls.last.$2['progress'], 10);

      // 100ms 后同阶段更新 → 节流丢弃
      now = now.add(const Duration(milliseconds: 100));
      await LiveUpdateService.updateDownloadProgress(
        title: 'Demo',
        downloadedBytes: 25,
        totalBytes: 100,
        stageLabel: '正在缓存视频',
        queueRemaining: 2,
      );
      expect(calls.length, 1);

      // 满 500ms 后正常放行
      now = now.add(const Duration(milliseconds: 450));
      await LiveUpdateService.updateDownloadProgress(
        title: 'Demo',
        downloadedBytes: 45,
        totalBytes: 100,
        stageLabel: '正在缓存视频',
        queueRemaining: 2,
      );
      expect(calls.length, 2);
      expect(calls.last.$2['progress'], 45);

      // 相同签名去重
      now = now.add(const Duration(seconds: 2));
      await LiveUpdateService.updateDownloadProgress(
        title: 'Demo',
        downloadedBytes: 45,
        totalBytes: 100,
        stageLabel: '正在缓存视频',
        queueRemaining: 2,
      );
      expect(calls.length, 2);

      // 阶段变化立即穿透节流
      await LiveUpdateService.updateDownloadProgress(
        title: 'Demo',
        downloadedBytes: 80,
        totalBytes: 100,
        stageLabel: '正在下载音频',
        queueRemaining: 0,
      );
      expect(calls.length, 3);
      expect(calls.last.$2['shortText'], '80%');

      // 完成态立即穿透节流并清理状态
      await LiveUpdateService.completeDownload(title: 'Demo');
      expect(calls.length, 4);
      expect(calls.last.$1, 'liveUpdateComplete');
      expect(calls.last.$2['subtitle'], '下载完成');
    });

    test('emits subtitle translating/verifying/complete/cancelAll events', () async {
      final calls = <(String, Map<String, dynamic>)>[];
      var now = DateTime(2026, 12, 29, 12, 0, 0);
      LiveUpdateService.clock = () => now;
      LiveUpdateService.testInvoker = (method, args) async {
        calls.add((method, Map<String, dynamic>.from(args)));
        return true;
      };

      await LiveUpdateService.updateSubtitleProgress(
        title: 'Sub Demo',
        progress: 0.42,
      );
      expect(calls.length, 1);
      expect(calls.last.$2['taskKey'], 'subtitle');
      expect(calls.last.$2['subtitle'], '字幕翻译中 · 42%');
      expect(calls.last.$2['shortText'], '42%');

      // 切换为校验阶段立即发送
      await LiveUpdateService.updateSubtitleProgress(
        title: 'Sub Demo',
        progress: 0.9,
        verifying: true,
      );
      expect(calls.length, 2);
      expect(calls.last.$2['subtitle'], '校验字幕中 · 90%');

      await LiveUpdateService.completeSubtitle(title: 'Sub Demo', failed: true);
      expect(calls.length, 3);
      expect(calls.last.$1, 'liveUpdateComplete');
      expect(calls.last.$2['subtitle'], '字幕翻译失败');

      await LiveUpdateService.cancelSubtitle();
      expect(calls.length, 4);
      expect(calls.last.$1, 'liveUpdateCancel');

      await LiveUpdateService.cancelAll();
      expect(calls.length, 5);
      expect(calls.last.$1, 'liveUpdateCancelAll');
    });
  });
}
