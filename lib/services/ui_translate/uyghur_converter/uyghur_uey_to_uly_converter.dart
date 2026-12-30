// Pure-Dart interpreter for Traditional Uyghur (UEY) -> Uyghur Latin (ULY 2008).
//
// Zero hardcoded mapping tables live in Dart source: all character maps,
// homoglyph normalization rules, punctuation maps, proper-noun casing rules,
// and offline UI glossary entries are loaded dynamically from the on-demand
// `uey_to_uly_pack.json.gz` pack via [TransliteratorPackManager].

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
  static String? lookupOfflineUi(String source) {
    if (!_loaded) return null;
    return _uiGlossary[source];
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

  /// Converts Traditional Uyghur (UEY) text into ULY 2008 Latin script.
  ///
  /// Preserves `{0}` placeholders, URLs, and existing Latin/ASCII acronym
  /// casing verbatim. Returns [text] unchanged if the pack is not loaded.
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
          if (!skip) out.write('\u2019');
        case 0x0632: // ز
          aldiN = false;
          aldiZ = true;
          skip = false;
          out.write('z');
        case 0x06BE: // ھ
          out.write(aldiZ ? '\u2019h' : 'h');
          aldiN = false;
          aldiZ = false;
          skip = false;
        case 0x063A: // غ
          out.write(aldiN ? '\u2019gh' : 'gh');
          aldiN = false;
          aldiZ = false;
          skip = false;
        case 0x06AF: // گ
          out.write(aldiN ? '\u2019g' : 'g');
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
            final punct =
                _arPunctBase[code] ??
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
