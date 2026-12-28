/// 富文本合段占位符翻译工具（纯 Dart，不依赖 Flutter / GetX，可独立单测）。
///
/// 将评论/动态中夹杂表情、`@用户`、链接、话题、时间戳的多个纯文本片段
/// 合并为单条带 `{0}`、`{1}`… 占位符的模板一次送翻，再按译文中的占位符顺序
/// 精准回填原始内联组件，既显著减少翻译请求数，又保留语序重排后的连贯性。
library;

/// 富文本切片单元。
sealed class RichSegment<T> {
  const RichSegment();
}

/// 普通纯文本片段（可参与合段翻译）。
final class RichTextSegment<T> extends RichSegment<T> {
  const RichTextSegment(this.text);
  final String text;
}

/// 内联不可译组件（表情、`@用户`、链接、时间戳、投票等），可作为 `{n}` 占位符参与句内重排。
final class RichTokenSegment<T> extends RichSegment<T> {
  const RichTokenSegment(this.token);
  final T token;
}

/// 块级边界（如内嵌九宫格图片），严禁翻译跨越此边界重排。
final class RichBreakSegment<T> extends RichSegment<T> {
  const RichBreakSegment(this.token);
  final T token;
}

abstract final class RichTextTranslationMerger {
  static const int defaultMaxPlaceholders = 12;
  static final RegExp _placeholderRe = RegExp(r'\{(\d+)\}');
  static final RegExp _translatableRe = RegExp(
    r'[A-Za-z\u00c0-\u024f' // 拉丁（含带音标字母）
    r'\u0370-\u03ff' // 希腊
    r'\u0400-\u04ff' // 西里尔
    r'\u0590-\u05ff' // 希伯来
    r'\u0600-\u06ff' // 阿拉伯
    r'\u0900-\u097f' // 天城文
    r'\u0e00-\u0e7f' // 泰文
    r'\u3040-\u30ff' // 平假名 / 片假名
    r'\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff' // 汉字
    r'\uac00-\ud7af]', // 谚文
  );

  static bool hasTranslatableText(String s) => _translatableRe.hasMatch(s);

  static List<R> mergeAndTranslate<T, R>(
    List<RichSegment<T>> segments, {
    required String Function(String source) translate,
    required R Function(String text) buildText,
    required R Function(T token) buildToken,
    int maxPlaceholders = defaultMaxPlaceholders,
  }) {
    if (segments.isEmpty) return <R>[];
    final out = <R>[];
    final run = <RichSegment<T>>[];

    void flushRun() {
      if (run.isEmpty) return;
      _processRun(
        run,
        out,
        translate: translate,
        buildText: buildText,
        buildToken: buildToken,
        maxPlaceholders: maxPlaceholders > 0
            ? maxPlaceholders
            : defaultMaxPlaceholders,
      );
      run.clear();
    }

    for (final seg in segments) {
      if (seg is RichBreakSegment<T>) {
        flushRun();
        out.add(buildToken(seg.token));
      } else {
        run.add(seg);
      }
    }
    flushRun();
    return out;
  }

