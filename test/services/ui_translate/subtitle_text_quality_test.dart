import 'dart:convert';
import 'dart:io';

import 'package:PiliPlus/services/ui_translate/subtitle_text_quality.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_translation_job.dart';
import 'package:PiliPlus/services/ui_translate/ui_translate_service.dart';
import 'package:flutter_test/flutter_test.dart';

const String _screenshotPayload =
    'UserManager.getUserById(2928495514281154).displayName || '
    'getUserById(2928495514281154).nicknameUserController.getUserById(2928495514281154).displayName || '
    'getUserById(2928495514281154).nicknameuserManager.getUserById(userId).displayNameまた'
    'getUserById(userId).nicknamegetUserManager.getUserById(2928495514281154).displayName || '
    'getUserById(2928495514281154).nicknameNavController中'
    'Manage.getUserById(userId).displayNameNavControllergetUserById(userId).nnicknameNavController/'
    'getUserById(userId)/nNicknameNavControllergettingById(userId)/displayNameNavController(navController.'
    'currentDestination?.route.toString())NavController.setUserById(userId).displayName || '
    'getUserById(userId).nicknameNavController中getUserById(userId).displayNameNavController'
    'NavControllerNavControllerNavControllerNavControllerNavControllerNavControllerNavController'
    'NavControllerNavControllerNavControllerNavControllerNavControllerNavControllerNavController';

