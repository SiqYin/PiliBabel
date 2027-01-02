import 'dart:math' show max, min;

/// Shared subtitle text checks used by translation, cache restoration and
/// artifact promotion. Checking Unicode code points avoids missing Han
/// extensions outside Dart's BMP-oriented regular-expression ranges.
abstract final class SubtitleTextQuality {
  static const int verifierVersion = 3;

  static final RegExp _whitespaceRe = RegExp(r'\s');
  static final RegExp _punctuationRe = RegExp(
    r'''[\s.,;:!?'"()\[\]{}<>/\\|~`@#$%^&*+=_\-—–…·、。，；：！？「」『』（）【】《》“”‘’]''',
  );
  static final RegExp _longTokenRe = RegExp(r'[A-Za-z_][A-Za-z0-9_]{5,}');
  static final RegExp _methodCallRe = RegExp(
    r'\b[A-Za-z_][A-Za-z0-9_]*\.[a-z_][A-Za-z0-9_]*\s*\(',
  );
  static final RegExp _chainedAccessRe = RegExp(
    r'\b[A-Za-z_][A-Za-z0-9_]*(?:\??\.[a-z][A-Za-z0-9_]*){2,}\b',
  );
  static final RegExp _codeOperatorRe = RegExp(
    r'(?:\|\||&&|\?\.|=>|===|!==|::)',
  );
  static final RegExp _funcCallRe = RegExp(
    r'''\b[a-z][A-Za-z0-9_]{3,}\([A-Za-z0-9_, ."']*\)''',
  );
  static final RegExp _gluedCamelCandidateRe = RegExp(r'[A-Za-z]{18,}');
  static final RegExp _lowerToUpperRe = RegExp(r'[a-z][A-Z]');
  static final RegExp _sourceCodeHintRe = RegExp(
    r'[A-Za-z_]\.[A-Za-z_]|\(\)|=>|\|\||&&',
  );
  static const Set<String> _cjkPrimaryTags = <String>{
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
    'ja',
    'ko',
  };

  static bool containsHan(String value) => value.runes.any(isHanRune);

  static bool isHanRune(int rune) =>
      rune == 0x3007 ||
      (rune >= 0x3400 && rune <= 0x4DBF) ||
      (rune >= 0x4E00 && rune <= 0x9FFF) ||
      (rune >= 0xF900 && rune <= 0xFAFF) ||
      (rune >= 0x20000 && rune <= 0x2A6DF) ||
      (rune >= 0x2A700 && rune <= 0x2B73F) ||
      (rune >= 0x2B740 && rune <= 0x2B81F) ||
      (rune >= 0x2B820 && rune <= 0x2CEAF) ||
      (rune >= 0x2CEB0 && rune <= 0x2EBEF) ||
      (rune >= 0x2EBF0 && rune <= 0x2EE5F) ||
      (rune >= 0x2F800 && rune <= 0x2FA1F) ||
      (rune >= 0x30000 && rune <= 0x3134F) ||
      (rune >= 0x31350 && rune <= 0x323AF);

  static int _distinctContentChars(String unit) {
    final cleaned = unit.replaceAll(_punctuationRe, '');
    return cleaned.runes.toSet().length;
  }

  static bool _hasConsecutiveLoop(String segment) {
    final len = segment.length;
    final maxPeriod = min(48, len ~/ 4);
    for (var p = 2; p <= maxPeriod; p++) {
      final limit = len - p * 4;
      for (var i = 0; i <= limit; i++) {
        final unit = segment.substring(i, i + p);
        var repeats = 1;
        var pos = i + p;
        while (pos + p <= len && segment.substring(pos, pos + p) == unit) {
          repeats++;
          pos += p;
        }
        if (repeats < 4) continue;
        final hasWs = _whitespaceRe.hasMatch(unit);
        final distinct = _distinctContentChars(unit);
        if (!hasWs) {
          if (p <= 3 && repeats >= 8 && p * repeats >= 24 && distinct >= 2) {
            return true;
          }
          if (p == 4 && repeats >= 5 && p * repeats >= 20 && distinct >= 3) {
            return true;
          }
          if (p >= 5 && repeats >= 4 && p * repeats >= 24 && distinct >= 3) {
            return true;
          }
        } else if (p >= 8 &&
            repeats >= 4 &&
            p * repeats >= 36 &&
            distinct >= 4) {
          return true;
        }
        if (repeats >= 2) {
          i = pos - p;
        }
      }
    }
    return false;
  }

  static ({bool hit, List<String> topTokens}) _dominantLongTokenLoop(
    String segment,
  ) {
    if (segment.length < 120) return (hit: false, topTokens: const []);
    final counts = <String, int>{};
    for (final m in _longTokenRe.allMatches(segment)) {
      final token = m.group(0)!.toLowerCase();
      counts[token] = (counts[token] ?? 0) + 1;
    }
    if (counts.isEmpty) return (hit: false, topTokens: const []);
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (entries.first.value >= 6) {
      return (hit: true, topTokens: [entries.first.key]);
    }
    if (entries.length >= 2 &&
        entries[0].value >= 3 &&
        entries[1].value >= 3) {
      final covered =
          entries[0].key.length * entries[0].value +
          entries[1].key.length * entries[1].value;
      if (covered * 100 >= segment.length * 35) {
        return (hit: true, topTokens: [entries[0].key, entries[1].key]);
      }
    }
    return (hit: false, topTokens: const []);
  }