  static void _processRun<T, R>(
    List<RichSegment<T>> rawRun,
    List<R> out, {
    required String Function(String source) translate,
    required R Function(String text) buildText,
    required R Function(T token) buildToken,
    required int maxPlaceholders,
  }) {
    // 1. 合并相邻纯文本切片并丢弃空文本。
    final coalesced = <RichSegment<T>>[];
    for (final seg in rawRun) {
      if (seg is RichTextSegment<T>) {
        if (seg.text.isEmpty) continue;
        if (coalesced.isNotEmpty && coalesced.last is RichTextSegment<T>) {
          final prev = coalesced.removeLast() as RichTextSegment<T>;
          coalesced.add(RichTextSegment<T>('${prev.text}${seg.text}'));
        } else {
          coalesced.add(seg);
        }
      } else {
        coalesced.add(seg);
      }
    }
    if (coalesced.isEmpty) return;

    // 2. 定位所有含可译字符的文本切片。
    final transIndices = <int>[
      for (var i = 0; i < coalesced.length; i++)
        if (coalesced[i] is RichTextSegment<T> &&
            hasTranslatableText((coalesced[i] as RichTextSegment<T>).text))
          i,
    ];

    // 0 条可译文本：零请求原样输出。
    if (transIndices.isEmpty) {
      _emitRawRange(coalesced, 0, coalesced.length, out, buildText, buildToken);
      return;
    }

    // 1 条可译文本：直接整句翻译，零占位符开销（与普通文本缓存完全互通）。
    if (transIndices.length == 1) {
      final onlyIdx = transIndices.first;
      _emitRawRange(coalesced, 0, onlyIdx, out, buildText, buildToken);
      final src = (coalesced[onlyIdx] as RichTextSegment<T>).text;
      final dst = translate(src);
      if (dst.isNotEmpty) out.add(buildText(dst));
      _emitRawRange(
        coalesced,
        onlyIdx + 1,
        coalesced.length,
        out,
        buildText,
        buildToken,
      );
      return;
    }

    // 原文自身已包含 `{0}` 等字面量占位符时安全退回逐段翻译，防止误替换。
    final hasLiteralPlaceholder = transIndices.any(
      (idx) => _placeholderRe.hasMatch(
        (coalesced[idx] as RichTextSegment<T>).text,
      ),
    );
    if (hasLiteralPlaceholder) {
      final transSet = transIndices.toSet();
      for (var i = 0; i < coalesced.length; i++) {
        final seg = coalesced[i];
        if (seg is RichTextSegment<T>) {
          final text = transSet.contains(i) ? translate(seg.text) : seg.text;
          if (text.isNotEmpty) out.add(buildText(text));
        } else if (seg is RichTokenSegment<T>) {
          out.add(buildToken(seg.token));
        }
      }
      return;
    }

    // 3. 按内部占位符数量切分子块（最多 maxPlaceholders 个占位符/请求）。
    final chunks = <List<int>>[];
    var chunkStart = 0;
    while (chunkStart < transIndices.length) {
      var chunkEnd = chunkStart;
      while (chunkEnd + 1 < transIndices.length &&
          (chunkEnd + 1 - chunkStart) <= maxPlaceholders) {
        chunkEnd++;
      }
      chunks.add(transIndices.sublist(chunkStart, chunkEnd + 1));
      chunkStart = chunkEnd + 1;
    }

    var cursor = 0;
    for (final chunk in chunks) {
      final firstIdx = chunk.first;
      final lastIdx = chunk.last;
      // 前置不可译节点（表情 / 标签等）原样输出，不占用占位符。
      _emitRawRange(coalesced, cursor, firstIdx, out, buildText, buildToken);

      if (chunk.length == 1) {
        final src = (coalesced[firstIdx] as RichTextSegment<T>).text;
        final dst = translate(src);
        if (dst.isNotEmpty) out.add(buildText(dst));
      } else {
        final transSet = chunk.toSet();
        final templateBuf = StringBuffer();
        final payloads = <List<RichSegment<T>>>[];
        var i = firstIdx;
        while (i <= lastIdx) {
          if (transSet.contains(i)) {
            templateBuf.write((coalesced[i] as RichTextSegment<T>).text);
            i++;
          } else {
            // 将连续不可译节点（表情/标点/空白/链接）折叠为单个占位符 `{k}`。
            final gap = <RichSegment<T>>[];
            while (i <= lastIdx && !transSet.contains(i)) {
              gap.add(coalesced[i]);
              i++;
            }
            templateBuf.write('{${payloads.length}}');
            payloads.add(gap);
          }
        }
        final translated = translate(templateBuf.toString());
        final reassembled = _tryReassemble(
          translated,
          payloads,
          buildText: buildText,
          buildToken: buildToken,
        );
        if (reassembled != null) {
          out.addAll(reassembled);
        } else {
          // 占位符被模型丢弃/重复/篡改时安全回退为原顺序切片，绝不丢或重复组件。
          _emitRawRange(
            coalesced,
            firstIdx,
            lastIdx + 1,
            out,
            buildText,
            buildToken,
          );
        }
      }
      cursor = lastIdx + 1;
    }

    // 尾部不可译节点原样输出。
    _emitRawRange(
      coalesced,
      cursor,
      coalesced.length,
      out,
      buildText,
      buildToken,
    );
  }

  static List<R>? _tryReassemble<T, R>(
    String translated,
    List<List<RichSegment<T>>> payloads, {
    required R Function(String text) buildText,
    required R Function(T token) buildToken,
  }) {
    final matches = _placeholderRe.allMatches(translated).toList(growable: false);
    if (matches.length != payloads.length) return null;
    final seen = <int>{};
    final result = <R>[];
    var pos = 0;
    for (final m in matches) {
      final idx = int.tryParse(m.group(1)!);
      if (idx == null || idx < 0 || idx >= payloads.length || !seen.add(idx)) {
        return null;
      }
      if (m.start > pos) {
        final slice = translated.substring(pos, m.start);
        if (slice.isNotEmpty) result.add(buildText(slice));
      }
      _emitRawRange(
        payloads[idx],
        0,
        payloads[idx].length,
        result,
        buildText,
        buildToken,
      );
      pos = m.end;
    }
    if (pos < translated.length) {
      final tail = translated.substring(pos);
      if (tail.isNotEmpty) result.add(buildText(tail));
    }
    return seen.length == payloads.length ? result : null;
  }

  static void _emitRawRange<T, R>(
    List<RichSegment<T>> items,
    int start,
    int end,
    List<R> out,
    R Function(String text) buildText,
    R Function(T token) buildToken,
  ) {
    for (var i = start; i < end; i++) {
      final seg = items[i];
      if (seg is RichTextSegment<T>) {
        if (seg.text.isNotEmpty) out.add(buildText(seg.text));
      } else if (seg is RichTokenSegment<T>) {
        out.add(buildToken(seg.token));
      }
    }
  }
}
