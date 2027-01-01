// Pure-Dart punctuation normalizer covering all 159 target languages in
// [appLanguages].
//
// Core problem solved:
// PiliBabel sets `Locale("zh", "CN")` globally, so East Asian Ambiguous
// characters like curly quotes (`’` U+2019, `‘` U+2018, `“` U+201C, `”` U+201D)
// render as 1.00em full-width CJK glyphs in Chinese system fonts (e.g. MS YaHei
// U+2019 = 2048/2048), and LLM outputs translated from Simplified Chinese often
// leak full-width Chinese punctuation (`，`, `。`, `、`, `：`, `；`, `？`, `！`,
// `（`, `）`, `【`, `】`, `《`, `》`, `「`, `」`, `『`, `』`, `～`, `　`, etc.)
// into non-CJK languages.
//
// Every language is explicitly assigned a [PunctuationProfile] so every target
// script displays its own idiomatic punctuation while preserving URLs, emails,
// placeholders (`{0}`, `%s`, `%d`), inline code spans, and numeric formats
// (`1,000`, `3.14`, `12:30`).

/// Native punctuation regime for a target language.
enum PunctuationProfile {
  /// Simplified/Traditional Chinese & Chinese-character Sinitic varieties.
  cjkChinese,

  /// Japanese (`、`, `。`, `「」`, `『』`, `・`).
  cjkJapanese,

  /// Uyghur Latin (`ug-Latn` / ULY 2008): strict ASCII `'` for glottal stops
  /// and ASCII half-width punctuation (also maps `ʼ` U+02BC to `'`).
  uyghurLatin,

  /// English (Shavian script): ASCII half-width punctuation; preserves namer
  /// dot `·` (U+00B7) and ring `⸰` (U+2E30).
  shavian,

  /// Traditional Mongolian (`mn-Mong`): `᠂`, `᠃`, `᠄`, `᠅`, `᠁`.
  mongolianTraditional,

  /// Tibetan (`bo`): preserves `U+0F00–U+0F1F`; maps `。` to `།`.
  tibetan,

  /// Myanmar (`mya-mymr`): `၊` and `။`.
  myanmar,

  /// Khmer (`khm-khmr`): `។` and `៕`.
  khmer,

  /// Ethiopic (`amh-ethi`, `tir-ethi`): `፣`, `።`, `፤`, `፥`, `፧`.
  ethiopic,

  /// Armenian (`hye-armn`, `hyw-armn`): `։`, `՝`, `՞`, `՜`, `«`, `»`.
  armenian,

  /// Indic scripts using danda `।` (U+0964) for sentence stops.
  indicDanda,

  /// Arabic/Persian/Uyghur(UEY)/Kurdish/Pashto/Sindhi/South Azerbaijani:
  /// `،`, `؛`, `؟`, `«»`, `.`.
  arabicStandard,

  /// Urdu (`urd-arab`): same as [arabicStandard] except full stop is `۔` (U+06D4).
  urduFullStop,

  /// Thaana (`div-thaa`): Arabic comma/semicolon/question (`،`, `؛`, `؟`), `.`.
  thaana,

  /// Latin (non-ULY), Cyrillic, Greek, Georgian, Hebrew, Korean, Thai, Lao,
  /// Dravidian/Gujarati/Sinhala: crisp half-width ASCII punctuation, no 1.00em
  /// CJK curly quotes or full-width Chinese punctuation.
  halfwidthWestern,
}

