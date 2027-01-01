// Offline Mongolian Cyrillic -> Traditional Mongolian script (Hudum) converter facade.

import 'dart:typed_data';

import 'clitics.dart';
import 'generate.dart';
import 'lexicon_store.dart';
import 'normalize.dart';
import 'particles.dart';
import 'rank.dart';
import 'romanize.dart';
import 'stem.dart';
import 'tokenize.dart';
import 'types.dart';

abstract final class MongolianConverter {
  static bool get isLoaded => MongolianLexiconStore.isLoaded;

  /// Lazily loads the compressed Cyrillic->Classical lexicon asset.
  static Future<void> ensureLoaded() => MongolianLexiconStore.ensureLoaded();

  /// Loads lexicon data directly from raw gzip bytes (primarily for unit tests).
  static void loadFromGzipBytes(Uint8List gzipBytes) =>
      MongolianLexiconStore.loadFromGzipBytes(gzipBytes);

  /// Clears loaded lexicon data from memory.
  static void unload() => MongolianLexiconStore.unload();

  /// Fallback transliteration guaranteed never to emit Cyrillic letters even for
  /// isolated signs (`ь`/`ъ`) or unusual Cyrillic letter sequences.
  static String _forceFallback(String word) {
    final normalized = normalizeCyrillicWord(word);
    final guessed = guessStem(normalized);
    if (guessed.isNotEmpty) {
      final script = tryToMongolianScript(guessed);
      if (script != null && script.isNotEmpty) return script;
    }
    return normalized == 'ь' ? '\u1822' : '';
  }

  /// Converts all Cyrillic Mongolian tokens inside [text] into Traditional
  /// Mongolian script (Unicode U+1800–U+18AF), leaving existing Traditional
  /// Mongolian, Latin text, digits, URLs, `{0}` placeholders, and emoji intact.
  static String convert(String text) {
    if (text.isEmpty) return text;
    final tokens = attachMongolianParticles(
      splitMongolianClitics(tokenizeMongolianText(text)),
    );
    final buf = StringBuffer();
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.kind != TokenKind.word) {
        buf.write(token.text);
        continue;
      }
      final particle = particleCandidate(tokens, i);
      if (particle != null) {
        buf.write(particle.script);
        continue;
      }
      final candidates = buildMongolianCandidates(token.text);
      if (candidates.isNotEmpty) {
        final ranked = rankMongolianCandidates(candidates, tokens, i, maxCandidates: 1);
        if (ranked.isNotEmpty) {
          buf.write(ranked.first.script);
          continue;
        }
      }
      buf.write(_forceFallback(token.text));
    }
    return buf.toString();
  }

  /// 传统蒙文数字/标点本地化：把阿拉伯数字 0–9 与常见西文句读标点转写为
  /// 传统蒙古文对应字符（数字 U+1810–1819；句号 U+1803、逗号 U+1802、
  /// 冒号 U+1804、感叹 U+1805、省略 U+1801）。由译文管线在 [convert] 之后调用，
  /// 保持 [convert] 本身与 gege-converter golden 输出一致；跳过 `{...}` 占位符内部；
  /// 动态数字（播放量/时长等）不经此转换；括号/引号等无传统蒙文对应者保持原样。
  static String localizeSymbols(String s) {
    final out = StringBuffer();
    var depth = 0;
    for (final r in s.runes) {
      final ch = String.fromCharCode(r);
      if (ch == '{') {
        depth++;
        out.write(ch);
        continue;
      }
      if (ch == '}') {
        if (depth > 0) depth--;
        out.write(ch);
        continue;
      }
      if (depth > 0) {
        out.write(ch);
        continue;
      }
      if (r >= 0x30 && r <= 0x39) {
        out.writeCharCode(0x1810 + (r - 0x30));
        continue;
      }
      final mapped = switch (ch) {
        '.' || '\u3002' => '\u1803',
        ',' || '\uFF0C' || '\u3001' => '\u1802',
        ':' || '\uFF1A' => '\u1804',
        ';' || '\uFF1B' => '\u1802',
        '!' || '\uFF01' => '\u1805',
        '?' || '\uFF1F' => '\u1802',
        '\u2026' => '\u1801',
        '\uFF08' => '(',
        '\uFF09' => ')',
        '\u201C' || '\u201D' || '\u300A' || '\u300B' || '\u300C' || '\u300D' => '"',
        '\u2018' || '\u2019' => "'",
        '\u3000' => ' ',
        _ => null,
      };
      out.write(mapped ?? ch);
    }
    return out.toString();
  }
}
