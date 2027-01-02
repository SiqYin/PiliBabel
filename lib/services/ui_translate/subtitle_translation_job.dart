import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max, min;

import 'package:PiliPlus/services/ui_translate/app_language.dart';
import 'package:PiliPlus/services/ui_translate/subtitle_text_quality.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;

typedef SubtitleChunkTranslator = Future<List<String>> Function(
  List<String> lines,
);

typedef SubtitleChunkTranslatorWithContext = Future<List<String>> Function(
  List<String> lines,
  List<String> context,
);

enum SubtitleTranslationPhase { translating, verifying, ready }

class SubtitleTranslationProgress {
  const SubtitleTranslationProgress({
    required this.phase,
    required this.completedChunks,
    required this.totalChunks,
    required this.processedCues,
    required this.translatedCues,
    required this.verifiedCues,
    required this.totalCues,
    required this.failedChunks,
    required this.currentPositionCovered,
    required this.coverageAheadSeconds,
    required this.remainingTimelineCovered,
    required this.renderRevision,
    required this.renderedChunks,
    this.currentChunkFailed = false,
  });

  final SubtitleTranslationPhase phase;
  final int completedChunks;
  final int totalChunks;
  final int processedCues;
  final int translatedCues;
  final int verifiedCues;
  final int totalCues;
  final int failedChunks;
  final bool currentPositionCovered;
  final double coverageAheadSeconds;
  final bool remainingTimelineCovered;
  final int renderRevision;
  final List<int> renderedChunks;

  /// 当前播放位置所在分块是否已被判定失败（本轮已移出待译集）。
  /// 用于「当前段译不出来时降级放行原文」，避免死等整个会话放弃。
  final bool currentChunkFailed;

  bool get isComplete => phase == SubtitleTranslationPhase.ready;

  double get ratio => totalCues == 0 ? 0 : translatedCues / totalCues;
}

abstract final class SubtitleRealtimeBufferPolicy {
  /// 「缓冲到多少秒才自动继续播放」由调用方传入（用户可在设置里调，默认 15、范围 5~120）。
  /// 与 [shouldBlockPlayback] 统一：当前块已译且前方覆盖到 resumeAhead、或已译到结尾、
  /// 或当前块已被判定失败（降级放行）、或整轨已完成，都可以开始/继续观看。
  static bool canStart(
    SubtitleTranslationProgress progress,
    double resumeAheadSeconds,
  ) =>
      progress.isComplete ||
      progress.currentChunkFailed ||
      (progress.currentPositionCovered &&
          (progress.coverageAheadSeconds >= resumeAheadSeconds ||
              progress.remainingTimelineCovered));

  /// 播放是否应被字幕翻译阻塞。集中判定替代散在调用方的内联逻辑：
  /// waitForComplete 最高优先；关掉「实时不足自动暂停」后译文轨被选中
  /// 时缓冲不足也不再暂停（原字幕/已译区间照常显示）；其余沿用原判据。
  static bool shouldBlockPlayback(
    SubtitleTranslationProgress progress, {
    required bool waitForComplete,
    required bool autoPauseForBuffer,
    required bool translatedTrackSelected,
    required double resumeAheadSeconds,
  }) {
    if (progress.isComplete) return false;
    if (waitForComplete) return true;
    if (!autoPauseForBuffer) return false;
    // 放宽放行条件：只看「当前播放位置所在的字幕分块是否已有译文」，
    // 不再要求「前方连续 N 秒覆盖」，也不再用「译到结尾」兜底——避免长视频/慢引擎
    // 下退化成「等整集翻译」。resumeAheadSeconds 现仅用于翻译预取 lookahead，不阻塞播放。
    // 当前块已被判定失败（接口拒绝/超时/校验不过）：降级放行原文继续播放，
    // 不再为等它而死锁；后台协调器仍会在后续轮次重试该块。
    if (progress.currentChunkFailed) return false;
    return !progress.currentPositionCovered;
  }
}

typedef SubtitleTranslationUpdate = void Function(
  String vtt,
  SubtitleTranslationProgress progress,
);

class SubtitleCue {
  const SubtitleCue(this.start, this.end, this.text);
  final String start;
  final String end;
  final String text;
}

/// Normalizes model output before it reaches the VTT/cache layer.
///
/// Batch prompts number their source lines for alignment. Some providers echo
/// those labels in each JSON string, which would otherwise be shown as part of
/// the subtitle. The validation also keeps an English fallback from being
/// treated as a finished Vietnamese translation.
abstract final class SubtitleTranslationOutput {
  static final RegExp _ordinalPrefix = RegExp(
    r'^\s*(?:\[(\d{1,3})\]|(\d{1,3})\s*[\.、\):：-]\s*(?!\d))',
  );
  static final RegExp _vietnameseMarks = RegExp(r'[À-ỹĐđ]');
  static final RegExp _latinWords = RegExp(r'[A-Za-z]+');
  static final RegExp _contextWordSeparator = RegExp(
    r'[^0-9A-Za-zÀ-ỹĐđ]+',
  );
  static const Set<String> _vietnameseWords = {
    'anh',
    'em',
    'xin',
    'chao',
    'chào',
    'toi',
    'tôi',
    'ban',
    'bạn',
    'khong',
    'không',
    'duoc',
    'được',
    'cua',
    'của',
    'voi',
    'với',
    'cho',
    'dung',
    'dừng',
    'lai',
    'lại',
    'day',
    'đây',
    'di',
    'đi',
    've',
    'về',
    'muon',
    'muốn',
    'gap',
    'gặp',
    'mot',
    'một',
    'nay',
    'này',
    'kia',
    'sao',
    'roi',
    'rồi',
    'la',
    'là',
    'va',
    'và',
    'se',
    'sẽ',
    'da',
    'đã',
    'dang',
    'đang',
  };
  static const Set<String> _englishWords = {
    'a',
    'an',
    'and',
    'are',
    'be',
    'but',
    'for',
    'from',
    'good',
    'he',
    'hello',
    'her',
    'him',
    'how',
    'i',
    'in',
    'is',
    'it',
    'me',
    'morning',
    'my',
    'no',
    'of',
    'on',
    'or',
    'please',
    'right',
    'sorry',
    'she',
    'thank',
    'that',
    'the',
    'there',
    'they',
    'this',
    'to',
    'we',
    'what',
    'when',
    'where',
    'why',
    'with',
    'want',
    'wait',
    'stop',
    'help',
    'love',
    'know',
    'need',
    'come',
    'go',
    'yes',
    'you',
    'your',
  };

  static List<String> sanitizeAndValidate(
    List<String> source,
    List<String> output, {
    String? targetLanguage,
    List<String> sourceContext = const [],
    List<String> translatedContext = const [],
  }) {
    if (source.length != output.length) {
      throw const FormatException('Subtitle line count changed');
    }
    final normalized = [
      for (var i = 0; i < output.length; i++)
        _validateLine(
          source: source[i],
          output: output[i],
          ordinal: i + 1,
          targetLanguage: targetLanguage,
        ),
    ];
    _rejectCopiedSource(source, normalized, targetLanguage);
    _rejectMergedContext(
      source: source,
      output: normalized,
      sourceContext: sourceContext,
      translatedContext: translatedContext,
    );
    return normalized;
  }

  /// A completed Vietnamese artifact must preserve every source cue while
  /// passing the same per-line quality checks used during chunk translation.
  static bool isCompleteVietnameseVtt(
    List<SubtitleCue> source,
    String renderedVtt,
  ) => isCompleteTranslatedVtt(
    source,
    renderedVtt,
    targetLanguage: 'vi',
  );