/// Explicit punctuation profile mapping for all non-[PunctuationProfile.halfwidthWestern]
/// codes. Every remaining language in `appLanguages` is audited in tests as
/// [PunctuationProfile.halfwidthWestern].
const Map<String, PunctuationProfile> kLanguagePunctuationProfiles =
    <String, PunctuationProfile>{
      // cjkChinese (6)
      'zh-CN': PunctuationProfile.cjkChinese,
      'zh-TW': PunctuationProfile.cjkChinese,
      'yue-Hant': PunctuationProfile.cjkChinese,
      'wuu-Hans': PunctuationProfile.cjkChinese,
      'wuu-Hant': PunctuationProfile.cjkChinese,
      'nan-TW': PunctuationProfile.cjkChinese,
      // cjkJapanese (1)
      'ja': PunctuationProfile.cjkJapanese,
      // uyghurLatin (1)
      'ug-Latn': PunctuationProfile.uyghurLatin,
      // shavian (1)
      'en-Shaw': PunctuationProfile.shavian,
      // mongolianTraditional (1)
      'mn-Mong': PunctuationProfile.mongolianTraditional,
      // tibetan (1)
      'bo': PunctuationProfile.tibetan,
      // myanmar (1)
      'mya-mymr': PunctuationProfile.myanmar,
      // khmer (1)
      'khm-khmr': PunctuationProfile.khmer,
      // ethiopic (2)
      'amh-ethi': PunctuationProfile.ethiopic,
      'tir-ethi': PunctuationProfile.ethiopic,
      // armenian (2)
      'hye-armn': PunctuationProfile.armenian,
      'hyw-armn': PunctuationProfile.armenian,
      // indicDanda (8)
      'hi': PunctuationProfile.indicDanda,
      'mar-deva': PunctuationProfile.indicDanda,
      'npi-deva': PunctuationProfile.indicDanda,
      'anp-deva': PunctuationProfile.indicDanda,
      'ben-beng': PunctuationProfile.indicDanda,
      'asm-beng': PunctuationProfile.indicDanda,
      'pan-guru': PunctuationProfile.indicDanda,
      'ory-orya': PunctuationProfile.indicDanda,
      // arabicStandard (12)
      'ar': PunctuationProfile.arabicStandard,
      'ary-arab': PunctuationProfile.arabicStandard,
      'arz-arab': PunctuationProfile.arabicStandard,
      'ars-arab': PunctuationProfile.arabicStandard,
      'apc-arab': PunctuationProfile.arabicStandard,
      'fas-arab': PunctuationProfile.arabicStandard,
      'ug': PunctuationProfile.arabicStandard,
      'pbt-arab': PunctuationProfile.arabicStandard,
      'ckb-arab': PunctuationProfile.arabicStandard,
      'sdh-arab': PunctuationProfile.arabicStandard,
      'snd-arab': PunctuationProfile.arabicStandard,
      'azb-arab': PunctuationProfile.arabicStandard,
      // urduFullStop (1)
      'urd-arab': PunctuationProfile.urduFullStop,
      // thaana (1)
      'div-thaa': PunctuationProfile.thaana,
    };

/// Resolves the [PunctuationProfile] for any language code in `appLanguages`.
PunctuationProfile punctuationProfileForLanguage(String langCode) =>
    kLanguagePunctuationProfiles[langCode] ??
    PunctuationProfile.halfwidthWestern;

final RegExp _protectedSpanRe = RegExp(
  r'https?://[^\s<>"{}|\\^`\[\]]+'
  r'|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
  r'|\{[A-Za-z0-9_]+\}'
  r'|%[sd]'
  r'|`[^`]+`',
);

/// Normalizes punctuation inside [text] to match [langCode]'s native script
/// conventions, protecting URLs, emails, placeholders, and inline code spans.
String normalizePunctuation(String text, String langCode) {
  if (text.isEmpty) return text;
  final profile = punctuationProfileForLanguage(langCode);
  if (profile == PunctuationProfile.cjkChinese) return text;

  final out = StringBuffer();
  var cursor = 0;
  for (final match in _protectedSpanRe.allMatches(text)) {
    if (match.start > cursor) {
      out.write(
        _normalizeSegment(
          text.substring(cursor, match.start),
          profile,
          nextAfter: match.group(0)!.runes.first,
        ),
      );
    }
    out.write(match.group(0)!);
    cursor = match.end;
  }
  if (cursor < text.length) {
    out.write(_normalizeSegment(text.substring(cursor), profile));
  }
  return out.toString();
}

