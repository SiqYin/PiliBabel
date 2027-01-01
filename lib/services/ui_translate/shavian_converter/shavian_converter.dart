/// Pure Dart port of `shavian-transliteratar/web/engine.js` forward pipeline
/// (v1.0.0: ReadLex and General American spelling standards).
///
/// Zero pre-bundled dictionary: rules, tables, the CMUdict-derived lexicon and
/// the ReadLex lexicon are loaded dynamically from the on-demand
/// `en_shaw_pack.zip` (`shavian_pack.json.gz`, payload version 2).
///
/// Two spelling standards:
/// * ReadLex (`mode: 'readlex'`, default): spelling and IPA come from the
///   ReadLex lexicon; words it lacks fall through to the General American
///   speller.
/// * General American (`mode: 'ga'` / `'us'`): CMUdict pronunciations spelled
///   with the ReadLex conventions (r-coloured ligatures, LOT = On 𐑪,
///   unstressed vowels, final happy vowel); when a ReadLex spelling differs
///   only by convention (`sameSounds`) the conventional spelling is kept.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_g2p.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_numbers.dart';
import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_phonetics.dart';

class ShavianSegment {
  const ShavianSegment({required this.text, this.isWord = false, this.status});

  final String text;
  final bool isWord;
  final String? status;
}

class ShavianResult {
  const ShavianResult({
    required this.shavian,
    required this.segments,
    required this.ipa,
    required this.unknown,
  });

  final String shavian;
  final List<ShavianSegment> segments;
  final String ipa;
  final List<String> unknown;
}

class _LexEntry {
  const _LexEntry(this.phones, this.variants);
  final List<ShavianPhone> phones;
  final List<List<ShavianPhone>> variants;
}

class _SpellOption {
  const _SpellOption(this.shavian, this.ipa, [this.phones]);
  final String shavian;
  final String ipa;
  final List<ShavianPhone>? phones;
}

class _ReadlexEntry {
  const _ReadlexEntry(this.rp, this.us, this.options);
  final int rp;
  final int us;
  final List<_SpellOption> options;
}

class _CurrencySpec {
  const _CurrencySpec(this.one, this.many, this.cent, this.cents);
  final String one;
  final String many;
  final String cent;
  final String cents;
}

abstract final class ShavianConverter {
  /// Current spelling standard (`'readlex'` or `'ga'`), kept in sync with the
  /// user preference by the settings controller / pack manager.
  static String standard = 'readlex';

  static const String standardReadlex = 'readlex';
  static const String standardGeneralAmerican = 'ga';

  static Map<String, String> _phByChar = <String, String>{};
  static Map<String, String> _charByPh = <String, String>{};
  static Map<String, String> _abbrevMap = <String, String>{};
  static String _namerDot = '\u00b7';
  static Map<String, String> _lexMap = <String, String>{};
  static Map<String, List<String>> _varMap = <String, List<String>>{};
  static Map<String, int> _rankMap = <String, int>{};
  static Map<String, String> _readlexMap = <String, String>{};
  static final Map<String, _ReadlexEntry?> _readlexCache =
      <String, _ReadlexEntry?>{};
  static final Map<String, _LexEntry?> _decodedCache = <String, _LexEntry?>{};
  static ShavianPhonetics? _phonetics;
  static ShavianG2p? _g2p;
  static bool _loaded = false;

  static bool get isLoaded => _loaded;

  /// Payload version required for the ReadLex + General American engine.
  static const int packPayloadVersion = 2;

  /// `'ga'` / `'us'` -> General American; anything else -> ReadLex.
  static String normalizeStandard(String? mode) =>
      (mode == 'ga' || mode == 'us') ? standardGeneralAmerican : standardReadlex;

