import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/services/ui_translate/subtitle_text_quality.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_job.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter_test/flutter_test.dart';

List<SubtitleCue> _makeCues(int count) => [
  for (var i = 0; i < count; i++)
    SubtitleCue(
      '00:${(i ~/ 60).toString().padLeft(2, '0')}:${(i % 60).toString().padLeft(2, '0')}.000',
      '00:${((i + 1) ~/ 60).toString().padLeft(2, '0')}:${((i + 1) % 60).toString().padLeft(2, '0')}.000',
      '第$i句内容',
    ),
];

void main() {
  late Directory cacheDir;

  setUp(() async {
    cacheDir = await Directory.systemTemp.createTemp('pili_sub_speedup_');
  });

  tearDown(() async {
    if (cacheDir.existsSync()) {
      await cacheDir.delete(recursive: true);
    }
  });

  test(
    'initialChunkSize splits only chunk 0 into [0, 8) and covers playhead immediately after first micro-chunk',
    () async {
      final cues = _makeCues(45);
      final callSizes = <int>[];
      final blockSecond = Completer<void>();
      var sawPlayheadCoveredBeforeSecondFinished = false;
      var callIndex = 0;

      final job = SubtitleTranslationJob(
        cues: cues,
        chunkSize: 20,
        initialChunkSize: 8,
        concurrency: 1,
        contextOverlap: 0,
        positionSeconds: 0,
        targetLanguage: 'vi',
        cacheKey: 'speedup-start',
        cacheDirectory: cacheDir.path,
        retryDelay: Duration.zero,
        translate: (lines) async {
          final currentCall = callIndex++;
          callSizes.add(lines.length);
          if (currentCall == 1) {
            await blockSecond.future;
          }
          return [
            for (final line in lines)
              'Bản dịch câu ${RegExp(r'\d+').firstMatch(line)?.group(0) ?? ''}',
          ];
        },
        onUpdate: (vtt, progress) {
          if (progress.completedChunks == 1 &&
              progress.currentPositionCovered) {
            sawPlayheadCoveredBeforeSecondFinished = true;
            if (!blockSecond.isCompleted) blockSecond.complete();
          }
        },
      );

      expect(job.chunkRanges, [
        (start: 0, end: 8),
        (start: 8, end: 20),
        (start: 20, end: 40),
        (start: 40, end: 45),
      ]);

      await job.run().timeout(const Duration(seconds: 10));
      expect(callSizes, [8, 12, 20, 5]);
      expect(sawPlayheadCoveredBeforeSecondFinished, isTrue);
    },
  );

  test(
    'mid-video seek anchor splits only the anchor block and prioritizes its overlap and micro-chunk',
    () async {
      final cues = _makeCues(45);
      final requestedFirstTexts = <String>[];

      final job = SubtitleTranslationJob(
        cues: cues,
        chunkSize: 20,
        initialChunkSize: 8,
        concurrency: 1,
        contextOverlap: 4,
        positionSeconds: 25,
        targetLanguage: 'vi',
        cacheKey: 'speedup-seek',
        cacheDirectory: cacheDir.path,
        retryDelay: Duration.zero,
        translate: (lines) async {
          requestedFirstTexts.add(lines.first);
          return [
            for (final line in lines)
              'Bản dịch câu ${RegExp(r'\d+').firstMatch(line)?.group(0) ?? ''}',
          ];
        },
        onUpdate: (_, _) {},
      );

      expect(job.chunkRanges, [
        (start: 0, end: 20),
        (start: 20, end: 25),
        (start: 25, end: 33),
        (start: 33, end: 40),
        (start: 40, end: 45),
      ]);

      await job.run().timeout(const Duration(seconds: 10));
      expect(requestedFirstTexts.take(2).toList(), ['第20句内容', '第25句内容']);
    },
  );

  test(
    'legacy completed checkpoint without chunkRanges loads cleanly when initialChunkSize is enabled',
    () async {
      final cues = _makeCues(45);
      final translatedTexts = [
        for (var i = 0; i < cues.length; i++) 'Bản dịch câu $i',
      ];
      final cacheFile = SubtitleTranslationJob.cacheFileFor(
        'speedup-legacy',
        cues,
        cacheDirectory: cacheDir.path,
      );
      await cacheFile.parent.create(recursive: true);
      await cacheFile.writeAsString(
        jsonEncode({
          'version': 4,
          'verifierVersion': SubtitleTextQuality.verifierVersion,
          'complete': true,
          'texts': translatedTexts,
          'completedChunks': [0, 1, 2],
          'provisionalChunks': const <int>[],
          'failedChunks': const <int>[],
        }),
      );

      var translateCalls = 0;
      final job = SubtitleTranslationJob(
        cues: cues,
        chunkSize: 20,
        initialChunkSize: 8,
        concurrency: 2,
        contextOverlap: 4,
        positionSeconds: 0,
        targetLanguage: 'vi',
        cacheKey: 'speedup-legacy',
        cacheDirectory: cacheDir.path,
        translate: (lines) async {
          translateCalls++;
          return [for (final line in lines) 'Lại $line'];
        },
        onUpdate: (_, _) {},
      );

      final hit = await job.loadCached();
      expect(hit, isTrue);
      expect(translateCalls, 0);
      expect(job.total, 3);
      expect(job.chunkRanges, [
        (start: 0, end: 20),
        (start: 20, end: 40),
        (start: 40, end: 45),
      ]);
    },
  );

  test(
    'parseBuiltinBatchJson keeps valid subtitle lines and marks only blank/invalid entries null for rescue',
    () {
      const sources = ['你好', '谢谢', '再见', '出发吧'];
      const raw = '["Xin chào", "", "Tạm biệt", "包含汉字的无效行"]';
      final parsed = UiTranslateService.parseBuiltinBatchJson(
        raw,
        sources,
        langCode: 'vi',
        latinOnly: true,
      );
      expect(parsed, ['Xin chào', null, 'Tạm biệt', null]);
    },
  );
}