String _normalizeSegment(
  String seg,
  PunctuationProfile profile, {
  int nextAfter = 0,
}) {
  if (profile == PunctuationProfile.cjkJapanese) {
    return _normalizeJapaneseSegment(seg);
  }
  if (profile == PunctuationProfile.mongolianTraditional) {
    return _normalizeMongolianSegment(seg);
  }

  final runes = seg.runes.toList(growable: false);
  final sb = StringBuffer();

  for (var i = 0; i < runes.length; i++) {
    final code = runes[i];

    // Collapse double CJK ellipsis `……` (U+2026 U+2026) -> `...` for non-CJK.
    if (code == 0x2026 && i + 1 < runes.length && runes[i + 1] == 0x2026) {
      sb.write('...');
      i++;
      continue;
    }

    // Full-width ASCII digits/letters -> standard ASCII half-width.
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

    final prev = i > 0 ? runes[i - 1] : 0;
    final next = i + 1 < runes.length ? runes[i + 1] : nextAfter;

    switch (profile) {
      case PunctuationProfile.arabicStandard:
      case PunctuationProfile.urduFullStop:
      case PunctuationProfile.thaana:
        _writeArabicFamilyRune(sb, code, prev, next, profile);
      case PunctuationProfile.indicDanda:
        _writeIndicDandaRune(sb, code, prev, next);
      case PunctuationProfile.tibetan:
        _writeTibetanRune(sb, code, next);
      case PunctuationProfile.myanmar:
        _writeMyanmarRune(sb, code, prev, next);
      case PunctuationProfile.khmer:
        _writeKhmerRune(sb, code, prev, next);
      case PunctuationProfile.ethiopic:
        _writeEthiopicRune(sb, code, prev, next);
      case PunctuationProfile.armenian:
        _writeArmenianRune(sb, code, prev, next);
      case PunctuationProfile.uyghurLatin:
        _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: true);
      case PunctuationProfile.shavian:
      case PunctuationProfile.halfwidthWestern:
        _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
      case PunctuationProfile.cjkChinese:
      case PunctuationProfile.cjkJapanese:
      case PunctuationProfile.mongolianTraditional:
        sb.writeCharCode(code);
    }
  }
  return sb.toString();
}

String _normalizeJapaneseSegment(String seg) {
  final sb = StringBuffer();
  for (final code in seg.runes) {
    switch (code) {
      case 0xFF0C: // Chinese full-width comma -> Japanese ideographic comma
        sb.write('\u3001'); // 、
      case 0x300A: // 《 -> 『
        sb.write('\u300E');
      case 0x300B: // 》 -> 』
        sb.write('\u300F');
      default:
        sb.writeCharCode(code);
    }
  }
  return sb.toString();
}

String _normalizeMongolianSegment(String seg) {
  final runes = seg.runes.toList(growable: false);
  final sb = StringBuffer();
  for (var i = 0; i < runes.length; i++) {
    final code = runes[i];
    if (code == 0x2026 && i + 1 < runes.length && runes[i + 1] == 0x2026) {
      sb.write('\u1801'); // ᠁
      i++;
      continue;
    }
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
    switch (code) {
      case 0xFF0C: // ，
      case 0x3001: // 、
      case 0xFF1B: // ；
      case 0xFF1F: // ？
        sb.write('\u1802'); // ᠂
      case 0x3002: // 。
        sb.write('\u1803'); // ᠃
      case 0xFF1A: // ：
        sb.write('\u1804'); // ᠄
      case 0xFF01: // ！
        sb.write('\u1805'); // ᠅
      case 0x2026: // …
        sb.write('\u1801'); // ᠁
      case 0xFF08: // （
        sb.write('(');
      case 0xFF09: // ）
        sb.write(')');
      case 0x3010: // 【
      case 0xFF3B: // ［
        sb.write('[');
      case 0x3011: // 】
      case 0xFF3D: // ］
        sb.write(']');
      case 0x300A: // 《
      case 0x300B: // 》
      case 0x3008: // 〈
      case 0x3009: // 〉
      case 0x300C: // 「
      case 0x300D: // 」
      case 0x300E: // 『
      case 0x300F: // 』
      case 0x201C: // “
      case 0x201D: // ”
      case 0x201E: // „
      case 0x201F: // ‟
      case 0xFF02: // ＂
        sb.write('"');
      case 0x2018: // ‘
      case 0x2019: // ’
      case 0x201A: // ‚
      case 0x201B: // ‛
      case 0xFF07: // ＇
        sb.write("'");
      case 0xFF5E: // ～
        sb.write('~');
      case 0x3000: // 　
        sb.write(' ');
      case 0x30FB: // ・
        sb.write('\u00B7');
      default:
        if (!_writeFullwidthAsciiSymbol(sb, code)) {
          sb.writeCharCode(code);
        }
    }
  }
  return sb.toString();
}