  static bool isCompleteTranslatedVtt(
    List<SubtitleCue> source,
    String renderedVtt, {
    required String targetLanguage,
  }) {
    final rendered = SubtitleCues.fromVtt(renderedVtt);
    if (rendered.length != source.length ||
        !SubtitleCues.hasSameTimeline(source, renderedVtt)) {
      return false;
    }
    try {
      sanitizeAndValidate(
        source.map((cue) => cue.text).toList(growable: false),
        rendered.map((cue) => cue.text).toList(growable: false),
        targetLanguage: targetLanguage,
      );
      return true;
    } on FormatException {
      return false;
    }
  }

  /// 中文变体的主标签，用于给语言清单外的别名兜底。
  static const Set<String> _hanPrimaryTags = <String>{
    'zh',
    'cmn',
    'yue',
    'wuu',
    'nan',
    'cdo',
    'cjy',
    'gan',
    'hak',
    'lzh',
  };

  /// 目标语言是否属于中文家族（简繁/粤语/吴语/闽南语）。
  ///
  /// 这些目标本来就该有大量行与原文一字不差（「好的」→「好的」），
  /// 任何「照抄」判定都必须豁免，否则整条轨必挂。
  ///
  /// 清单内的代码一律以 [AppLanguage.chineseFamily] 为唯一事实来源，避免手写
  /// 前缀拼错：这里曾把吴语 `wuu` 写成 `wuw`，结果吴语译文被整块判成「照抄原文」
  /// 而全部拒收。清单外的别名（B 站下发的 `zh-Hant`、`nan_TW` 之类）才按主标签
  /// 兜底。
  static bool isChineseFamilyTarget(String? targetLanguage) {
    final target = (targetLanguage ?? '').trim().toLowerCase();
    if (target.isEmpty) return false;
    for (final language in appLanguages) {
      if (language.code.toLowerCase() == target) {
        return language.chineseFamily;
      }
    }
    return _hanPrimaryTags.contains(target.split(RegExp(r'[-_]')).first);
  }

  /// 目标语言的译文里本来就允许出现汉字。
  ///
  /// 中文家族（简/繁/粤/吴/闽南）与日语（汉字）、韩语（汉字词）都是如此。
  /// 播放页以前对译文 VTT 做「只要含汉字就整块拒收」的检查，等于让这些语言
  /// 永远挂不上译文轨：每帧都被判成「译文仍含中文，正在重试出错分块」。
  /// 译文质量由 [sanitizeAndValidate] 在分块级别保证，这里只负责区分
  /// 「汉字是正常文字」还是「汉字说明没翻」。
  static bool targetUsesHan(String? targetLanguage) {
    final target = (targetLanguage ?? '').trim().toLowerCase();
    if (target.isEmpty) return false;
    final primary = target.split(RegExp(r'[-_]')).first;
    return isChineseFamilyTarget(target) || primary == 'ja' || primary == 'ko';
  }

  /// 整块级别的「模型根本没翻」判定。
  ///
  /// 判据：带汉字的行里 80% 以上与原文一字不差，且至少 2 行。
  /// 单行块不判（「了解」→「了解」这种合法情况无法区分）。
  ///
  /// **必须和播放页的 [targetUsesHan] 用同一个豁免范围**：中文家族之外，
  /// 日语（汉字词）、韩语（汉字词）的译文也合法地带汉字且常与原文一字不差。
  /// 以前这里只豁免 `isChineseFamilyTarget`，日语/韩语目标每一块都会被
  /// 判成「照抄原文」→ 整条轨永远翻不出来，而播放页却已经放宽了检查。
  /// 对真正不使用汉字的目标（en/fr/...）仍然保留照抄判定。
  static void _rejectCopiedSource(
    List<String> source,
    List<String> output,
    String? targetLanguage,
  ) {
    if (targetUsesHan(targetLanguage)) return;
    var hanLines = 0;
    var copied = 0;
    for (var i = 0; i < source.length && i < output.length; i++) {
      if (!SubtitleTextQuality.containsHan(source[i])) continue;
      hanLines++;
      if (output[i] == source[i].trim()) copied++;
    }
    if (hanLines >= 2 && copied >= (hanLines * 0.8).ceil()) {
      throw const FormatException('Subtitle translation copied source');
    }
  }

  static void _rejectMergedContext({
    required List<String> source,
    required List<String> output,
    required List<String> sourceContext,
    required List<String> translatedContext,
  }) {
    if (translatedContext.isEmpty) return;
    final contexts =
        <({String? source, String translated, List<String> words})>[];
    final sourceOffset = sourceContext.length - translatedContext.length;
    for (var index = 0; index < translatedContext.length; index++) {
      final sourceIndex = sourceOffset + index;
      contexts.add((
        source: sourceIndex >= 0 && sourceIndex < sourceContext.length
            ? sourceContext[sourceIndex]
            : null,
        translated: translatedContext[index],
        words: _contextWords(translatedContext[index]),
      ));
    }
    for (var outputIndex = 0; outputIndex < output.length; outputIndex++) {
      final line = output[outputIndex];
      final words = _contextWords(line);
      for (final context in contexts) {
        final contextWords = context.words;
        if (contextWords.isEmpty) continue;
        final exact =
            words.length == contextWords.length &&
            _sameWords(words, 0, contextWords);
        // A model can preserve the JSON array length by replacing the current
        // cue with one translated context cue. Catch distinctive sentences,
        // but allow short natural repeats such as "Vâng" or "Được".
        if (exact &&
            context.source != null &&
            _isDistinctiveContext(contextWords) &&
            !_sameSourceCue(source[outputIndex], context.source!)) {
          throw const FormatException(
            'Subtitle translation replaced a cue with overlap context',
          );
        }
        if (contextWords.length < 2 || words.length <= contextWords.length) {
          continue;
        }
        final prefix = _sameWords(words, 0, contextWords);
        final suffix = _sameWords(
          words,
          words.length - contextWords.length,
          contextWords,
        );
        if (!prefix && !suffix) continue;
        final extraWords = words.length - contextWords.length;
        // A two-word context such as "xin chào" is only considered an echo
        // when the model also appended a meaningful sentence. Longer context
        // lines need less extra text to prove that two cues were merged.
        if ((contextWords.length == 2 && extraWords >= 3) ||
            (contextWords.length >= 3 && extraWords >= 2)) {
          throw const FormatException(
            'Subtitle translation repeated an overlap context cue',
          );
        }
      }
    }
    _rejectContextSequence(source, output, contexts);
  }

  static void _rejectContextSequence(
    List<String> source,
    List<String> output,
    List<({String? source, String translated, List<String> words})> contexts,
  ) {
    if (contexts.length < 2 || output.length < 2) return;
    for (var outputStart = 0; outputStart < output.length - 1; outputStart++) {
      for (
        var contextStart = 0;
        contextStart < contexts.length - 1;
        contextStart++
      ) {
        var matched = 0;
        var matchedWords = 0;
        var sourceMatches = true;
        while (outputStart + matched < output.length &&
            contextStart + matched < contexts.length &&
            _sameTranslatedCue(
              output[outputStart + matched],
              contexts[contextStart + matched].translated,
            )) {
          final context = contexts[contextStart + matched];
          matchedWords += context.words.length;
          sourceMatches =
              sourceMatches &&
              context.source != null &&
              _sameSourceCue(
                source[outputStart + matched],
                context.source!,
              );
          matched++;
        }
        // Two or more context elements replacing current cues are strong
        // evidence even when each element is too short to judge alone.
        if (matched >= 2 && matchedWords >= 4 && !sourceMatches) {
          throw const FormatException(
            'Subtitle translation repeated overlap context elements',
          );
        }
      }
    }
  }