  static void loadFromGzipBytes(Uint8List gzBytes) {
    final jsonBytes = gzip.decode(gzBytes);
    final payload = jsonDecode(utf8.decode(jsonBytes)) as Map<String, dynamic>;
    final version = (payload['version'] as num?)?.toInt() ?? 1;
    final tables = payload['tables'] as Map<String, dynamic>;
    final lts = payload['lts'] as Map<String, dynamic>;
    final data = payload['data'] as Map<String, dynamic>;
    final readlexText = data['readlex'] as String? ?? '';
    if (version < packPayloadVersion || readlexText.isEmpty) {
      // Outdated on-demand pack (v0.2.0 engine: no ReadLex data, old `and`
      // abbreviation). Reject it so the caller re-downloads the new pack.
      throw const FormatException(
        'Outdated Shavian pack: ReadLex data missing (payload version < 2)',
      );
    }

    final phones = (tables['phones'] as List<dynamic>).cast<String>();
    final phChars = data['phChars'] as String;
    final phByChar = <String, String>{};
    final charByPh = <String, String>{};
    for (var i = 0; i < phones.length; i++) {
      final ch = phChars[i];
      phByChar[ch] = phones[i];
      charByPh[phones[i]] = ch;
    }

    final abbrevMap = <String, String>{};
    (tables['abbrev'] as Map<String, dynamic>).forEach(
      (k, v) => abbrevMap[k] = v as String,
    );

    final lexMap = <String, String>{};
    final wordsText = data['words'] as String? ?? '';
    for (final line in wordsText.split('\n')) {
      final sp = line.indexOf(' ');
      if (sp > 0) lexMap[line.substring(0, sp)] = line.substring(sp + 1);
    }

    final varMap = <String, List<String>>{};
    final variantsText = data['variants'] as String? ?? '';
    for (final line in variantsText.split('\n')) {
      final sp = line.indexOf(' ');
      if (sp > 0) {
        final w = line.substring(0, sp);
        varMap.putIfAbsent(w, () => <String>[]).add(line.substring(sp + 1));
      }
    }

    final rankMap = <String, int>{};
    final commonText = data['common'] as String? ?? '';
    final commonList = commonText.split(' ');
    for (var i = 0; i < commonList.length; i++) {
      final w = commonList[i];
      if (w.isNotEmpty) rankMap.putIfAbsent(w, () => i);
    }

    // ReadLex lines: "word \t rpUs \t code \t ipa [\t code \t ipa ...]".
    final readlexMap = <String, String>{};
    for (final line in readlexText.split('\n')) {
      final tab = line.indexOf('\t');
      if (tab > 0) readlexMap[line.substring(0, tab)] = line.substring(tab + 1);
    }

    final phonetics = ShavianPhonetics(tables);
    final g2p = ShavianG2p(
      rawRules: lts['rules'] as List<dynamic>,
      foldWord: foldWord,
      isVowel: phonetics.isVowel,
    );

    _phByChar = phByChar;
    _charByPh = charByPh;
    _abbrevMap = abbrevMap;
    _namerDot = (tables['namerDot'] as String?) ?? '\u00b7';
    _lexMap = lexMap;
    _varMap = varMap;
    _rankMap = rankMap;
    _readlexMap = readlexMap;
    _readlexCache.clear();
    _decodedCache.clear();
    _phonetics = phonetics;
    _g2p = g2p;
    _loaded = true;
  }

  static void unload() {
    _loaded = false;
    _phByChar = <String, String>{};
    _charByPh = <String, String>{};
    _abbrevMap = <String, String>{};
    _lexMap = <String, String>{};
    _varMap = <String, List<String>>{};
    _rankMap = <String, int>{};
    _readlexMap = <String, String>{};
    _readlexCache.clear();
    _decodedCache.clear();
    _phonetics = null;
    _g2p = null;
  }

  static const Map<String, String> _kFoldMap = <String, String>{
    '\u00e0': 'a', '\u00e1': 'a', '\u00e2': 'a', '\u00e3': 'a', '\u00e4': 'a',
    '\u00e5': 'a', '\u00e6': 'ae', '\u00e7': 'c', '\u00e8': 'e', '\u00e9': 'e',
    '\u00ea': 'e', '\u00eb': 'e', '\u00ec': 'i', '\u00ed': 'i', '\u00ee': 'i',
    '\u00ef': 'i', '\u00f0': 'd', '\u00f1': 'n', '\u00f2': 'o', '\u00f3': 'o',
    '\u00f4': 'o', '\u00f5': 'o', '\u00f6': 'o', '\u00f8': 'o', '\u00f9': 'u',
    '\u00fa': 'u', '\u00fb': 'u', '\u00fc': 'u', '\u00fd': 'y', '\u00fe': 'th',
    '\u00ff': 'y', '\u00df': 'ss', '\u0153': 'oe', '\u0142': 'l', '\u0111': 'd',
    '\u0131': 'i', '\u0127': 'h', '\u0101': 'a', '\u0103': 'a', '\u0105': 'a',
    '\u0107': 'c', '\u0109': 'c', '\u010b': 'c', '\u010d': 'c', '\u010f': 'd',
    '\u0113': 'e', '\u0115': 'e', '\u0117': 'e', '\u0119': 'e', '\u011b': 'e',
    '\u011d': 'g', '\u011f': 'g', '\u0121': 'g', '\u0123': 'g', '\u0125': 'h',
    '\u0129': 'i', '\u012b': 'i', '\u012d': 'i', '\u012f': 'i', '\u0135': 'j',
    '\u0137': 'k', '\u013a': 'l', '\u013c': 'l', '\u013e': 'l', '\u0144': 'n',
    '\u0146': 'n', '\u0148': 'n', '\u014d': 'o', '\u014f': 'o', '\u0151': 'o',
    '\u0155': 'r', '\u0157': 'r', '\u0159': 'r', '\u015b': 's', '\u015d': 's',
    '\u015f': 's', '\u0161': 's', '\u0163': 't', '\u0165': 't', '\u0169': 'u',
    '\u016b': 'u', '\u016d': 'u', '\u016f': 'u', '\u0171': 'u', '\u0173': 'u',
    '\u0175': 'w', '\u0177': 'y', '\u017a': 'z', '\u017c': 'z', '\u017e': 'z',
  };