void _writeWesternRune(
  StringBuffer sb,
  int code,
  int prev,
  int next, {
  required bool mapModifierApostrophe,
}) {
  if (mapModifierApostrophe && code == 0x02BC) {
    sb.write("'");
    return;
  }
  switch (code) {
    case 0x2018: // ‘
    case 0x2019: // ’
    case 0x201A: // ‚
    case 0x201B: // ‛
    case 0xFF07: // ＇
      sb.write("'");
    case 0x201C: // “
    case 0x201D: // ”
    case 0x201E: // „
    case 0x201F: // ‟
    case 0xFF02: // ＂
    case 0x300A: // 《
    case 0x300B: // 》
    case 0x3008: // 〈
    case 0x3009: // 〉
    case 0x300C: // 「
    case 0x300D: // 」
    case 0x300E: // 『
    case 0x300F: // 』
      sb.write('"');
    case 0xFF0C: // ，
    case 0x3001: // 、
      _writeWithTightSpace(sb, ',', prev, next, numericSensitive: true);
    case 0x3002: // 。
      _writeWithTightSpace(sb, '.', prev, next, numericSensitive: true);
    case 0xFF1A: // ：
      _writeWithTightSpace(sb, ':', prev, next, numericSensitive: true);
    case 0xFF1B: // ；
      _writeWithTightSpace(sb, ';', prev, next, numericSensitive: false);
    case 0xFF1F: // ？
      _writeWithTightSpace(sb, '?', prev, next, numericSensitive: false);
    case 0xFF01: // ！
      _writeWithTightSpace(sb, '!', prev, next, numericSensitive: false);
    case 0xFF08: // （
      if (_isWordLikeForParen(prev)) sb.write(' ');
      sb.write('(');
    case 0xFF09: // ）
      sb.write(')');
    case 0x3010: // 【
    case 0xFF3B: // ［
      sb.write('[');
    case 0x3011: // 】
    case 0xFF3D: // ］
      sb.write(']');
    case 0xFF5B: // ｛
      sb.write('{');
    case 0xFF5D: // ｝
      sb.write('}');
    case 0xFF5E: // ～
      sb.write('~');
    case 0x3000: // 　
      sb.write(' ');
    case 0x30FB: // ・
      sb.write('\u00B7');
    default:
      if (!_writeFullwidthAsciiSymbol(sb, code)) {
        sb.writeCharCode(code);
      }
  }
}

void _writeIndicDandaRune(StringBuffer sb, int code, int prev, int next) {
  if (code == 0x3002) {
    final useDanda = _isIndicDandaScript(prev);
    _writeWithTightSpace(
      sb,
      useDanda ? '\u0964' : '.', // ।
      prev,
      next,
      numericSensitive: !useDanda,
    );
    return;
  }
  _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
}