  static bool _isDistinctiveContext(List<String> words) =>
      words.length >= 4 || (words.length >= 3 && words.join().length >= 12);

  static bool _sameTranslatedCue(String value, String expected) {
    final valueWords = _contextWords(value);
    final expectedWords = _contextWords(expected);
    return valueWords.length == expectedWords.length &&
        _sameWords(valueWords, 0, expectedWords);
  }

  static bool _sameSourceCue(String value, String expected) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') ==
      expected.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static List<String> _contextWords(String value) => value
      .toLowerCase()
      .split(_contextWordSeparator)
      .where((word) => word.isNotEmpty)
      .toList(growable: false);

  static bool _sameWords(
    List<String> value,
    int offset,
    List<String> expected,
  ) {
    for (var i = 0; i < expected.length; i++) {
      if (value[offset + i] != expected[i]) return false;
    }
    return true;
  }

  static String _validateLine({
    required String source,
    required String output,
    required int ordinal,
    required String? targetLanguage,
  }) {
    final normalized = _stripEchoedOrdinal(source, output, ordinal).trim();
    if (normalized.isEmpty) {
      throw const FormatException('Subtitle translation is empty');
    }
    if (!source.contains('\n') && normalized.contains('\n')) {
      throw const FormatException('Subtitle translation merged extra lines');
    }
    if (normalized.contains('CONTEXT_ONLY_JSON') ||
        normalized.contains('TRANSLATE_ONLY_JSON')) {
      throw const FormatException('Subtitle translation echoed prompt data');
    }
    if (SubtitleTextQuality.looksDegenerateTranslation(
      source: source,
      output: normalized,
      targetLanguage: targetLanguage,
    )) {
      throw const FormatException(
        'Subtitle translation is degenerate or looped',
      );
    }
    final sourceHasHan = SubtitleTextQuality.containsHan(source);
    // 逐行「和原文一样」不能判死：簡體→繁體、中文→日文（汉字词）、
    // 以及人名/数字行，本来就有大量行译文与原文完全相同。以前这里逐行抛异常，
    // 中文家族目标（繁中/粤语/吴语/闽南语）几乎每一块都会挂 → 整片永远翻不出来。
    // 「模型整体拒绝翻译」改在 _rejectCopiedSource 里按块判定。
    if (targetLanguage?.toLowerCase().startsWith('vi') == true &&
        SubtitleTextQuality.containsHan(normalized)) {
      throw const FormatException(
        'Vietnamese subtitle still contains untranslated Chinese text',
      );
    }
    if (sourceHasHan &&
        targetLanguage?.toLowerCase() == 'vi' &&
        _looksEnglishInsteadOfVietnamese(normalized)) {
      throw const FormatException('Subtitle translation is not Vietnamese');
    }
    return normalized;
  }

  static String _stripEchoedOrdinal(String source, String output, int ordinal) {
    final outputMatch = _ordinalPrefix.firstMatch(output);
    if (outputMatch == null || _ordinal(outputMatch) != ordinal) {
      return output;
    }
    // A real ordinal in the source (for example, "1. 第一章") is dialogue
    // content and must survive translation unchanged.
    final sourceMatch = _ordinalPrefix.firstMatch(source);
    if (sourceMatch != null && _ordinal(sourceMatch) == ordinal) {
      return output;
    }
    return output.substring(outputMatch.end);
  }

  static int? _ordinal(RegExpMatch match) =>
      int.tryParse(match.group(1) ?? match.group(2) ?? '');

  static bool _looksEnglishInsteadOfVietnamese(String value) {
    if (_vietnameseMarks.hasMatch(value)) return false;
    final words = _latinWords
        .allMatches(value.toLowerCase())
        .map((match) => match.group(0)!)
        .toList();
    if (words.any(_vietnameseWords.contains)) return false;
    if (words.any(_englishWords.contains)) return true;
    // Vietnamese normally carries either a diacritic or a recognizable word.
    // Preserve a compact title-cased name such as "Truong Vo Ky", but retry an
    // unmarked multi-word sentence rather than caching English as Vietnamese.
    return words.length > 1 && !_looksLikeTitleCasedName(value, words.length);
  }

  static bool _looksLikeTitleCasedName(String value, int wordCount) {
    if (wordCount > 4 || !RegExp(r'^[A-Za-z .\-]+$').hasMatch(value)) {
      return false;
    }
    return RegExp(r'^[A-Z][a-z]*(?:[ .-]+[A-Z][a-z]*)+$').hasMatch(value);
  }
}

abstract final class SubtitleCues {
  static List<SubtitleCue> fromBody(List body) {
    final raw = <SubtitleCue>[
      for (final item in body)
        if (item is Map &&
            item['from'] is num &&
            item['to'] is num &&
            item['content'] is String &&
            (item['from'] as num) >= 0 &&
            (item['to'] as num) > (item['from'] as num) &&
            (item['content'] as String).trim().isNotEmpty)
          SubtitleCue(
            _time(item['from'] as num),
            _time(item['to'] as num),
            (item['content'] as String).trim(),
          ),
    ];
    return sanitizeTimeline(raw);
  }

  static List<SubtitleCue> fromVtt(String vtt) {
    final raw = <SubtitleCue>[];
    final blocks = vtt.replaceAll('\r\n', '\n').split(RegExp(r'\n\s*\n'));
    for (final block in blocks) {
      final lines = block.split('\n');
      final idx = lines.indexWhere((line) => line.contains(' --> '));
      if (idx < 0 || idx + 1 >= lines.length) continue;
      final parts = lines[idx].split(' --> ');
      if (parts.length != 2) continue;
      final text = lines.skip(idx + 1).join('\n').trim();
      if (text.isNotEmpty) {
        raw.add(SubtitleCue(parts[0].trim(), parts[1].trim(), text));
      }
    }
    return sanitizeTimeline(raw);
  }