  /// Detects glued/periodic substring repetition loops (e.g.
  /// `NavControllerNavController...` or `またまたまたまた...`) and dominant
  /// repeated identifier tails.
  static bool hasRepetitionLoop(String text) {
    final trimmed = text.trim();
    if (trimmed.length < 20) return false;
    final segments = trimmed.length > 2000
        ? <String>[
            trimmed.substring(0, 1000),
            trimmed.substring(trimmed.length - 1000),
          ]
        : <String>[trimmed];
    for (final segment in segments) {
      if (_hasConsecutiveLoop(segment)) return true;
      if (_dominantLongTokenLoop(segment).hit) return true;
    }
    return false;
  }

  /// Counts high-precision programming syntax signals commonly emitted when a
  /// small translation model collapses into code-corpus hallucination.
  static int codeHallucinationScore(String text) {
    var score = 0;
    score += _methodCallRe.allMatches(text).length;
    score += _chainedAccessRe.allMatches(text).length;
    score += _codeOperatorRe.allMatches(text).length;
    score += _funcCallRe.allMatches(text).length;
    for (final m in _gluedCamelCandidateRe.allMatches(text)) {
      if (_lowerToUpperRe.allMatches(m.group(0)!).length >= 3) {
        score++;
      }
    }
    return score;
  }

  /// Returns true when [output] contains strong code hallucination signals
  /// that are absent from [source].
  static bool looksLikeCodeHallucination(String output, {String? source}) {
    if (source != null) {
      if (codeHallucinationScore(source) > 0 ||
          _sourceCodeHintRe.hasMatch(source)) {
        return false;
      }
    }
    return codeHallucinationScore(output) >= 3;
  }

  static bool _isCjkTarget(String? targetLanguage) {
    final target = (targetLanguage ?? '').trim().toLowerCase();
    if (target.isEmpty || target == 'nan-tw-latn') return false;
    final primary = target.split(RegExp(r'[-_]')).first;
    return _cjkPrimaryTags.contains(primary);
  }

  /// Detects extreme length explosion relative to [source] while leaving wide
  /// headroom for legitimate verbose translations (German, Vietnamese, Tamil,
  /// Shavian, Uyghur Latin, Traditional Mongolian, etc.).
  static bool hasRunawayLengthExplosion({
    required String source,
    required String output,
    String? targetLanguage,
  }) {
    final srcLen = source.trim().runes.length;
    final outLen = output.trim().runes.length;
    if (outLen < 160) return false;
    if (srcLen <= 120 && outLen > 1200) return true;
    final ceiling = _isCjkTarget(targetLanguage)
        ? max(180, srcLen * 8)
        : max(240, srcLen * 14);
    return outLen > ceiling;
  }

  /// Full source-aware degeneration check used during translation validation,
  /// micro-batch slot parsing, and UI/danmaku cache loading.
  static bool looksDegenerateTranslation({
    required String source,
    required String output,
    String? targetLanguage,
  }) {
    if (hasRunawayLengthExplosion(
      source: source,
      output: output,
      targetLanguage: targetLanguage,
    )) {
      return true;
    }
    if (looksLikeCodeHallucination(output, source: source)) {
      return true;
    }
    final trimmedOut = output.trim();
    if (trimmedOut.length < 20) return false;
    final segments = trimmedOut.length > 2000
        ? <String>[
            trimmedOut.substring(0, 1000),
            trimmedOut.substring(trimmedOut.length - 1000),
          ]
        : <String>[trimmedOut];
    var outConsecutiveLoop = false;
    final dominantTokens = <String>[];
    for (final segment in segments) {
      if (_hasConsecutiveLoop(segment)) {
        outConsecutiveLoop = true;
        break;
      }
      final dom = _dominantLongTokenLoop(segment);
      if (dom.hit) {
        dominantTokens.addAll(dom.topTokens);
      }
    }
    if (outConsecutiveLoop && !hasRepetitionLoop(source)) {
      return true;
    }
    if (dominantTokens.isNotEmpty) {
      final srcCounts = <String, int>{};
      for (final m in _longTokenRe.allMatches(source)) {
        final token = m.group(0)!.toLowerCase();
        srcCounts[token] = (srcCounts[token] ?? 0) + 1;
      }
      if (dominantTokens.any((t) => (srcCounts[t] ?? 0) < 3)) {
        return true;
      }
    }
    return false;
  }

  /// Source-free conservative guard used when verifying stored VTT artifacts
  /// or mounting translated cues onto the player.
  static bool looksDegenerateText(String text) =>
      hasRepetitionLoop(text) ||
      (text.runes.length >= 160 && codeHallucinationScore(text) >= 5) ||
      text.runes.length > 1200;
}