void _writeArabicFamilyRune(
  StringBuffer sb,
  int code,
  int prev,
  int next,
  PunctuationProfile profile,
) {
  final isUrdu = profile == PunctuationProfile.urduFullStop;
  switch (code) {
    case 0xFF0C: // ，
    case 0x3001: // 、
      _writeWithTightSpace(sb, '\u060C', prev, next, numericSensitive: false);
    case 0xFF1B: // ；
      _writeWithTightSpace(sb, '\u061B', prev, next, numericSensitive: false);
    case 0xFF1F: // ？
      _writeWithTightSpace(sb, '\u061F', prev, next, numericSensitive: false);
    case 0x3002: // 。
      _writeWithTightSpace(
        sb,
        isUrdu ? '\u06D4' : '.', // ۔ or .
        prev,
        next,
        numericSensitive: !isUrdu,
      );
    case 0xFF1A: // ：
      _writeWithTightSpace(sb, ':', prev, next, numericSensitive: true);
    case 0xFF01: // ！
      _writeWithTightSpace(sb, '!', prev, next, numericSensitive: false);
    case 0xFF08: // （
      sb.write('(');
    case 0xFF09: // ）
      sb.write(')');
    case 0x3010: // 【
    case 0xFF3B: // ［
      sb.write('[');
    case 0x3011: // 】
    case 0xFF3D: // ］
      sb.write(']');
    case 0x300A: // 《
    case 0x300C: // 「
    case 0x300E: // 『
      sb.write('\u00AB'); // «
    case 0x300B: // 》
    case 0x300D: // 」
    case 0x300F: // 』
      sb.write('\u00BB'); // »
    case 0x201C: // “
    case 0x201D: // ”
    case 0x201E: // „
    case 0x201F: // ‟
    case 0xFF02: // ＂
      sb.write('"');
    case 0x2018: // ‘
    case 0x2019: // ’
    case 0x201A: // ‚
    case 0x201B: // ‛
    case 0xFF07: // ＇
      sb.write("'");
    case 0xFF5E: // ～
      sb.write('~');
    case 0x3000: // 　
      sb.write(' ');
    case 0x30FB: // ・
      sb.write('\u00B7');
    case 0x002C: // ASCII comma -> Arabic comma after Arabic/Thaana letter
      final betweenDigits = _isDigitRune(prev) && _isDigitRune(next);
      if (!betweenDigits && _isArabicOrThaanaRune(prev)) {
        sb.write('\u060C');
      } else {
        sb.write(',');
      }
    case 0x003B: // ASCII semicolon
      sb.write(_isArabicOrThaanaRune(prev) ? '\u061B' : ';');
    case 0x003F: // ASCII question mark
      sb.write(_isArabicOrThaanaRune(prev) ? '\u061F' : '?');
    default:
      if (!_writeFullwidthAsciiSymbol(sb, code)) {
        sb.writeCharCode(code);
      }
  }
}

void _writeTibetanRune(StringBuffer sb, int code, int next) {
  switch (code) {
    case 0x3002: // 。
      sb.write('\u0F0D'); // །
    case 0xFF0C: // ，
    case 0x3001: // 、
      sb.write('\u0F0D');
      if (next != 0 && !_isSpaceOrClosingRune(next)) {
        sb.write(' ');
      }
    default:
      _writeWesternRune(sb, code, 0, next, mapModifierApostrophe: false);
  }
}

void _writeMyanmarRune(StringBuffer sb, int code, int prev, int next) {
  switch (code) {
    case 0xFF0C: // ，
    case 0x3001: // 、
      sb.write('\u104A'); // ၊
    case 0x3002: // 。
      sb.write('\u104B'); // ။
    default:
      _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
  }
}

void _writeKhmerRune(StringBuffer sb, int code, int prev, int next) {
  switch (code) {
    case 0x3002: // 。
      sb.write('\u17D4'); // ។
    default:
      _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
  }
}

void _writeEthiopicRune(StringBuffer sb, int code, int prev, int next) {
  switch (code) {
    case 0xFF0C: // ，
    case 0x3001: // 、
      sb.write('\u1363'); // ፣
    case 0x3002: // 。
      sb.write('\u1362'); // ።
    case 0xFF1B: // ；
      sb.write('\u1364'); // ፤
    case 0xFF1A: // ：
      sb.write('\u1365'); // ፥
    default:
      _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
  }
}