  /// 把源轨规整成「可以逐句翻译、也能安全挂给播放器」的时间轴。
  ///
  /// 之前只在 `fromBody` 里过滤零长度 cue，播放页走的却是
  /// `json2Vtt → fromVtt` 这条链：B 站 AI 轨常带零长度/重复时间段，
  /// 一条坏 cue 就会让 `hasSafePlaybackTimeline`（整条轨判定）判死，
  /// 界面直接停在「源字幕时间轴异常，已保留原字幕」/「没有可用字幕」，
  /// 而且没有重试入口。这里统一在两个解析入口做同一套清洗：
  /// ① 丢掉时间不可解析、负数、零长度、倒序的 cue；
  /// ② 丢掉会造成 4 条及以上字幕同时叠在一起的 cue（mpv 会一次全画出来）。
  /// 只删多余 cue，不改动保留下来的任何时间戳，译文与源轨仍然一一对应。
  static List<SubtitleCue> sanitizeTimeline(List<SubtitleCue> cues) {
    // 先按起始时间做**稳定排序**：外部/本地 VTT 的 cue 不一定按时间排列，
    // 以前直接按输入顺序扫，前面一条长 cue 的 end 会一直留在 activeEnds 里，
    // 后面所有早于它的合法 cue 都被当成「第 4 条重叠」丢掉 —— 整轨只剩一句。
    // 稳定排序保证同一时刻的 cue 仍保持原顺序，不会改变重叠判定的语义。
    final ordered = <({int index, double start, double end, SubtitleCue cue})>[];
    for (var i = 0; i < cues.length; i++) {
      final cue = cues[i];
      final start = _seconds(cue.start);
      final end = _seconds(cue.end);
      if (start == null || end == null || start < 0 || end <= start) continue;
      ordered.add((index: i, start: start, end: end, cue: cue));
    }
    ordered.sort((a, b) {
      final byStart = a.start.compareTo(b.start);
      return byStart != 0 ? byStart : a.index.compareTo(b.index);
    });

    final kept = <SubtitleCue>[];
    final activeEnds = <double>[];
    for (final entry in ordered) {
      // WebVTT 的结束时间是排他的：恰好在这一刻结束的 cue 已不占位置。
      activeEnds.removeWhere((activeEnd) => activeEnd <= entry.start);
      if (activeEnds.length >= 3) continue;
      activeEnds.add(entry.end);
      kept.add(entry.cue);
    }
    return kept;
  }

  static String toVtt(List<SubtitleCue> cues, List<String> texts) {
    final out = StringBuffer('WEBVTT\n\n');
    for (var i = 0; i < cues.length; i++) {
      out
        ..writeln('${cues[i].start} --> ${cues[i].end}')
        ..writeln(texts[i])
        ..writeln();
    }
    return out.toString();
  }

  static String toVttSubset(
    List<SubtitleCue> cues,
    List<String> texts,
    Iterable<int> cueIndexes,
  ) {
    final indexes = cueIndexes.toSet().toList()..sort();
    final out = StringBuffer('WEBVTT\n\n');
    for (final index in indexes) {
      if (index < 0 || index >= cues.length || index >= texts.length) {
        throw RangeError.index(index, cues, 'cueIndexes');
      }
      out
        ..writeln('${cues[index].start} --> ${cues[index].end}')
        ..writeln(texts[index])
        ..writeln();
    }
    return out.toString();
  }

  /// A translation may change only cue text. Rejecting a mismatched rendered
  /// VTT prevents a stale or malformed update from collapsing playback times.
  static bool hasSameTimeline(List<SubtitleCue> source, String renderedVtt) {
    final rendered = fromVtt(renderedVtt);
    if (source.length != rendered.length) return false;
    for (var i = 0; i < source.length; i++) {
      if (source[i].start != rendered[i].start ||
          source[i].end != rendered[i].end) {
        return false;
      }
    }
    return true;
  }

  /// Realtime output may omit untranslated chunks, but every rendered cue
  /// must remain an ordered, unique member of the source timeline.
  static bool hasTimelineSubset(
    List<SubtitleCue> source,
    String renderedVtt,
  ) {
    if (!renderedVtt.trimLeft().startsWith('WEBVTT')) return false;
    final rendered = fromVtt(renderedVtt);
    if (RegExp(r' --> ').allMatches(renderedVtt).length != rendered.length) {
      return false;
    }
    var sourceIndex = 0;
    for (final cue in rendered) {
      var matched = false;
      while (sourceIndex < source.length) {
        final candidate = source[sourceIndex++];
        if (candidate.start == cue.start && candidate.end == cue.end) {
          matched = true;
          break;
        }
      }
      if (!matched) return false;
    }
    return true;
  }

  /// Some AI-generated Bilibili tracks contain repeated or invalid ranges.
  /// mpv renders every overlapping cue at once, then has nothing left later.
  /// Do not retime source dialogue: callers can select a healthy source track.
  static bool hasSafePlaybackTimeline(List<SubtitleCue> cues) {
    if (cues.isEmpty) return false;
    final events = <({double time, int delta})>[];
    for (final cue in cues) {
      final start = _seconds(cue.start);
      final end = _seconds(cue.end);
      if (start == null || end == null || start < 0 || end <= start) {
        return false;
      }
      events
        ..add((time: start, delta: 1))
        ..add((time: end, delta: -1));
    }
    // End events must be processed first: WebVTT cue ends are exclusive.
    events.sort(
      (a, b) => a.time != b.time
          ? a.time.compareTo(b.time)
          : a.delta.compareTo(b.delta),
    );
    var active = 0;
    for (final event in events) {
      active += event.delta;
      // Three simultaneous cues remain usable for exceptional dialogue; four
      // or more produces the stacked subtitles seen with malformed AI tracks.
      if (active > 3 || active < 0) return false;
    }
    return active == 0;
  }

  static double? _seconds(String timestamp) {
    final parts = timestamp.replaceAll(',', '.').split(':');
    // 外部/本地 VTT 允许 mm:ss.mmm，B 站 JSON 转出来的则是 hh:mm:ss.mmm。
    if (parts.length == 2) {
      final minutes = int.tryParse(parts[0]);
      final seconds = double.tryParse(parts[1]);
      if (minutes == null || seconds == null) return null;
      return minutes * 60 + seconds;
    }
    if (parts.length != 3) return null;
    final hours = int.tryParse(parts[0]);
    final minutes = int.tryParse(parts[1]);
    final seconds = double.tryParse(parts[2]);
    if (hours == null || minutes == null || seconds == null || minutes > 59) {
      return null;
    }
    return hours * 3600 + minutes * 60 + seconds;
  }

  static String _time(num seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final rest = (seconds % 60).toStringAsFixed(3).padLeft(6, '0');
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:$rest';
  }
}

class SubtitleTranslationJob {

  SubtitleTranslationJob({
    required this.cues,
    required this.chunkSize,
    required this.concurrency,
    required this.translate,
    required this.cacheKey,
    required this.onUpdate,
    this.translateWithContext,
    this.positionSeconds = 0,
    this.initialChunkSize,
    this.cacheDirectory,
    this.retryDelay = const Duration(milliseconds: 250),
    this.attemptTimeout = const Duration(seconds: 60),
    this.maxRetries = 2,
    this.contextOverlap = 4,
    this.targetLanguage,
    this.resumeAheadSeconds = 60,
  }) : _texts = cues.map((cue) => cue.text).toList() {
    final anchorCue = _cueIndexAtOrAfter(positionSeconds.toDouble()) ?? 0;
    _chunkRanges = _buildChunkRanges(
      cueCount: cues.length,
      chunkSize: chunkSize,
      initialChunkSize: initialChunkSize,
      anchorCue: anchorCue,
    );
  }

  final List<SubtitleCue> cues;
  final int chunkSize;

  /// 起播微块大小：仅将播放位置所在的单个 [chunkSize] 块拆分为不超过此长度的
  /// 首屏微块（如 8 条），其余后续分块维持 [chunkSize] 以兼顾吞吐。
  final int? initialChunkSize;
  final int concurrency;
  final SubtitleChunkTranslator translate;
  final SubtitleChunkTranslatorWithContext? translateWithContext;
  final String cacheKey;
  final String? cacheDirectory;
  final SubtitleTranslationUpdate onUpdate;
  final Duration retryDelay;
  final Duration attemptTimeout;

  /// 单个分块的最大重试次数（不含首次）。播放期可传更小值以快速失败。
  final int maxRetries;
  final int contextOverlap;
  final String? targetLanguage;