  static final RegExp _kPlainAsciiLower = RegExp(r'^[a-z]+$');
  static final RegExp _kApostrophes = RegExp(r"[\u2018\u2019\u02bc]");
  static final RegExp _kDiacriticRange = RegExp(r'[\u00c0-\u024f\u1e00-\u1eff]');
  static final RegExp _kCombiningMarks = RegExp(r'[\u0300-\u036f]');
  static final RegExp _kUpperLetter = RegExp(r'[A-Za-z\u00c0-\u024f]');
  static final RegExp _kAllCapsPrefix = RegExp(r'^[A-Z]{2,}');
  static final RegExp _kAllCapsOnly = RegExp(r'^[A-Z]+$');
  static final RegExp _kPronounI = RegExp(r"^i(?:'m|'ll|'ve|'d)?$");
  static final RegExp _kSentenceEnd = RegExp(r'[.!?;:\u2014\u2013]');
  static final RegExp _kAlphaApos = RegExp(r"^[A-Za-z']+$");
  static final RegExp _kSpokenSplit = RegExp(r'(\s+|-)');
  static final RegExp _kMinusLookahead = RegExp(r'^[$ \u00a3\u20ac\u00a5]?\d');
  static final RegExp _kAlnum = RegExp(r'[A-Za-z0-9]');
  static final RegExp _kDec2 = RegExp(r'^(\d+)\.(\d{2})$');

  static final RegExp _kTokenRe = RegExp(
    '((?:[A-Za-z]\\.){2,})|' // 1 dotted initialism U.S.
    "(['\\u2019](?:em|cause|til|tis|twas|twere|n['\\u2019]?))|" // 2 leading-apostrophe
    "([A-Za-z\\u00C0-\\u024F\\u0250-\\u02AF\\u0300-\\u036F]+(?:['\\u2019-][A-Za-z\\u00C0-\\u024F\\u0250-\\u02AF\\u0300-\\u036F]+)*)|" // 3 word
    r'(\d+(?:[.,:\/]\d+)*)(st|nd|rd|th)?|' // 4 number, 5 ordinal suffix
    r'(\s+)|' // 6 whitespace
    r'([^\s])', // 7 single char
  );

  static final RegExp _kProtectedSpanRe = RegExp(
    r'https?:\/\/[^\s<>"{}|\\^`\[\]]+|'
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|'
    r'\{[A-Za-z0-9_]+\}|'
    r'%[sd]',
  );

  /// Regex of ReadLex capitals that stand for word signs or reinserted r.
  static final RegExp _kReadlexIpaRe = RegExp(r'[\u00d0TNVFR\u00c6\u2c6d\u018fIr]');

  static const Map<String, String> _kReadlexIpa = <String, String>{
    '\u00d0': '\u00f0\u0259', // Ð (the)  -> ðə
    'T': 'tu\u02d0', // T (to)    -> tuː
    'N': '\u00e6nd', // N (and)   -> ænd
    'V': '\u0252v', // V (of)    -> ɒv
    'F': 'f\u0254\u02d0\u0279', // F (for) -> fɔːɹ
    'R': '\u0279', // reinserted r -> ɹ
    '\u00c6': '\u00e6', // Æ -> æ
    '\u2c6d': '\u0251', // Ɑ -> ɑ
    '\u018f': '\u0259', // Ə -> ə
    'I': '\u026a', // I -> ɪ
    'r': '\u0279', // r -> ɹ
  };