void _writeArmenianRune(StringBuffer sb, int code, int prev, int next) {
  switch (code) {
    case 0x3002: // 。
      sb.write('\u0589'); // ։
    case 0x300A: // 《
      sb.write('\u00AB'); // «
    case 0x300B: // 》
      sb.write('\u00BB'); // »
    default:
      _writeWesternRune(sb, code, prev, next, mapModifierApostrophe: false);
  }
}

void _writeWithTightSpace(
  StringBuffer sb,
  String ch,
  int prev,
  int next, {
  required bool numericSensitive,
}) {
  sb.write(ch);
  if (next == 0 || _isSpaceOrClosingRune(next)) return;
  if (numericSensitive && _isDigitRune(prev) && _isDigitRune(next)) return;
  sb.write(' ');
}

bool _writeFullwidthAsciiSymbol(StringBuffer sb, int code) {
  final replacement = switch (code) {
    0xFF05 => '%',
    0xFF0B => '+',
    0xFF0D => '-',
    0xFF0F => '/',
    0xFF06 => '&',
    0xFF20 => '@',
    0xFF03 => '#',
    0xFF1D => '=',
    0xFF0A => '*',
    0xFF5C => '|',
    _ => null,
  };
  if (replacement == null) return false;
  sb.write(replacement);
  return true;
}

bool _isDigitRune(int r) =>
    (r >= 0x30 && r <= 0x39) || (r >= 0xFF10 && r <= 0xFF19);

bool _isWordLikeForParen(int r) =>
    (r >= 0x30 && r <= 0x39) ||
    (r >= 0x41 && r <= 0x5A) ||
    (r >= 0x61 && r <= 0x7A) ||
    (r >= 0x00C0 && r <= 0x024F) ||
    (r >= 0x0400 && r <= 0x04FF) ||
    (r >= 0xAC00 && r <= 0xD7AF);

bool _isIndicDandaScript(int r) =>
    (r >= 0x0900 && r <= 0x09FF) || // Devanagari + Bengali
    (r >= 0x0A00 && r <= 0x0A7F) || // Gurmukhi
    (r >= 0x0B00 && r <= 0x0B7F); // Odia

bool _isArabicOrThaanaRune(int r) =>
    (r >= 0x0600 && r <= 0x06FF) ||
    (r >= 0x0750 && r <= 0x07BF) || // Arabic Supplement + Thaana
    (r >= 0x08A0 && r <= 0x08FF) ||
    (r >= 0xFB50 && r <= 0xFDFF) ||
    (r >= 0xFE70 && r <= 0xFEFF);

bool _isSpaceOrClosingRune(int r) =>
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
    r == 0x300B || // 》
    r == 0x300D || // 」
    r == 0x300F || // 』
    r == 0x2C || // ,
    r == 0x2E || // .
    r == 0x3B || // ;
    r == 0x3A || // :
    r == 0x3F || // ?
    r == 0x21 || // !
    r == 0x060C || // ،
    r == 0x061B || // ؛
    r == 0x061F || // ؟
    r == 0x06D4 || // ۔
    r == 0x0964 || // ।
    r == 0xFF0C || // ，
    r == 0x3002 || // 。
    r == 0xFF1F || // ？
    r == 0xFF01 || // ！
    r == 0xFF1B || // ；
    r == 0xFF1A || // ：
    r == 0x3001; // 、

/// Localized list join separator for UI lists (e.g. tags, warnings, pages).
String localizedListSeparator(String langCode) =>
    switch (punctuationProfileForLanguage(langCode)) {
      PunctuationProfile.cjkChinese ||
      PunctuationProfile.cjkJapanese => '\u3001', // 、
      PunctuationProfile.arabicStandard ||
      PunctuationProfile.urduFullStop ||
      PunctuationProfile.thaana => '\u060C ', // ، 
      PunctuationProfile.mongolianTraditional => '\u1802 ', // ᠂ 
      PunctuationProfile.ethiopic => '\u1363 ', // ፣ 
      PunctuationProfile.myanmar => '\u104A ', // ၊ 
      PunctuationProfile.uyghurLatin ||
      PunctuationProfile.shavian ||
      PunctuationProfile.tibetan ||
      PunctuationProfile.khmer ||
      PunctuationProfile.armenian ||
      PunctuationProfile.indicDanda ||
      PunctuationProfile.halfwidthWestern => ', ',
    };