  /// 翻译预取/恢复阈值（秒）。生产由 controller 传 `Pref.subtitleTranslationResumeAheadSeconds`；
  /// 缺省 60 以兼容既有单测。
  final double resumeAheadSeconds;
  final List<String> _texts;
  late List<({int start, int end})> _chunkRanges;
  final Set<int> _pending = {};
  final Set<int> _completedChunks = {};
  final Map<int, List<String>> _provisionalChunks = {};
  final Set<int> _failedChunkIndexes = {};
  int positionSeconds;
  bool _cancelled = false;
  int _processedCues = 0;
  int _translatedCues = 0;
  bool _cacheChecked = false;
  bool _cacheHit = false;
  SubtitleTranslationPhase _phase = SubtitleTranslationPhase.translating;
  int _verifiedCues = 0;
  Timer? _refresh;
  DateTime? _lastEmitAt;
  String? _lastRenderedVtt;
  int _renderRevision = 0;
  Future<void> _checkpointTail = Future.value();

  int get total => _chunkRanges.length;

  /// 当前分块边界列表（只读），供测试断言微块划分。
  List<({int start, int end})> get chunkRanges =>
      List.unmodifiable(_chunkRanges);

  int _chunkStart(int index) => _chunkRanges[index].start;
  int _chunkEnd(int index) => _chunkRanges[index].end;