  /// Conventional spellings that do not follow the dictionary pronunciation.
  static const Set<String> _kFixedSpellings = <String>{'an', 'mr', 'mrs'};

  static const Set<String> _kAcronymWords = <String>{
    'NASA', 'NATO', 'AIDS', 'LASER', 'RADAR', 'SCUBA', 'COVID', 'ASCII',
    'JSON', 'GIF', 'SWAT', 'FIFA', 'UEFA',
  };

  static const Map<String, _CurrencySpec> _kCurrencies = <String, _CurrencySpec>{
    r'$': _CurrencySpec('dollar', 'dollars', 'cent', 'cents'),
    '\u00a3': _CurrencySpec('pound', 'pounds', 'penny', 'pence'),
    '\u20ac': _CurrencySpec('euro', 'euros', 'cent', 'cents'),
    '\u00a5': _CurrencySpec('yen', 'yen', 'yen', 'yen'),
  };

  static final Map<String, List<ShavianPhone>> _kLetterNames =
      <String, List<ShavianPhone>>{
        'a': const [ShavianPhone('EY', 1)],
        'b': const [ShavianPhone('B', 0), ShavianPhone('IY', 1)],
        'c': const [ShavianPhone('S', 0), ShavianPhone('IY', 1)],
        'd': const [ShavianPhone('D', 0), ShavianPhone('IY', 1)],
        'e': const [ShavianPhone('IY', 1)],
        'f': const [ShavianPhone('EH', 1), ShavianPhone('F', 0)],
        'g': const [ShavianPhone('JH', 0), ShavianPhone('IY', 1)],
        'h': const [ShavianPhone('EY', 1), ShavianPhone('CH', 0)],
        'i': const [ShavianPhone('AY', 1)],
        'j': const [ShavianPhone('JH', 0), ShavianPhone('EY', 1)],
        'k': const [ShavianPhone('K', 0), ShavianPhone('EY', 1)],
        'l': const [ShavianPhone('EH', 1), ShavianPhone('L', 0)],
        'm': const [ShavianPhone('EH', 1), ShavianPhone('M', 0)],
        'n': const [ShavianPhone('EH', 1), ShavianPhone('N', 0)],
        'o': const [ShavianPhone('OW', 1)],
        'p': const [ShavianPhone('P', 0), ShavianPhone('IY', 1)],
        'q': const [
          ShavianPhone('K', 0), ShavianPhone('Y', 0), ShavianPhone('UW', 1),
        ],
        'r': const [ShavianPhone('AA', 1), ShavianPhone('R', 0)],
        's': const [ShavianPhone('EH', 1), ShavianPhone('S', 0)],
        't': const [ShavianPhone('T', 0), ShavianPhone('IY', 1)],
        'u': const [ShavianPhone('Y', 0), ShavianPhone('UW', 1)],
        'v': const [ShavianPhone('V', 0), ShavianPhone('IY', 1)],
        'w': const [
          ShavianPhone('D', 0), ShavianPhone('AH', 1), ShavianPhone('B', 0),
          ShavianPhone('AH', 0), ShavianPhone('L', 0), ShavianPhone('Y', 0),
          ShavianPhone('UW', 0),
        ],
        'x': const [
          ShavianPhone('EH', 1), ShavianPhone('K', 0), ShavianPhone('S', 0),
        ],
        'y': const [ShavianPhone('W', 0), ShavianPhone('AY', 1)],
        'z': const [ShavianPhone('Z', 0), ShavianPhone('IY', 1)],
      };

  static String foldWord(String s) {
    if (_kPlainAsciiLower.hasMatch(s)) return s;
    var out = s.toLowerCase().replaceAll(_kApostrophes, "'");
    if (!_kDiacriticRange.hasMatch(out)) return out;
    out = out.replaceAll(_kCombiningMarks, '');
    final buf = StringBuffer();
    for (var i = 0; i < out.length; i++) {
      final ch = out[i];
      buf.write(_kFoldMap[ch] ?? ch);
    }
    return buf.toString();
  }

  static List<ShavianPhone> _decodeEnc(String enc) {
    final out = <ShavianPhone>[];
    var stress = 0;
    for (var i = 0; i < enc.length; i++) {
      final c = enc[i];
      if (c == '+') {
        stress = 1;
        continue;
      }
      if (c == '/') {
        stress = 2;
        continue;
      }
      final p = _phByChar[c];
      if (p == null) continue;
      out.add(ShavianPhone(p, stress));
      stress = 0;
    }
    return out;
  }