/// Localized colon separator (e.g. `IP Location: ...`, `Current: ...`).
String localizedColonSeparator(String langCode) =>
    switch (punctuationProfileForLanguage(langCode)) {
      PunctuationProfile.cjkChinese ||
      PunctuationProfile.cjkJapanese => '\uFF1A', // ：
      PunctuationProfile.mongolianTraditional => '\u1804 ', // ᠄ 
      PunctuationProfile.ethiopic => '\u1365 ', // ፥ 
      PunctuationProfile.uyghurLatin ||
      PunctuationProfile.shavian ||
      PunctuationProfile.tibetan ||
      PunctuationProfile.myanmar ||
      PunctuationProfile.khmer ||
      PunctuationProfile.armenian ||
      PunctuationProfile.indicDanda ||
      PunctuationProfile.arabicStandard ||
      PunctuationProfile.urduFullStop ||
      PunctuationProfile.thaana ||
      PunctuationProfile.halfwidthWestern => ': ',
    };

/// Concise system-prompt rule reminding translation models to use native
/// punctuation instead of leaking Chinese full-width marks or curly quotes.
String buildPunctuationPromptRule(String langCode) =>
    switch (punctuationProfileForLanguage(langCode)) {
      PunctuationProfile.cjkChinese => '',
      PunctuationProfile.cjkJapanese =>
        '标点规范：使用自然日语标点（、。・「」『』），不要混入中文全角逗号「，」或书名号「《》」。',
      PunctuationProfile.uyghurLatin =>
        "标点规范：使用标准半角拉丁标点（, . : ; ? ! ( )），隔音符与撇号一律用 ASCII 半角直撇号 '（禁止弯引号 ’ 或中文全角标点）。",
      PunctuationProfile.shavian =>
        "标点规范：使用标准英文半角标点（, . : ; ? ! ' \" ( )），不要输出中文全角标点或弯引号。",
      PunctuationProfile.arabicStandard =>
        '标点规范：使用标准阿拉伯语标点（، ؛ ؟ «»），不要输出中文全角标点。',
      PunctuationProfile.urduFullStop =>
        '标点规范：使用乌尔都语标点（، ؛ ؟ ۔），不要输出中文全角标点。',
      PunctuationProfile.thaana =>
        '标点规范：使用迪维希语标点（، ؛ ؟），不要输出中文全角标点。',
      PunctuationProfile.mongolianTraditional =>
        '标点规范：使用传统蒙古文标点（᠂ ᠃ ᠄ ᠅ ᠁），不要输出中文全角标点。',
      PunctuationProfile.tibetan =>
        '标点规范：使用藏文标点（། 等），不要输出中文全角标点。',
      PunctuationProfile.myanmar =>
        '标点规范：使用缅甸文标点（၊ ။），不要输出中文全角标点。',
      PunctuationProfile.khmer =>
        '标点规范：使用高棉文标点（។），不要输出中文全角标点。',
      PunctuationProfile.ethiopic =>
        '标点规范：使用埃塞俄比亚文标点（፣ ። ፤ ፥），不要输出中文全角标点。',
      PunctuationProfile.armenian =>
        '标点规范：使用亚美尼亚文标点（։ «»），不要输出中文全角标点。',
      PunctuationProfile.indicDanda =>
        '标点规范：句号使用该文字标准的 Danda（।），其余使用半角标点，不要输出中文全角标点或弯引号。',
      PunctuationProfile.halfwidthWestern =>
        "标点规范：一律使用目标语言规范的半角标点（, . : ; ? ! ( ) \" '），严禁输出中文全角标点（，。、：；？！（））或中文弯引号（‘’“”）。",
    };