  int _chunkIndexOfCue(int cueIndex) {
    var low = 0;
    var high = _chunkRanges.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      final range = _chunkRanges[mid];
      if (cueIndex < range.start) {
        high = mid - 1;
      } else if (cueIndex >= range.end) {
        low = mid + 1;
      } else {
        return mid;
      }
    }
    return cueIndex < 0 ? 0 : _chunkRanges.length - 1;
  }

  static List<({int start, int end})> _buildUniformRanges(
    int cueCount,
    int chunkSize,
  ) {
    if (cueCount <= 0) return const [];
    final ranges = <({int start, int end})>[];
    for (var start = 0; start < cueCount; start += chunkSize) {
      ranges.add((start: start, end: min(start + chunkSize, cueCount)));
    }
    return ranges;
  }

  static List<({int start, int end})> _buildChunkRanges({
    required int cueCount,
    required int chunkSize,
    required int? initialChunkSize,
    required int anchorCue,
  }) {
    if (cueCount <= 0) return const [];
    if (initialChunkSize == null ||
        initialChunkSize <= 0 ||
        initialChunkSize >= chunkSize ||
        cueCount <= initialChunkSize) {
      return _buildUniformRanges(cueCount, chunkSize);
    }
    final clampedAnchor = anchorCue.clamp(0, cueCount - 1);
    final anchorBlock = clampedAnchor ~/ chunkSize;
    final ranges = <({int start, int end})>[];
    for (var blockStart = 0; blockStart < cueCount; blockStart += chunkSize) {
      final blockEnd = min(blockStart + chunkSize, cueCount);
      if (blockStart ~/ chunkSize != anchorBlock) {
        ranges.add((start: blockStart, end: blockEnd));
        continue;
      }
      final microStart = clampedAnchor.clamp(blockStart, blockEnd);
      final microEnd = min(microStart + initialChunkSize, blockEnd);
      if (microStart > blockStart) {
        ranges.add((start: blockStart, end: microStart));
      }
      ranges.add((start: microStart, end: microEnd));
      if (microEnd < blockEnd) {
        ranges.add((start: microEnd, end: blockEnd));
      }
    }
    return ranges;
  }

  static List<({int start, int end})>? _parseChunkRanges(
    Object? raw,
    int cueCount,
  ) {
    if (raw is! List || raw.isEmpty || cueCount <= 0) return null;
    final parsed = <({int start, int end})>[];
    var expectedStart = 0;
    for (final entry in raw) {
      if (entry is! List || entry.length != 2) return null;
      final a = entry[0];
      final b = entry[1];
      if (a is! num || b is! num) return null;
      final start = a.toInt();
      final end = b.toInt();
      if (start != expectedStart || end <= start || end > cueCount) return null;
      parsed.add((start: start, end: end));
      expectedStart = end;
    }
    return expectedStart == cueCount ? parsed : null;
  }

  /// 最近一次分块翻译失败的真实原因（接口错误、校验不通过等）。
  ///
  /// 只用于把失败原因显示给用户/写进日志：以前所有异常都在 `_worker` 里被吞掉，
  /// 上层只知道「N 个分块出错」，不知道是 401、超时还是校验拒绝。
  Object? get lastError => _lastError;
  Object? _lastError;

  static String cacheIdentity(String cacheKey, List<SubtitleCue> cues) {
    final source = cues
        .map((cue) => '${cue.start}/${cue.end}/${cue.text}')
        .join(
          '\n',
        );
    return sha256.convert(utf8.encode('$cacheKey\n$source')).toString();
  }

  /// Resolves the durable checkpoint for a source track.  Kept public so a
  /// deliberate retranslation can prepare a replacement without deleting the
  /// currently playable cache first.
  static File cacheFileFor(
    String cacheKey,
    List<SubtitleCue> cues, {
    String? cacheDirectory,
  }) => File(
    path.join(
      cacheDirectory ?? path.join(appSupportDirPath, 'subtitle_translations'),
      '${cacheIdentity(cacheKey, cues)}.json',
    ),
  );

  void cancel() {
    _cancelled = true;
    _refresh?.cancel();
  }

  void setPosition(int seconds) {
    if (_cancelled || seconds == positionSeconds) return;
    positionSeconds = seconds;
    // Position updates change buffer readiness and queue priority, but they do
    // not rebuild the VTT or advance renderRevision.
    _scheduleEmit();
  }

  /// 会话被播放页接管时的**起播定位**。
  ///
  /// 后台预翻译在 `onInit` 就建好了会话，那时还不知道用户从第几秒开始看，
  /// 位置恒为 0。播放页后来 attach 进来时用的是**同一个缓存身份键**，于是
  /// 协调器复用这个已有会话、根本不会再调用 `createJob`——播放页那行
  /// `positionSeconds: plPlayerController.position.value` 直接被丢掉。
  ///
  /// 结果是 `_nearestPending` 一直按位置 0 排序：从 30:00 续播也要先把前
  /// 30 分钟逐块翻完，才轮到用户正在看的那一段，这就是「从中间点进去要等
  /// 很久」的根因。这里把真实起播位置写进会话，队列立即改按它排序，
  /// 从 0 秒开始看的行为完全不变（[seconds] <= 0 直接返回）。
  void primePosition(int seconds) {
    if (seconds <= 0) return;
    setPosition(seconds);
  }

  /// Publish an empty Vietnamese track before the first valid chunk arrives.
  /// Source Chinese is never copied into realtime translated output.
  void emitCurrent() {
    if (_cancelled || cues.isEmpty) return;
    _emit();
  }

  Future<bool> loadCached() async {
    if (_cacheChecked) return _cacheHit;
    _cacheChecked = true;
    final file = _cacheFile;
    try {
      if (!await file.exists()) return false;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      // Make a writable copy: valid legacy entries can be normalized below
      // and then saved back without forcing a new translation request.
      final lines = List<String>.from((data['texts'] as List).cast<String>());
      if (lines.length != cues.length || _cancelled) return false;
      final savedRanges = _parseChunkRanges(data['chunkRanges'], cues.length);
      // 兼容旧版无 chunkRanges 的检查点：沿用统一 chunkSize 边界，避免既有
      // completedChunks / provisionalChunks 索引错位。
      _chunkRanges =
          savedRanges ?? _buildUniformRanges(cues.length, chunkSize);
      final completed = data['completedChunks'] is List
          ? (data['completedChunks'] as List)
                .whereType<num>()
                .map((value) => value.toInt())
                .where((index) => index >= 0 && index < total)
                .toSet()
          : <int>{};
      final provisional = data['provisionalChunks'] is List
          ? (data['provisionalChunks'] as List)
                .whereType<num>()
                .map((value) => value.toInt())
                .where((index) => index >= 0 && index < total)
                .toSet()
          : <int>{};
      final declaredComplete =
          data['complete'] == true ||
          (completed.isEmpty &&
              List.generate(total, (index) => index).every(
                (index) => _normalizedCachedChunk(index, lines) != null,
              ));
      if (declaredComplete) {
        completed
          ..clear()
          ..addAll(List.generate(total, (index) => index));
        provisional.clear();
      }
      if (completed.isEmpty && provisional.isEmpty) {
        return false;
      }
      var normalizedLegacyCache = false;
      final invalidCompleted = <int>{};
      final candidates = {...completed, ...provisional}.toList()..sort();
      _texts.setAll(0, cues.map((cue) => cue.text));
      _completedChunks.clear();
      _provisionalChunks.clear();
      for (final index in candidates) {
        final start = _chunkStart(index);
        final end = _chunkEnd(index);
        final candidate = lines.sublist(start, end);
        final contextStart = max(0, start - contextOverlap);
        final source = cues.sublist(start, end).map((cue) => cue.text).toList();
        final context = cues
            .sublist(contextStart, start)
            .map((cue) => cue.text)
            .toList();
        final translatedContext = _completeTranslatedContext(
          contextStart,
          start,
        );
        if (context.isNotEmpty && translatedContext == null) {
          _texts.setRange(start, end, candidate);
          _provisionalChunks[index] = List<String>.from(candidate);
          continue;
        }
        List<String>? normalized;
        try {
          normalized = SubtitleTranslationOutput.sanitizeAndValidate(
            source,
            candidate,
            targetLanguage: targetLanguage,
            sourceContext: context,
            translatedContext: translatedContext ?? const <String>[],
          );
        } on FormatException {
          normalized = null;
        }
        if (normalized == null) {
          invalidCompleted.add(index);
          lines.setRange(
            start,
            end,
            cues.sublist(start, end).map((cue) => cue.text),
          );
          continue;
        }
        for (var offset = 0; offset < normalized.length; offset++) {
          if (lines[start + offset] != normalized[offset]) {
            normalizedLegacyCache = true;
          }
        }
        lines.setRange(start, start + normalized.length, normalized);
        _texts.setRange(start, start + normalized.length, normalized);
        _completedChunks.add(index);
      }
      if (_completedChunks.isEmpty && _provisionalChunks.isEmpty) return false;
      _failedChunkIndexes
        ..clear()
        ..addAll(
          data['failedChunks'] is List
              ? (data['failedChunks'] as List)
                    .whereType<num>()
                    .map((value) => value.toInt())
                    .where(
                      (index) =>
                          index >= 0 &&
                          index < total &&
                          !_completedChunks.contains(index) &&
                          !_provisionalChunks.containsKey(index),
                    )
              : const <int>[],
        );
      _failedChunkIndexes.addAll(invalidCompleted);
      _translatedCues = _cueCount(_completedChunks);
      _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
      _phase = SubtitleTranslationPhase.translating;
      _verifiedCues = 0;
      _emit();
      if (_completedChunks.length == total && _failedChunkIndexes.isEmpty) {
        _cacheHit = await _verifyAndFinalize();
        return _cacheHit;
      }
      if (normalizedLegacyCache ||
          declaredComplete ||
          invalidCompleted.isNotEmpty ||
          _provisionalChunks.isNotEmpty) {
        // Older releases may have stored model-echoed batch labels such as
        // "1. Xin chao". Keep the completed translation and repair the
        // durable file in place, rather than discarding it and retranslating.
        _saveCheckpoint();
        await _checkpointTail;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> run() async {
    if (cues.isEmpty || _cancelled || await loadCached()) return;
    _pending.addAll(
      List.generate(
        total,
        (index) => index,
      ).where(
        (index) =>
            !_completedChunks.contains(index) &&
            !_provisionalChunks.containsKey(index),
      ),
    );
    do {
      await Future.wait(List.generate(concurrency, (_) => _worker()));
      await _repairMergedContextChunks();
    } while (_pending.isNotEmpty && !_cancelled);
    _refresh?.cancel();
    if (_cancelled) return;
    await _checkpointTail;
    if (_completedChunks.length == total && _failedChunkIndexes.isEmpty) {
      await _verifyAndFinalize();
    } else {
      _phase = SubtitleTranslationPhase.translating;
      _verifiedCues = 0;
      _emit();
    }
  }

  Future<void> _worker() async {
    while (!_cancelled && _pending.isNotEmpty) {
      final next = _nearestPending();
      _pending.remove(next);
      final start = _chunkStart(next);
      final end = _chunkEnd(next);
      final source = cues.sublist(start, end).map((e) => e.text).toList();
      final contextStart = max(0, start - contextOverlap);
      final context = cues
          .sublist(contextStart, start)
          .map((cue) => cue.text)
          .toList();
      final translatedContext = _completeTranslatedContext(
        contextStart,
        start,
      );
      try {
        final result = await _translateWithRetry(
          source,
          context,
          translatedContext ?? const <String>[],
        );
        if (_cancelled) return;
        if (context.isNotEmpty && translatedContext == null) {
          // Keep an out-of-order result hidden until every overlap cue has a
          // validated translation. Otherwise a context echo can briefly leak
          // into the realtime Vietnamese track before the later repair pass.
          _texts.setRange(start, end, result);
          _provisionalChunks[next] = List<String>.from(result);
          _failedChunkIndexes.remove(next);
        } else {
          _acceptChunk(next, result);
        }
        _promoteProvisionalChunks();
        _translatedCues = _cueCount(_completedChunks);
      } catch (error) {
        if (_cancelled) return;
        _lastError = error;
        _provisionalChunks.remove(next);
        _failedChunkIndexes.add(next);
      }
      _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
      _saveCheckpoint();
      _scheduleEmit();
    }
  }

  Future<List<String>> _translateWithRetry(
    List<String> source,
    List<String> context,
    List<String> translatedContext,
  ) async {
    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final request =
            translateWithContext?.call(source, context) ?? translate(source);
        final result = attemptTimeout > Duration.zero
            ? await request.timeout(attemptTimeout)
            : await request;
        return SubtitleTranslationOutput.sanitizeAndValidate(
          source,
          result,
          targetLanguage: targetLanguage,
          sourceContext: context,
          translatedContext: translatedContext,
        );
      } catch (error, stackTrace) {
        // Local state changes cannot be fixed by retrying and must stop work.
        if (_cancelled || error is StateError || attempt == maxRetries) {
          Error.throwWithStackTrace(error, stackTrace);
        }
        final delay = Duration(
          milliseconds: retryDelay.inMilliseconds * (attempt + 1),
        );
        if (delay > Duration.zero) await Future<void>.delayed(delay);
      }
    }
    throw StateError('Unreachable subtitle translation retry state');
  }

  List<String>? _completeTranslatedContext(int start, int end) {
    if (start >= end) return const <String>[];
    for (var index = start; index < end; index++) {
      if (!_completedChunks.contains(_chunkIndexOfCue(index))) return null;
    }
    return _texts.sublist(start, end);
  }

  void _acceptChunk(int index, List<String> translated) {
    final start = _chunkStart(index);
    final end = _chunkEnd(index);
    _texts.setRange(start, end, translated);
    _provisionalChunks.remove(index);
    _completedChunks.add(index);
    _failedChunkIndexes.remove(index);
  }

  void _promoteProvisionalChunks() {
    var changed = true;
    while (changed && !_cancelled) {
      changed = false;
      final candidates = _provisionalChunks.keys.toList()..sort();
      for (final chunk in candidates) {
        final start = _chunkStart(chunk);
        final end = _chunkEnd(chunk);
        final contextStart = max(0, start - contextOverlap);
        final translatedContext = _completeTranslatedContext(
          contextStart,
          start,
        );
        if (translatedContext == null) continue;
        final source = cues.sublist(start, end).map((cue) => cue.text).toList();
        final context = cues
            .sublist(contextStart, start)
            .map((cue) => cue.text)
            .toList();
        final candidate = _provisionalChunks[chunk]!;
        try {
          final normalized = SubtitleTranslationOutput.sanitizeAndValidate(
            source,
            candidate,
            targetLanguage: targetLanguage,
            sourceContext: context,
            translatedContext: translatedContext,
          );
          _acceptChunk(chunk, normalized);
        } on FormatException {
          _provisionalChunks.remove(chunk);
          _texts.setRange(start, end, source);
          // Retry only this chunk now that the translated overlap context is
          // available. Existing workers will pick it up without duplicating
          // requests or hiding already validated chunks.
          _pending.add(chunk);
          _failedChunkIndexes.remove(chunk);
        }
        changed = true;
      }
    }
  }

  Future<void> _repairMergedContextChunks() async {
    if (_cancelled || contextOverlap <= 0) return;
    // Parallel workers can finish a later chunk before its preceding chunk,
    // so translated context may not exist during the first validation. Check
    // completed boundaries once all workers settle and retry only polluted
    // chunks, in order, while their clean preceding translations are known.
    for (var chunk = 1; chunk < total && !_cancelled; chunk++) {
      if (!_completedChunks.contains(chunk)) continue;
      final start = _chunkStart(chunk);
      final end = _chunkEnd(chunk);
      final contextStart = max(0, start - contextOverlap);
      final source = cues.sublist(start, end).map((cue) => cue.text).toList();
      final context = cues
          .sublist(contextStart, start)
          .map((cue) => cue.text)
          .toList();
      final translatedContext = _completeTranslatedContext(
        contextStart,
        start,
      );
      if (translatedContext == null) {
        _completedChunks.remove(chunk);
        _provisionalChunks[chunk] = _texts.sublist(start, end);
        _translatedCues = _cueCount(_completedChunks);
        _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
        _saveCheckpoint();
        _emit();
        continue;
      }
      try {
        SubtitleTranslationOutput.sanitizeAndValidate(
          source,
          _texts.sublist(start, end),
          targetLanguage: targetLanguage,
          sourceContext: context,
          translatedContext: translatedContext,
        );
        continue;
      } on FormatException {
        _completedChunks.remove(chunk);
        _texts.setRange(start, end, source);
        _translatedCues = _cueCount(_completedChunks);
        _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
        _saveCheckpoint();
        // Remove the invalid chunk from the live Vietnamese track before its
        // retry starts. It must never fall back to source Chinese or keep a
        // known context-polluted cue visible during repair.
        _refresh?.cancel();
        _refresh = null;
        _emit();
      }
      try {
        final repaired = await _translateWithRetry(
          source,
          context,
          translatedContext,
        );
        if (_cancelled) return;
        _acceptChunk(chunk, repaired);
        _promoteProvisionalChunks();
      } catch (_) {
        if (_cancelled) return;
        _failedChunkIndexes.add(chunk);
      }
      _translatedCues = _cueCount(_completedChunks);
      _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
      _saveCheckpoint();
      _scheduleEmit();
    }
  }

  int _nearestPending() {
    var best = _pending.first;
    var bestBand = 5;
    var bestDistance = double.infinity;
    final playbackCue = _cueIndexAtOrAfter(positionSeconds.toDouble());
    final playbackChunk =
        playbackCue == null ? null : _chunkIndexOfCue(playbackCue);
    final contextStartChunk = playbackChunk == null
        ? null
        : _chunkIndexOfCue(max(0, _chunkStart(playbackChunk) - contextOverlap));
    for (final index in _pending) {
      final startIndex = _chunkStart(index);
      final endIndex = _chunkEnd(index) - 1;
      final start = _seconds(cues[startIndex].start);
      final end = _seconds(cues[endIndex].end);
      final lookaheadEnd = positionSeconds + resumeAheadSeconds;
      final isContextDependency =
          playbackChunk != null &&
          contextStartChunk != null &&
          index >= contextStartChunk &&
          index < playbackChunk;
      final (band, distance) = switch (positionSeconds) {
        // Translate the overlap dependency first so the playing chunk can be
        // validated and exposed as soon as its parallel request returns.
        _ when isContextDependency => (0, index.toDouble()),
        _ when playbackChunk != null && index == playbackChunk => (1, 0.0),
        final position when start >= position && start < lookaheadEnd => (
          2,
          start - position,
        ),
        final position when position < start => (3, start - position),
        final position => (4, position - end),
      };
      if (band < bestBand ||
          (band == bestBand && distance < bestDistance) ||
          (band == bestBand && distance == bestDistance && index < best)) {
        best = index;
        bestBand = band;
        bestDistance = distance;
      }
    }
    return best;
  }

  int? _cueIndexAtOrAfter(double position) {
    for (var index = 0; index < cues.length; index++) {
      final start = _seconds(cues[index].start);
      final end = _seconds(cues[index].end);
      if ((position >= start && position < end) || start >= position) {
        return index;
      }
    }
    return null;
  }

  void _scheduleEmit() {
    const interval = Duration(milliseconds: 400);
    final last = _lastEmitAt;
    final elapsed = last == null ? interval : DateTime.now().difference(last);
    if (elapsed >= interval) {
      _refresh?.cancel();
      _refresh = null;
      _emit();
      return;
    }
    _refresh ??= Timer(interval - elapsed, () {
      _refresh = null;
      if (!_cancelled) _emit();
    });
  }

  void _emit() {
    _lastEmitAt = DateTime.now();
    final renderedChunks = _completedChunks.toList()..sort();
    final cueIndexes = <int>[
      for (final chunk in renderedChunks)
        for (var index = _chunkStart(chunk); index < _chunkEnd(chunk); index++)
          index,
    ];
    final renderedVtt = SubtitleCues.toVttSubset(cues, _texts, cueIndexes);
    if (renderedVtt != _lastRenderedVtt) {
      _lastRenderedVtt = renderedVtt;
      _renderRevision++;
    }
    final coverage = _coverageAtPosition();
    onUpdate(
      renderedVtt,
      SubtitleTranslationProgress(
        phase: _phase,
        completedChunks: _completedChunks.length,
        totalChunks: total,
        processedCues: _processedCues,
        translatedCues: _translatedCues,
        verifiedCues: _verifiedCues,
        totalCues: cues.length,
        failedChunks: _failedChunkIndexes.length,
        currentPositionCovered: coverage.currentPositionCovered,
        coverageAheadSeconds: coverage.coverageAheadSeconds,
        remainingTimelineCovered: coverage.remainingTimelineCovered,
        renderRevision: _renderRevision,
        renderedChunks: List.unmodifiable(renderedChunks),
        currentChunkFailed: coverage.currentChunkFailed,
      ),
    );
  }

  ({
    bool currentPositionCovered,
    double coverageAheadSeconds,
    bool remainingTimelineCovered,
    bool currentChunkFailed,
  })
  _coverageAtPosition() {
    if (cues.isEmpty) {
      return (
        currentPositionCovered: false,
        coverageAheadSeconds: 0,
        remainingTimelineCovered: false,
        currentChunkFailed: false,
      );
    }
    final position = positionSeconds.toDouble();
    final cueIndex = _cueIndexAtOrAfter(position);
    // No subtitle cues remain after the playback position, so subtitle
    // buffering must not pause the end of the video.
    if (cueIndex == null) {
      return (
        currentPositionCovered: true,
        coverageAheadSeconds: 0,
        remainingTimelineCovered: true,
        currentChunkFailed: false,
      );
    }
    final currentChunk = _chunkIndexOfCue(cueIndex);
    if (!_completedChunks.contains(currentChunk)) {
      return (
        currentPositionCovered: false,
        coverageAheadSeconds: 0,
        remainingTimelineCovered: false,
        currentChunkFailed: _failedChunkIndexes.contains(currentChunk),
      );
    }
    var lastChunk = currentChunk;
    while (lastChunk + 1 < total && _completedChunks.contains(lastChunk + 1)) {
      lastChunk++;
    }
    final endCueIndex = _chunkEnd(lastChunk) - 1;
    final coverageEnd = _seconds(cues[endCueIndex].end);
    return (
      currentPositionCovered: true,
      coverageAheadSeconds: max(0, coverageEnd - position),
      remainingTimelineCovered: lastChunk == total - 1,
      currentChunkFailed: false,
    );
  }

  static double _seconds(String timestamp) {
    final parts = timestamp.replaceAll(',', '.').split(':');
    if (parts.length == 2) {
      return (int.tryParse(parts[0]) ?? 0) * 60 +
          (double.tryParse(parts[1]) ?? 0);
    }
    if (parts.length != 3) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 3600 +
        (int.tryParse(parts[1]) ?? 0) * 60 +
        (double.tryParse(parts[2]) ?? 0);
  }

  List<String>? _normalizedCachedChunk(int index, List<String> texts) {
    final start = _chunkStart(index);
    final end = _chunkEnd(index);
    final source = cues.sublist(start, end).map((cue) => cue.text).toList();
    final cached = texts.sublist(start, end);
    final contextStart = max(0, start - contextOverlap);
    final sourceContext = cues
        .sublist(contextStart, start)
        .map((cue) => cue.text)
        .toList();
    final translatedContext = texts.sublist(contextStart, start);
    try {
      return SubtitleTranslationOutput.sanitizeAndValidate(
        source,
        cached,
        targetLanguage: targetLanguage,
        sourceContext: sourceContext,
        translatedContext: translatedContext,
      );
    } on FormatException {
      return null;
    }
  }

  int _cueCount(Iterable<int> indexes) => indexes.fold(
    0,
    (count, index) => count + (_chunkEnd(index) - _chunkStart(index)),
  );

  Future<bool> _verifyAndFinalize() async {
    if (_cancelled ||
        _completedChunks.length != total ||
        _failedChunkIndexes.isNotEmpty) {
      return false;
    }
    _phase = SubtitleTranslationPhase.verifying;
    _verifiedCues = 0;
    _saveCheckpoint();
    await _checkpointTail;
    if (_cancelled) return false;
    _emit();

    var invalid = await _invalidCheckpointChunks(requireComplete: false);
    if (invalid.isNotEmpty) {
      _reopenInvalidChunks(invalid);
      return false;
    }

    _verifiedCues = cues.length;
    _saveCheckpoint(complete: true);
    await _checkpointTail;
    if (_cancelled) return false;
    invalid = await _invalidCheckpointChunks(requireComplete: true);
    if (invalid.isNotEmpty) {
      _reopenInvalidChunks(invalid);
      return false;
    }

    _phase = SubtitleTranslationPhase.ready;
    _cacheHit = true;
    _emit();
    return true;
  }

  Future<Set<int>> _invalidCheckpointChunks({
    required bool requireComplete,
  }) async {
    final all = List.generate(total, (index) => index).toSet();
    try {
      final data =
          jsonDecode(await _cacheFile.readAsString()) as Map<String, dynamic>;
      if ((data['verifierVersion'] as num?)?.toInt() !=
              SubtitleTextQuality.verifierVersion ||
          (requireComplete && data['complete'] != true)) {
        return all;
      }
      final lines = List<String>.from((data['texts'] as List).cast<String>());
      if (lines.length != cues.length) return all;
      final invalid = <int>{};
      for (var index = 0; index < total; index++) {
        if (_normalizedCachedChunk(index, lines) == null) invalid.add(index);
      }
      if (invalid.isEmpty &&
          !SubtitleTranslationOutput.isCompleteTranslatedVtt(
            cues,
            SubtitleCues.toVtt(cues, lines),
            targetLanguage: targetLanguage ?? '',
          )) {
        return all;
      }
      return invalid;
    } catch (_) {
      return all;
    }
  }

  void _reopenInvalidChunks(Set<int> invalid) {
    for (final index in invalid) {
      final start = _chunkStart(index);
      final end = _chunkEnd(index);
      _texts.setRange(
        start,
        end,
        cues.sublist(start, end).map((cue) => cue.text),
      );
    }
    _completedChunks.removeAll(invalid);
    for (final index in invalid) {
      _provisionalChunks.remove(index);
    }
    _failedChunkIndexes.addAll(invalid);
    _translatedCues = _cueCount(_completedChunks);
    _processedCues = _translatedCues + _cueCount(_failedChunkIndexes);
    _verifiedCues = 0;
    _phase = SubtitleTranslationPhase.translating;
    _cacheHit = false;
    _saveCheckpoint();
    _emit();
  }

  void _saveCheckpoint({bool complete = false}) {
    if (_cancelled) return;
    _checkpointTail = _checkpointTail.then((_) async {
      if (_cancelled) return;
      try {
        final file = _cacheFile;
        await file.parent.create(recursive: true);
        if (_cancelled) return;
        final payload = <String, Object>{
          'version': 4,
          'verifierVersion': SubtitleTextQuality.verifierVersion,
          'complete': complete,
          'chunkRanges': [
            for (final range in _chunkRanges) [range.start, range.end],
          ],
          'texts': List<String>.from(_texts),
          'completedChunks': _completedChunks.toList()..sort(),
          'provisionalChunks': _provisionalChunks.keys.toList()..sort(),
          'failedChunks': _failedChunkIndexes.toList()..sort(),
        };
        final temp = File(
          '${file.path}.${identityHashCode(this)}.'
          '${DateTime.now().microsecondsSinceEpoch}.tmp',
        );
        await temp.writeAsString(jsonEncode(payload));
        if (_cancelled) {
          if (await temp.exists()) await temp.delete();
          return;
        }
        await temp.rename(file.path);
      } catch (_) {
        // Playback and a later retry do not depend on checkpoint storage.
      }
    });
  }

  File get _cacheFile => cacheFileFor(
    cacheKey,
    cues,
    cacheDirectory: cacheDirectory,
  );
}