  static String _encodePhones(List<ShavianPhone> phones) {
    final buf = StringBuffer();
    for (final ph in phones) {
      if (ph.s == 1) {
        buf.write('+');
      } else if (ph.s == 2) {
        buf.write('/');
      }
      buf.write(_charByPh[ph.p] ?? '');
    }
    return buf.toString();
  }

  static _LexEntry? _lookup(String wordRaw) {
    var word = foldWord(wordRaw);
    if (_decodedCache.containsKey(word)) return _decodedCache[word];
    var enc = _lexMap[word];
    if (enc == null) {
      final noAp = word.replaceAll("'", '');
      if (_lexMap.containsKey(noAp)) {
        enc = _lexMap[noAp];
        word = noAp;
      }
    }
    if (enc == null) {
      final noHy = word.replaceAll('-', '');
      if (_lexMap.containsKey(noHy)) {
        enc = _lexMap[noHy];
        word = noHy;
      }
    }
    if (enc == null) {
      _decodedCache[word] = null;
      return null;
    }
    final phones = _decodeEnc(enc);
    final baseKey = _encodePhones(phones);
    final vars = <List<ShavianPhone>>[];
    final extra = _varMap[word];
    if (extra != null) {
      for (final e in extra) {
        final dec = _decodeEnc(e);
        if (_encodePhones(dec) != baseKey) vars.add(dec);
      }
    }
    final res = _LexEntry(phones, vars);
    if (_decodedCache.length > 6000) _decodedCache.clear();
    _decodedCache[word] = res;
    return res;
  }

  /* --------------------------------------------------------------- readlex */

  /// Compact ReadLex code: one ASCII char per Shavian letter, U+10450 -> '0'.
  static String _fromCode(String code) {
    final buf = StringBuffer();
    for (var i = 0; i < code.length; i++) {
      buf.writeCharCode(0x10450 + code.codeUnitAt(i) - 48);
    }
    return buf.toString();
  }

  /// ReadLex marks word signs and reinserted r with capitals in its IPA.
  static String _rlIpa(String s) => s.replaceAllMapped(
    _kReadlexIpaRe,
    (m) => _kReadlexIpa[m.group(0)!] ?? m.group(0)!,
  );

  static _ReadlexEntry? _readlexEntry(String word) {
    if (_readlexCache.containsKey(word)) return _readlexCache[word];
    final raw = _readlexMap[word];
    if (raw == null) {
      _readlexCache[word] = null;
      return null;
    }
    final cols = raw.split('\t');
    final options = <_SpellOption>[];
    for (var i = 1; i + 1 < cols.length; i += 2) {
      options.add(_SpellOption(_fromCode(cols[i]), _rlIpa(cols[i + 1])));
    }
    final freq = cols[0];
    final entry = _ReadlexEntry(
      freq.isNotEmpty ? int.parse(freq[0], radix: 36) : 0,
      freq.length > 1 ? int.parse(freq[1], radix: 36) : 0,
      options,
    );
    if (_readlexCache.length > 6000) _readlexCache.clear();
    _readlexCache[word] = entry;
    return entry;
  }

  /// General American spelling of one pronunciation.
  static _SpellOption _americanOption(
    List<ShavianPhone> phones,
    _ReadlexEntry? entry,
  ) {
    final phonetics = _phonetics!;
    final tokens = phonetics.spellTokens(phones);
    final shavian = tokens.map((t) => t.c).join();
    final known = entry?.options ?? const <_SpellOption>[];
    _SpellOption? hit;
    for (final o in known) {
      if (o.shavian == shavian) {
        hit = o;
        break;
      }
    }
    if (hit == null) {
      for (final o in known) {
        if (phonetics.sameSounds(tokens, o.shavian)) {
          hit = o;
          break;
        }
      }
    }
    return _SpellOption(
      hit?.shavian ?? shavian,
      phonetics.phonesToIpa(phones),
      phones,
    );
  }

  /// All spellings of a word under a standard, the preferred one first.
  static List<_SpellOption>? _spellings(String word, String standard) {
    final entry = _readlexEntry(word);
    if (entry != null &&
        (standard == standardReadlex || _kFixedSpellings.contains(word))) {
      return entry.options;
    }
    final found = _lookup(word);
    if (found == null) {
      return entry?.options;
    }
    final seen = <String>{};
    final out = <_SpellOption>[];
    for (final phones in [found.phones, ...found.variants]) {
      final o = _americanOption(phones, entry);
      if (seen.add(o.shavian)) out.add(o);
    }
    return out;
  }

