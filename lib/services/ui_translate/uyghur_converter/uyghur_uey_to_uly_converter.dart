// Pure-Dart interpreter for Traditional Uyghur (UEY) -> Uyghur Latin (ULY 2008).
//
// Zero hardcoded letter mapping tables live in Dart source: character maps,
// homoglyph normalization rules, proper-noun casing rules, and offline UI
// glossary entries are loaded dynamically from the on-demand
// `uey_to_uly_pack.json.gz` pack via [TransliteratorPackManager].
//
// Punctuation normalization ALSO has a lightweight Dart-side safety layer so
// ULY never displays full-width Chinese punctuation or 1.00em CJK curly quotes
// (`’` U+2019 rendered full-width under Chinese system fonts) even if the user
// still has an older pack on disk.

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

abstract final class UyghurUeyToUlyConverter {
  static bool _loaded = false;
  static Map<int, String> _presToBase = const {};
  static Map<int, String> _arToUl = const {};
  static Map<int, String> _arPunctBase = const {};
  static Map<int, String> _arQuoteToGuill = const {};
  static Map<String, String> _properNounCasing = const {};
  static Map<String, String> _uiGlossary = const {};

  static final RegExp _tokenOrPlaceholderRe = RegExp(
    r'(\{\d+\}|https?://[^\s]+)',
  );
  static final RegExp _asciiWordRe = RegExp(r'\b[A-Za-z0-9]+\b');

  static bool get isLoaded => _loaded;

  /// Loads mapping tables from raw gzipped JSON pack bytes.
  static void loadFromGzipBytes(Uint8List gzipBytes) {
    final raw = utf8.decode(gzip.decode(gzipBytes));
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid Uyghur UEY->ULY pack payload');
    }

    Map<int, String> parseRuneMap(Object? section) {
      if (section is! Map<String, dynamic>) return const {};
      final out = <int, String>{};
      for (final entry in section.entries) {
        if (entry.value is! String) continue;
        final runes = entry.key.runes.toList(growable: false);
        if (runes.length == 1) {
          out[runes.first] = entry.value as String;
        }
      }
      return out;
    }

    Map<String, String> parseStringMap(Object? section) {
      if (section is! Map<String, dynamic>) return const {};
      return {
        for (final entry in section.entries)
          if (entry.value is String) entry.key: entry.value as String,
      };
    }

    final pres = parseRuneMap(decoded['presToBase']);
    final arToUl = parseRuneMap(decoded['arToUl']);
    if (arToUl.isEmpty) {
      throw const FormatException('Uyghur pack missing arToUl table');
    }

