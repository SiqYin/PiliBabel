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
}