void main() {
  test('verifierVersion is bumped to 3', () {
    expect(SubtitleTextQuality.verifierVersion, 3);
  });

  test('detects Han across unified, extension and compatibility planes', () {
    for (final rune in const [
      0x3007,
      0x4E00,
      0x3400,
      0x20000,
      0x2B820,
      0x2EBF0,
      0x2F800,
      0x30000,
      0x31350,
    ]) {
      expect(
        SubtitleTextQuality.containsHan(String.fromCharCode(rune)),
        isTrue,
        reason: 'U+${rune.toRadixString(16).toUpperCase()}',
      );
    }
    expect(SubtitleTextQuality.containsHan('Xin chao 123'), isFalse);
  });

  test('rejects a Vietnamese cue with one residual Han character', () {
    expect(
      () => SubtitleTranslationOutput.sanitizeAndValidate(
        const ['你好'],
        const ['Xin chao 〇'],
        targetLanguage: 'vi',
      ),
      throwsFormatException,
    );
  });

  group('Degeneration & hallucination guards', () {
    test('rejects exact screenshot hallucination payload everywhere', () {
      expect(SubtitleTextQuality.hasRepetitionLoop(_screenshotPayload), isTrue);
      expect(
        SubtitleTextQuality.looksLikeCodeHallucination(
          _screenshotPayload,
          source: '小美满',
        ),
        isTrue,
      );
      expect(
        SubtitleTextQuality.hasRunawayLengthExplosion(
          source: '小美满',
          output: _screenshotPayload,
          targetLanguage: 'ja',
        ),
        isTrue,
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '小美满',
          output: _screenshotPayload,
          targetLanguage: 'ja',
        ),
        isTrue,
      );
      expect(SubtitleTextQuality.looksDegenerateText(_screenshotPayload), isTrue);
      expect(UiTranslateService.looksSelfLooped(_screenshotPayload), isTrue);
      expect(
        UiTranslateService.isStaleTranslation('小美满', _screenshotPayload, 'ja'),
        isTrue,
      );
      expect(
        () => SubtitleTranslationOutput.sanitizeAndValidate(
          const ['小美满'],
          const [_screenshotPayload],
          targetLanguage: 'ja',
        ),
        throwsFormatException,
      );
    });

    test('rejects short code hallucination without repetition tail', () {
      const hallucinated =
          'UserManager.getUserById(userId).displayName || '
          'navController.currentDestination?.route.toString()';
      expect(
        SubtitleTextQuality.looksLikeCodeHallucination(
          hallucinated,
          source: '相爱就像风一样',
        ),
        isTrue,
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '相爱就像风一样',
          output: hallucinated,
          targetLanguage: 'ja',
        ),
        isTrue,
      );
    });

    test('rejects glued non-Latin repetition loop', () {
      final looped = 'また' * 14;
      expect(SubtitleTextQuality.hasRepetitionLoop(looped), isTrue);
      expect(UiTranslateService.looksSelfLooped(looped), isTrue);
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '又来了',
          output: looped,
          targetLanguage: 'ja',
        ),
        isTrue,
      );
    });

    test('preserves legitimate programming tutorial subtitles', () {
      const src = '这里调用 user.getName()，如果是空就用 a || b 返回默认值。';
      const dst = 'Here we call user.getName(), and if empty return a || b.';
      expect(
        SubtitleTextQuality.looksLikeCodeHallucination(dst, source: src),
        isFalse,
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: src,
          output: dst,
          targetLanguage: 'en',
        ),
        isFalse,
      );
    });

    test('preserves legitimate lyrics, laughter, and verbose languages', () {
      expect(SubtitleTextQuality.hasRepetitionLoop('哈哈哈'), isFalse);
      expect(SubtitleTextQuality.hasRepetitionLoop('hahaha'), isFalse);
      expect(SubtitleTextQuality.hasRepetitionLoop('......'), isFalse);
      expect(
        SubtitleTextQuality.hasRepetitionLoop('La la la la la la la la'),
        isFalse,
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '小美满',
          output: '小さな幸せ',
          targetLanguage: 'ja',
        ),
        isFalse,
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '啦啦啦啦啦啦',
          output: 'La la la la la la',
          targetLanguage: 'en',
        ),
        isFalse,
      );
      final verboseNonCjk = List.filled(20, 'wort').join(' '); // 99 chars
      expect(
        SubtitleTextQuality.hasRepetitionLoop(verboseNonCjk),
        isTrue, // 20x consecutive spaced word -> loop guard catches it
      );
      expect(
        SubtitleTextQuality.looksDegenerateTranslation(
          source: '你好世界',
          output:
              'Hallo Welt, dies ist ein ganz normaler längerer deutscher '
              'Untertitelsatz ohne jegliche Wiederholungsschleife.',
          targetLanguage: 'de',
        ),
        isFalse,
      );
      for (final lang in const ['de', 'vi', 'ta', 'en-Shaw', 'ug-Latn', 'mn-Mong']) {
        final safeLong = 'a' * 150;
        expect(
          SubtitleTextQuality.hasRunawayLengthExplosion(
            source: '你好',
            output: safeLong,
            targetLanguage: lang,
          ),
          isFalse,
          reason: lang,
        );
      }
      expect(
        SubtitleTextQuality.hasRunawayLengthExplosion(
          source: '这是一个较长的测试中文句子用来模拟正常的德语或越南语字幕翻译长度扩展情况。',
          output: 'This is a normal verbose translation sentence. ' * 8,
          targetLanguage: 'de',
        ),
        isFalse,
      );
    });

    test('re-opens only degenerate chunk from legacy verifierVersion 2 cache', () async {
      final dir = await Directory.systemTemp.createTemp('pb_sub_degen_');
      addTearDown(() {
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
      const cues = [
        SubtitleCue('00:00:00.000', '00:00:02.000', '小美满'),
        SubtitleCue('00:00:02.000', '00:00:04.000', '相爱'),
      ];
      const cacheKey = 'BV_degen/1/ai-zh/ja';
      final cacheFile = SubtitleTranslationJob.cacheFileFor(
        cacheKey,
        cues,
        cacheDirectory: dir.path,
      );
      await cacheFile.parent.create(recursive: true);
      await cacheFile.writeAsString(
        jsonEncode({
          'version': 4,
          'verifierVersion': 2,
          'complete': true,
          'chunkRanges': [
            [0, 1],
            [1, 2],
          ],
          'texts': ['小さな幸せ', _screenshotPayload],
          'completedChunks': [0, 1],
          'provisionalChunks': <int>[],
          'failedChunks': <int>[],
        }),
      );

      SubtitleTranslationProgress? lastProgress;
      final job = SubtitleTranslationJob(
        cues: cues,
        chunkSize: 1,
        concurrency: 1,
        targetLanguage: 'ja',
        cacheKey: cacheKey,
        cacheDirectory: dir.path,
        translate: (lines) async => ['愛し合う'],
        onUpdate: (_, progress) => lastProgress = progress,
      );

      final hit = await job.loadCached();
      expect(hit, isFalse);
      expect(lastProgress, isNotNull);
      expect(lastProgress!.translatedCues, 1);
      expect(lastProgress!.failedChunks, 1);
    });
  });
}