  static ({String shavian, String ipa, int chosen})? _chooseSpelling(
    String word,
    String standard,
    int index,
  ) {
    final options = _spellings(word, standard);
    if (options == null || options.isEmpty) return null;
    final chosen = (index >= 0 && index < options.length) ? index : 0;
    return (
      shavian: options[chosen].shavian,
      ipa: options[chosen].ipa,
      chosen: chosen,
    );
  }

  static bool _isInitialism(String piece) {
    if (!_kAllCapsOnly.hasMatch(piece)) return false;
    if (piece.length < 2 || piece.length > 4) return false;
    return !_kAcronymWords.contains(piece);
  }

  static List<ShavianPhone>? _spellOut(String piece, String mode) {
    final letters = piece.toLowerCase();
    final out = <ShavianPhone>[];
    final n = letters.length;
    for (var i = 0; i < n; i++) {
      final letter = letters[i];
      final name = (mode == standardReadlex && letter == 'z')
          ? const [
              ShavianPhone('Z', 0),
              ShavianPhone('EH', 1),
              ShavianPhone('D', 0),
            ]
          : _kLetterNames[letter];
      if (name == null) return null;
      final level = n == 1 ? 1 : (i == n - 1 ? 1 : (i == 0 ? 2 : 0));
      var stressed = false;
      for (final ph in name) {
        final int ns;
        if (ph.s > 0 && !stressed) {
          ns = level;
          stressed = true;
        } else {
          ns = 0;
        }
        out.add(ShavianPhone(ph.p, ns));
      }
    }
    return out;
  }

  static bool _nameLikely(String w) {
    final r = _rankMap[w];
    return r == null || r > 500;
  }

  static bool _isOneValue(String intDigits) =>
      intDigits.replaceFirst(RegExp(r'^0+'), '') == '1';

  static ({String shavian, String ipa}) _convertSpoken(
    String spoken,
    String mode,
    bool abbrev,
  ) {
    final phonetics = _phonetics!;
    final g2p = _g2p!;
    final built = StringBuffer();
    final ipaParts = <String>[];

    void emit(String pt) {
      if (!_kAlphaApos.hasMatch(pt)) {
        built.write(pt);
        return;
      }
      final word = pt.toLowerCase();
      final pick = _chooseSpelling(word, mode, 0);
      final guess = pick == null ? (g2p.lts(word) ?? const <ShavianPhone>[]) : null;
      if (abbrev && _abbrevMap.containsKey(word)) {
        built.write(_abbrevMap[word]!);
      } else if (pick != null) {
        built.write(pick.shavian);
      } else {
        built.write(phonetics.phonesToShavian(guess!));
      }
      ipaParts.add(pick != null ? pick.ipa : phonetics.phonesToIpa(guess!));
    }

    var pos = 0;
    for (final m in _kSpokenSplit.allMatches(spoken)) {
      if (m.start > pos) emit(spoken.substring(pos, m.start));
      built.write(m.group(0)!);
      pos = m.end;
    }
    if (pos < spoken.length) emit(spoken.substring(pos));
    return (shavian: built.toString(), ipa: ipaParts.join(' '));
  }

  static ({String shavian, String ipa}) _buildDottedInitialism(
    String token,
    String mode,
  ) {
    final phonetics = _phonetics!;
    final out = StringBuffer();
    final ipaParts = <String>[];
    for (var i = 0; i < token.length; i++) {
      final ch = token[i];
      if (ch == '.') {
        out.write('.');
        continue;
      }
      final ph = _spellOut(ch.toUpperCase(), mode);
      if (ph == null) {
        out.write(ch);
        continue;
      }
      out.write(phonetics.phonesToShavian(ph));
      ipaParts.add(phonetics.phonesToIpa(ph));
    }
    return (shavian: out.toString(), ipa: ipaParts.join('.'));
  }