    _presToBase = pres;
    _arToUl = arToUl;
    _arPunctBase = parseRuneMap(decoded['arPunctBase']);
    _arQuoteToGuill = parseRuneMap(decoded['arQuoteToGuill']);
    _properNounCasing = parseStringMap(decoded['properNounCasing']);
    _uiGlossary = parseStringMap(decoded['uiGlossary']);
    _loaded = true;
  }

  /// Clears all loaded mapping tables from memory.
  static void unload() {
    _presToBase = const {};
    _arToUl = const {};
    _arPunctBase = const {};
    _arQuoteToGuill = const {};
    _properNounCasing = const {};
    _uiGlossary = const {};
    _loaded = false;
  }

  /// Fast offline ULY lookup for core UI labels (only available when loaded).
  ///
  /// Always normalizes apostrophes and punctuation to ASCII half-width so old
  /// on-disk packs returning `Me’shuqlar` / `Sür’et` immediately render cleanly.
  static String? lookupOfflineUi(String source) {
    if (!_loaded) return null;
    final hit = _uiGlossary[source];
    if (hit == null) return null;
    return normalizeUlyPunctuation(hit, preserveQuotes: true);
  }

  /// Strips Harakat/Tatweel, converts Eastern Arabic/Persian digits to ASCII,
  /// and normalizes presentation forms & homoglyphs using the loaded pack.
  static String sanitizeArabic(String text) {
    if (text.isEmpty || !_loaded) return text;
    final sb = StringBuffer();
    for (final code in text.runes) {
      if ((code >= 0x064B && code <= 0x065F) ||
          code == 0x0670 ||
          code == 0x0640) {
        continue;
      }
      if (code >= 0x0660 && code <= 0x0669) {
        sb.writeCharCode(0x30 + (code - 0x0660));
        continue;
      }
      if (code >= 0x06F0 && code <= 0x06F9) {
        sb.writeCharCode(0x30 + (code - 0x06F0));
        continue;
      }
      sb.write(_presToBase[code] ?? String.fromCharCode(code));
    }
    return sb.toString();
  }

  /// Normalizes curly apostrophes/quotes and leaked Chinese full-width /
  /// Arabic punctuation in ULY text to crisp ASCII half-width forms while
  /// leaving URLs and `{0}` placeholders untouched.
  static String normalizeUlyPunctuation(
    String text, {
    bool preserveQuotes = true,
  }) {
    if (text.isEmpty) return text;
    final out = StringBuffer();
    var cursor = 0;
    for (final match in _tokenOrPlaceholderRe.allMatches(text)) {
      if (match.start > cursor) {
        final nextAfter = match.group(0)!.runes.first;
        out.write(
          _normalizeUlyPunctuationSegment(
            text.substring(cursor, match.start),
            preserveQuotes: preserveQuotes,
            nextAfter: nextAfter,
          ),
        );
      }
      out.write(match.group(0)!);
      cursor = match.end;
    }
    if (cursor < text.length) {
      out.write(
        _normalizeUlyPunctuationSegment(
          text.substring(cursor),
          preserveQuotes: preserveQuotes,
        ),
      );
    }
    return out.toString();
  }

  static String _normalizeUlyPunctuationSegment(
    String seg, {
    required bool preserveQuotes,
    int nextAfter = 0,
  }) {
    final runes = seg.runes.toList(growable: false);
    final sb = StringBuffer();
    for (var i = 0; i < runes.length; i++) {
      final code = runes[i];
      // Full-width ASCII digits/letters/common symbols (U+FF01..U+FF5E).
      if (code >= 0xFF10 && code <= 0xFF19) {
        sb.writeCharCode(0x30 + (code - 0xFF10));
        continue;
      }
      if (code >= 0xFF21 && code <= 0xFF3A) {
        sb.writeCharCode(0x41 + (code - 0xFF21));
        continue;
      }
      if (code >= 0xFF41 && code <= 0xFF5A) {
        sb.writeCharCode(0x61 + (code - 0xFF41));
        continue;
      }

      String? mapped;
      var needsTrailingSpaceIfTight = false;
      switch (code) {
        // Glottal stop / curly single quotes -> ASCII straight apostrophe U+0027.
        case 0x2018: // ‘
        case 0x2019: // ’
        case 0x201A: // ‚
        case 0x201B: // ‛
        case 0x02BC: // ʼ
        case 0xFF07: // ＇
          mapped = "'";
        // Curly/fullwidth double quotes.
        case 0x201C: // “
        case 0x201E: // „
          mapped = preserveQuotes ? '"' : '\u00AB';
        case 0x201D: // ”
        case 0x201F: // ‟
          mapped = preserveQuotes ? '"' : '\u00BB';
        case 0xFF02: // ＂
          mapped = '"';
        // Arabic punctuation fallback.
        case 0x060C: // ،
          mapped = ',';
        case 0x061B: // ؛
          mapped = ';';
        case 0x061F: // ؟
          mapped = '?';
        case 0x06D4: // ۔
          mapped = '.';
        case 0x066D: // ٭
          mapped = '*';
        // Chinese full-width punctuation -> ASCII half-width.
        case 0xFF0C: // ，
        case 0x3001: // 、
          mapped = ',';
          needsTrailingSpaceIfTight = true;
        case 0x3002: // 。
          mapped = '.';
          needsTrailingSpaceIfTight = true;
        case 0xFF1A: // ：
          mapped = ':';
          needsTrailingSpaceIfTight = true;
        case 0xFF1B: // ；
          mapped = ';';
          needsTrailingSpaceIfTight = true;
        case 0xFF1F: // ？
          mapped = '?';
          needsTrailingSpaceIfTight = true;
        case 0xFF01: // ！
          mapped = '!';
          needsTrailingSpaceIfTight = true;
        case 0xFF08: // （
          if (i > 0 && _isWordLikeRune(runes[i - 1])) {
            sb.write(' ');
          }
          mapped = '(';
        case 0xFF09: // ）
          mapped = ')';
        case 0x3010: // 【
        case 0xFF3B: // ［
          mapped = '[';
        case 0x3011: // 】
        case 0xFF3D: // ］
          mapped = ']';
        case 0xFF5B: // ｛
          mapped = '{';
        case 0xFF5D: // ｝
          mapped = '}';
        case 0x300A: // 《
        case 0x3008: // 〈
        case 0x300C: // 「
        case 0x300E: // 『
          mapped = preserveQuotes ? '"' : '\u00AB';
        case 0x300B: // 》
        case 0x3009: // 〉
        case 0x300D: // 」
        case 0x300F: // 』
          mapped = preserveQuotes ? '"' : '\u00BB';
        case 0xFF5E: // ～
          mapped = '~';
        case 0x3000: // 　
          mapped = ' ';
        case 0x30FB: // ・
          mapped = '\u00B7';
        case 0xFF05: // ％
          mapped = '%';
        case 0xFF0B: // ＋
          mapped = '+';
        case 0xFF0D: // －
          mapped = '-';
        case 0xFF0F: // ／
          mapped = '/';
        case 0xFF06: // ＆
          mapped = '&';
        case 0xFF20: // ＠
          mapped = '@';
        case 0xFF03: // ＃
          mapped = '#';
        case 0xFF1D: // ＝
          mapped = '=';
        case 0xFF0A: // ＊
          mapped = '*';
        case 0xFF5C: // ｜
          mapped = '|';
      }

      if (mapped != null) {
        sb.write(mapped);
        final next = i + 1 < runes.length ? runes[i + 1] : nextAfter;
        if (needsTrailingSpaceIfTight && next != 0) {
          final prev = i > 0 ? runes[i - 1] : 0;
          final insideNumber =
              (mapped == ',' || mapped == '.' || mapped == ':') &&
              _isDigitRune(prev) &&
              _isDigitRune(next);
          if (!insideNumber && !_isSpaceOrClosingRune(next)) {
            sb.write(' ');
          }
        }
      } else {
        sb.writeCharCode(code);
      }
    }
    return sb.toString();
  }

  static bool _isDigitRune(int r) =>
      (r >= 0x30 && r <= 0x39) || (r >= 0xFF10 && r <= 0xFF19);

  static bool _isWordLikeRune(int r) =>
      (r >= 0x30 && r <= 0x39) ||
      (r >= 0x41 && r <= 0x5A) ||
      (r >= 0x61 && r <= 0x7A) ||
      (r >= 0x00C0 && r <= 0x024F);

  static bool _isSpaceOrClosingRune(int r) =>
      r == 0x20 ||
      r == 0x09 ||
      r == 0x0A ||
      r == 0x0D ||
      r == 0x3000 ||
      r == 0x29 || // )
      r == 0x5D || // ]
      r == 0x7D || // }
      r == 0x22 || // "
      r == 0x27 || // '
      r == 0x00BB || // »
      r == 0xFF09 || // ）
      r == 0x3011 || // 】
      r == 0x2C || // ,
      r == 0x2E || // .
      r == 0x3B || // ;
      r == 0x3A || // :
      r == 0x3F || // ?
      r == 0x21 || // !
      r == 0xFF0C || // ，
      r == 0x3002 || // 。
      r == 0xFF1F || // ？
      r == 0xFF01 || // ！
      r == 0xFF1B || // ；
      r == 0xFF1A || // ：
      r == 0x3001; // 、

  /// Converts Traditional Uyghur (UEY) text into ULY 2008 Latin script.
  ///
  /// Preserves `{0}` placeholders, URLs, and existing Latin/ASCII acronym
  /// casing verbatim. Uses ASCII `'` (`U+0027`) for glottal stops and
  /// normalizes Arabic/Chinese full-width punctuation to ASCII half-width.
  /// Returns [text] unchanged if the pack is not loaded.
  static String convert(
    String text, {
    bool preserveQuotes = false,
    bool capitalizeSentences = false,
  }) {
    if (text.isEmpty || !_loaded) return text;

    final out = StringBuffer();
    var cursor = 0;
    var capNext = true;
    for (final match in _tokenOrPlaceholderRe.allMatches(text)) {
      if (match.start > cursor) {
        final rawSeg = text.substring(cursor, match.start);
        var seg = _convertSegment(rawSeg, preserveQuotes: preserveQuotes);
        seg = _normalizeUlyPunctuationSegment(
          seg,
          preserveQuotes: preserveQuotes,
        );
        if (capitalizeSentences) {
          seg = _restoreProperNounCasing(seg);
          final cap = _capitalizeWithState(seg, capNext);
          seg = cap.$1;
          capNext = cap.$2;
        }
        out.write(seg);
      }
      // Preserve URLs and {0} placeholders verbatim without casing edits.
      out.write(match.group(0)!);
      capNext = false;
      cursor = match.end;
    }
    if (cursor < text.length) {
      final rawSeg = text.substring(cursor);
      var seg = _convertSegment(rawSeg, preserveQuotes: preserveQuotes);
      seg = _normalizeUlyPunctuationSegment(
        seg,
        preserveQuotes: preserveQuotes,
      );
      if (capitalizeSentences) {
        seg = _restoreProperNounCasing(seg);
        final cap = _capitalizeWithState(seg, capNext);
        seg = cap.$1;
      }
      out.write(seg);
    }

    return out.toString();
  }

  static String _convertSegment(
    String text, {
    required bool preserveQuotes,
  }) {
    final norm = sanitizeArabic(text);
    final out = StringBuffer();
    var aldiN = false;
    var aldiZ = false;
    var skip = true;

    for (final code in norm.runes) {
      switch (code) {
        case 0x0626: // ئ (Hamza)
          aldiN = false;
          aldiZ = false;
          if (!skip) out.write("'");
        case 0x0632: // ز
          aldiN = false;
          aldiZ = true;
          skip = false;
          out.write('z');
        case 0x06BE: // ھ
          out.write(aldiZ ? "'h" : 'h');
          aldiN = false;
          aldiZ = false;
          skip = false;
        case 0x063A: // غ
          out.write(aldiN ? "'gh" : 'gh');
          aldiN = false;
          aldiZ = false;
          skip = false;
        case 0x06AF: // گ
          out.write(aldiN ? "'g" : 'g');
          aldiN = false;
          aldiZ = false;
          skip = false;
        case 0x0646: // ن
          out.write('n');
          aldiN = true;
          aldiZ = false;
          skip = false;
        default:
          aldiN = false;
          aldiZ = false;
          final mapped = _arToUl[code];
          if (mapped != null) {
            out.write(mapped);
            skip = false;
          } else {
            // Only apply native Arabic punctuation here; let Chinese full-width
            // marks flow into `_normalizeUlyPunctuationSegment` so they receive
            // proper post-punctuation spacing (e.g. `a，b` -> `a, b`).
            final isArabicPunct =
                code == 0x060C || // ،
                code == 0x061B || // ؛
                code == 0x061F || // ؟
                code == 0x06D4 || // ۔
                code == 0x066D; // ٭
            final punct =
                (isArabicPunct ? _arPunctBase[code] : null) ??
                (!preserveQuotes ? _arQuoteToGuill[code] : null);
            out.write(punct ?? String.fromCharCode(code));
            skip = true;
          }
      }
    }
    return out.toString();
  }

  static String _restoreProperNounCasing(String text) {
    if (_properNounCasing.isEmpty || text.isEmpty) return text;
    return text.replaceAllMapped(_asciiWordRe, (match) {
      final raw = match.group(0)!;
      final lower = raw.toLowerCase();
      return _properNounCasing[lower] ?? raw;
    });
  }

  /// Capitalizes sentence starts in ULY text, including `é→É`, `ö→Ö`, `ü→Ü`.
  static String capitalizeSentences(String text) =>
      _capitalizeWithState(text, true).$1;

  static (String, bool) _capitalizeWithState(String text, bool initialCap) {
    if (text.isEmpty) return ('', initialCap);
    final sb = StringBuffer();
    var capNext = initialCap;
    for (final code in text.runes) {
      final ch = String.fromCharCode(code);
      final isUlyLower =
          (code >= 0x61 && code <= 0x7A) ||
          ch == 'é' ||
          ch == 'ö' ||
          ch == 'ü';
      final isUpper =
          (code >= 0x41 && code <= 0x5A) ||
          ch == 'É' ||
          ch == 'Ö' ||
          ch == 'Ü';
      final isDigit = code >= 0x30 && code <= 0x39;

      if (capNext && isUlyLower) {
        sb.write(ch.toUpperCase());
        capNext = false;
      } else if (capNext && (isUpper || isDigit)) {
        sb.write(ch);
        capNext = false;
      } else if (ch == '.' || ch == '!' || ch == '?' || ch == '\n') {
        sb.write(ch);
        capNext = true;
      } else {
        sb.write(ch);
      }
    }
    return (sb.toString(), capNext);
  }
}