  /// English text -> Shavian.
  ///
  /// [mode] selects the spelling standard: `'readlex'` (default) or
  /// `'ga'`/`'us'` for General American. [abbrev] defaults to `true` (the five
  /// classic word signs `the of and to for`, same as shavian-transliteratar
  /// 1.0.0).
  static ShavianResult textToShavian(
    String text, {
    String mode = 'readlex',
    bool abbrev = true,
    bool namerDot = true,
    bool nameAtStart = false,
    Map<String, int>? variants,
  }) {
    if (!_loaded || _phonetics == null || _g2p == null) {
      return ShavianResult(
        shavian: text,
        segments: [ShavianSegment(text: text)],
        ipa: '',
        unknown: const [],
      );
    }
    final effMode = normalizeStandard(mode);
    final phonetics = _phonetics!;
    final g2p = _g2p!;
    final out = StringBuffer();
    final segments = <ShavianSegment>[];
    final ipaTokens = <String>[];
    final unknown = <String>[];
    var firstRealWord = true;
    String? pendingCurrency;
    var pendingMinus = false;
    var skipPctAt = -1;

    for (final m in _kTokenRe.allMatches(text)) {
      final tok = m.group(0)!;
      final idx = m.start;

      if (m.group(6) != null) {
        if (tok.contains('\n')) firstRealWord = true;
        out.write(tok);
        segments.add(ShavianSegment(text: tok));
        continue;
      }

      if (m.group(1) != null) {
        final dotted = _buildDottedInitialism(tok, effMode);
        final dn = foldWord(tok);
        final dProp = !firstRealWord && !_kPronounI.hasMatch(dn);
        final dText = (dProp ? _namerDot : '') + dotted.shavian;
        out.write(dText);
        if (dotted.ipa.isNotEmpty) ipaTokens.add('/${dotted.ipa}/');
        segments.add(ShavianSegment(text: dText, isWord: true, status: 'spell'));
        firstRealWord = false;
        pendingCurrency = null;
        pendingMinus = false;
        continue;
      }

      if (m.group(3) != null || m.group(2) != null) {
        pendingCurrency = null;
        pendingMinus = false;
        final normToken = foldWord(tok);
        final ch0 = tok[0];
        final isUpper =
            _kUpperLetter.hasMatch(ch0) &&
            ch0 == ch0.toUpperCase() &&
            ch0 != ch0.toLowerCase();

        if (abbrev && _abbrevMap.containsKey(normToken)) {
          final ab = _abbrevMap[normToken]!;
          out.write(ab);
          segments.add(ShavianSegment(text: ab, isWord: true, status: 'abbrev'));
          firstRealWord = false;
          continue;
        }

        final rawPieces = tok.split('-');
        final builtParts = <String>[];
        final ipaParts = <String>[];
        var anyGuess = false;
        var anySpell = false;
        for (final piece in rawPieces) {
          final folded = foldWord(piece);
          String? pickedShavian;
          String? pickedIpa;
          var status = 'dict';
          if (_isInitialism(piece)) {
            final spPhones = _spellOut(piece, effMode);
            if (spPhones != null) {
              pickedShavian = phonetics.phonesToShavian(spPhones);
              pickedIpa = phonetics.phonesToIpa(spPhones);
              status = 'spell';
            }
          }
          if (pickedShavian == null) {
            final pick = variants?[folded] ?? 0;
            final chosen = _chooseSpelling(folded, effMode, pick);
            if (chosen != null && !abbrev && _abbrevMap.containsKey(folded)) {
              final full = _lookup(folded);
              if (full != null) {
                pickedShavian = phonetics.phonesToShavian(full.phones);
                pickedIpa = chosen.ipa;
              } else {
                pickedShavian = chosen.shavian;
                pickedIpa = chosen.ipa;
              }
            } else if (chosen != null) {
              pickedShavian = chosen.shavian;
              pickedIpa = chosen.ipa;
            }
          }
          if (pickedShavian == null) {
            final g = g2p.lts(folded) ?? const <ShavianPhone>[];
            pickedShavian = phonetics.phonesToShavian(g);
            pickedIpa = phonetics.phonesToIpa(g);
            status = 'guess';
            anyGuess = true;
            if (folded.isNotEmpty && !unknown.contains(folded)) {
              unknown.add(folded);
            }
          }
          if (status == 'spell') anySpell = true;
          builtParts.add(pickedShavian);
          ipaParts.add(pickedIpa ?? '');
        }

        var propWord = false;
        if (isUpper && namerDot) {
          final allCaps = _kAllCapsPrefix.hasMatch(tok);
          if (!firstRealWord) {
            propWord = !_kPronounI.hasMatch(normToken);
          } else {
            propWord = allCaps || (nameAtStart && _nameLikely(normToken));
          }
        }
        final wordText = (propWord ? _namerDot : '') + builtParts.join('-');
        final wordIpa = ipaParts.join('-');
        final statusAll = anyGuess ? 'guess' : (anySpell ? 'spell' : 'dict');
        out.write(wordText);
        if (wordIpa.isNotEmpty) ipaTokens.add('/$wordIpa/');
        segments.add(
          ShavianSegment(text: wordText, isWord: true, status: statusAll),
        );
        firstRealWord = false;
        continue;
      }

      if (m.group(4) != null) {
        final numRaw = m.group(4)! + (m.group(5) ?? '');
        var spoken = numberTokenToWords(numRaw);
        final currency = pendingCurrency;
        pendingCurrency = null;
        final neg = pendingMinus;
        pendingMinus = false;
        final afterIdx = idx + numRaw.length;
        final hasPct = afterIdx < text.length && text[afterIdx] == '%';
        if (spoken == null) {
          final rawOut = '${currency ?? ''}${neg ? '-' : ''}$numRaw';
          out.write(rawOut);
          segments.add(
            ShavianSegment(text: rawOut, isWord: true, status: 'num'),
          );
          firstRealWord = false;
          continue;
        }
        if (currency != null) {
          final cur = _kCurrencies[currency]!;
          final mDec2 = _kDec2.firstMatch(numRaw);
          if (mDec2 != null) {
            spoken =
                '${intToWordsStr(mDec2.group(1)!)} ${_isOneValue(mDec2.group(1)!) ? cur.one : cur.many} '
                'and ${intToWordsStr(mDec2.group(2)!)} ${mDec2.group(2) == '01' ? cur.cent : cur.cents}';
          } else {
            final intDigits = numRaw.split(RegExp(r'[.,]')).first;
            final singular =
                _isOneValue(intDigits) && !RegExp(r'[.,]').hasMatch(numRaw);
            spoken = '$spoken ${singular ? cur.one : cur.many}';
          }
        }
        if (hasPct) {
          spoken = '$spoken percent';
          skipPctAt = afterIdx;
        }
        if (neg) spoken = 'minus $spoken';
        final conv = _convertSpoken(spoken, effMode, abbrev);
        out.write(conv.shavian);
        if (conv.ipa.isNotEmpty) ipaTokens.add('/${conv.ipa}/');
        segments.add(
          ShavianSegment(text: conv.shavian, isWord: true, status: 'num'),
        );
        firstRealWord = false;
        continue;
      }

      final ch = tok;
      if (_kCurrencies.containsKey(ch) &&
          idx + 1 < text.length &&
          text.codeUnitAt(idx + 1) >= 48 &&
          text.codeUnitAt(idx + 1) <= 57) {
        pendingCurrency = ch;
        continue;
      }
      if (ch == '-' &&
          idx + 1 < text.length &&
          _kMinusLookahead.hasMatch(text.substring(idx + 1)) &&
          (idx == 0 || !_kAlnum.hasMatch(text[idx - 1]))) {
        pendingMinus = true;
        continue;
      }
      if (ch == '%' && idx == skipPctAt) {
        skipPctAt = -1;
        continue;
      }
      pendingCurrency = null;
      pendingMinus = false;
      out.write(ch);
      segments.add(ShavianSegment(text: ch));
      if (_kSentenceEnd.hasMatch(ch)) firstRealWord = true;
    }

    return ShavianResult(
      shavian: out.toString(),
      segments: segments,
      ipa: ipaTokens.join(' '),
      unknown: unknown,
    );
  }

  /// Safe UI helper that preserves `{0}`/`{name}`/`%s`, URLs, and emails.
  ///
  /// [standard] defaults to [ShavianConverter.standard] (kept in sync with the
  /// user's ReadLex / General American preference).
  static String convertUiText(String englishText, {String? standard}) {
    if (!_loaded || englishText.isEmpty) return englishText;
    final std = normalizeStandard(standard ?? ShavianConverter.standard);
    try {
      final buf = StringBuffer();
      var pos = 0;
      for (final m in _kProtectedSpanRe.allMatches(englishText)) {
        if (m.start > pos) {
          buf.write(
            textToShavian(
              englishText.substring(pos, m.start),
              mode: std,
            ).shavian,
          );
        }
        buf.write(m.group(0)!);
        pos = m.end;
      }
      if (pos < englishText.length) {
        buf.write(
          textToShavian(englishText.substring(pos), mode: std).shavian,
        );
      }
      final result = buf.toString();
      return result.isEmpty ? englishText : result;
    } catch (_) {
      return englishText;
    }
  }
}
