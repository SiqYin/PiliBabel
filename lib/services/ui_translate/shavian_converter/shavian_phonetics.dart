/// Pure Dart port of `shavian-transliteratar/web/phonetics.js` (v0.2.0).
library;

class ShavianPhone {
  const ShavianPhone(this.p, [this.s = 0]);
  final String p;
  final int s;
}

class _UkDef {
  const _UkDef(this.sh, this.ipa, this.vowel);
  final String sh;
  final String ipa;
  final bool vowel;
}

class _UkTok {
  _UkTok(this.code, this.sh, this.ipa, this.s, this.vowel);
  final String code;
  final String sh;
  String ipa;
  final int s;
  final bool vowel;
}

class ShavianPhonetics {
  ShavianPhonetics(Map<String, dynamic> tables) {
    final ph2sh = tables['ph2sh_us'] as Map<String, dynamic>;
    ph2sh.forEach((k, v) => _ph2shUs[k] = v as String);

    final ipaMap = tables['ipa'] as Map<String, dynamic>;
    ipaMap.forEach((k, v) => _ipa[k] = v as String);

    for (final p in (tables['ipaLong'] as List<dynamic>)) {
      _ipaLong.add(p as String);
    }

    final redMap = tables['ipaReduced'] as Map<String, dynamic>;
    redMap.forEach((k, v) => _ipaReduced[k] = v as String);

    for (final l in (tables['letters'] as List<dynamic>)) {
      final m = l as Map<String, dynamic>;
      _shByName[m['n'] as String] = m['c'] as String;
    }

    for (final v in (tables['vowels'] as List<dynamic>)) {
      _vowels.add(v as String);
    }

    _initUkDefs();
  }

  final Map<String, String> _ph2shUs = <String, String>{};
  final Map<String, String> _ipa = <String, String>{};
  final Set<String> _ipaLong = <String>{};
  final Map<String, String> _ipaReduced = <String, String>{};
  final Map<String, String> _shByName = <String, String>{};
  final Set<String> _vowels = <String>{};
  final Map<String, _UkDef> _ukDefs = <String, _UkDef>{};
  final Map<String, List<ShavianPhone>> _ukOverrideCache =
      <String, List<ShavianPhone>>{};

  static const Set<String> _kLiquids = <String>{'L', 'R', 'W', 'Y'};
  static const Set<String> _kGlides = <String>{'Y', 'W'};
  static const Set<String> _kSonorant = <String>{'M', 'N', 'NG', 'L', 'R'};
  static const Set<String> _kObstr = <String>{
    'P', 'T', 'K', 'B', 'D', 'G', 'F', 'V', 'TH', 'DH', 'SH', 'ZH', 'HH', 'CH',
    'JH',
  };
  static const Set<String> _kOnset3 = <String>{
    'STR', 'SPR', 'SKR', 'SKW', 'SPL', 'SKL',
  };

  static final Set<String> _kUkBath = _setOf(
    'ask asks asking asked bath baths can\'t dance dances danced dancing chance chances advance advances advanced '
    'answer answers answered plant plants planted planting grant grants granted branch branches demand demands command commands '
    'class classes classroom glass glasses grass pass passes passed passing past fast faster fastest last lasts lasting '
    'task tasks mask masks basket baskets master masters castle castles laugh laughs laughing laughter path paths half halves calf '
    'after craft crafts draft drafts staff aunt aunts sample samples example examples rather father palm calm calmness '
    'bra spa pa ma grandpa tomato vase clerk sergeant',
  );

  static final Set<String> _kUkCloth = _setOf(
    'dog dogs gone off office offices officer often soft softer softly lost cost costs costing cross crosses crossed crossing '
    'boss bosses cloth long longer longest song songs strong stronger wrong wrongly along belong belongs coffee cough coughs broth '
    'moth moths frost loss losses toss moss gloss hog hogs log logs fog frog frogs blog blogs wash washes washed washing '
    'frosty coughs trough',
  );

  static final Set<String> _kUkNearR = _setOf(
    'period periods periodic serious seriously seriousness experience experiences experienced interior exterior superior inferior '
    'cereal cereals material materials mysterious hero heroes heroic heroin zero zeros stereo theory theories theoretical '
    'nuclear query queries weary weariness appearance clearance clearance coherence bacteria cafeteria serum serum serial series '
    'query piers beer beers fear fears near nearer nearest dear dearer clear clearer year years ear ears tear tears gear gears',
  );

  static const Map<String, String> _kUkPhoneOverrides = <String, String>{
    'hurry': 'HH AH1 R IY0',
    'hurries': 'HH AH1 R IY0 Z',
    'hurried': 'HH AH1 R IY0 D',
    'hurrying': 'HH AH1 R IY0 IH0 NG',
    'curry': 'K AH1 R IY0',
    'curries': 'K AH1 R IY0 Z',
    'flurry': 'F L AH1 R IY0',
    'worry': 'W AH1 R IY0',
    'worries': 'W AH1 R IY0 Z',
    'worried': 'W AH1 R IY0 D',
    'worrying': 'W AH1 R IY0 IH0 NG',
    'courage': 'K AH1 R IH0 JH',
    'courageous': 'K AH0 R EY1 JH AH0 S',
    'encourage': 'IH0 N K AH1 R IH0 JH',
    'encouraged': 'IH0 N K AH1 R IH0 JH D',
    'encouraging': 'IH0 N K AH1 R IH0 JH IH0 NG',
    'current': 'K AH1 R AH0 N T',
    'currents': 'K AH1 R AH0 N T S',
    'currency': 'K AH1 R AH0 N S IY0',
    'flourish': 'F L AH1 R IH0 SH',
    'nourish': 'N AH1 R IH0 SH',
  };

  static final RegExp _kPhoneRe = RegExp(r'^([A-Z]+)([012])?$');

  static Set<String> _setOf(String words) {
    final s = <String>{};
    for (final w in words.split(RegExp(r'\s+'))) {
      if (w.isNotEmpty) s.add(w);
    }
    return s;
  }

  void _initUkDefs() {
    const cons = <String, List<String>>{
      'P': ['Peep', 'p'], 'B': ['Bib', 'b'], 'T': ['Tot', 't'],
      'D': ['Dead', 'd'], 'K': ['Kick', 'k'], 'G': ['Gag', '\u0261'],
      'F': ['Fee', 'f'], 'V': ['Vow', 'v'], 'TH': ['Thigh', '\u03b8'],
      'DH': ['They', '\u00f0'], 'S': ['So', 's'], 'Z': ['Zoo', 'z'],
      'SH': ['Sure', '\u0283'], 'ZH': ['Measure', '\u0292'],
      'CH': ['Church', 't\u0283'], 'JH': ['Judge', 'd\u0292'],
      'Y': ['Yea', 'j'], 'W': ['Woe', 'w'], 'NG': ['Hung', '\u014b'],
      'HH': ['Ha-ha', 'h'], 'L': ['Loll', 'l'], 'R': ['Roar', '\u0279'],
      'M': ['Mime', 'm'], 'N': ['Nun', 'n'],
    };
    cons.forEach((k, v) {
      _ukDefs[k] = _UkDef(_shByName[v[0]] ?? '', v[1], false);
    });

    const vowels = <String, List<String>>{
      'KIT': ['If', '\u026a'], 'DRESS': ['Egg', 'e'], 'TRAP': ['Ash', '\u00e6'],
      'BATH': ['Ah', '\u0251\u02d0'], 'LOT': ['On', '\u0252'],
      'THOUGHT': ['Awe', '\u0254\u02d0'], 'STRUT': ['Up', '\u028c'],
      'FOOT': ['Wool', '\u028a'], 'GOOSE': ['Ooze', 'u\u02d0'],
      'FLEECE': ['Eat', 'i\u02d0'], 'FACE': ['Age', 'e\u026a'],
      'PRICE': ['Ice', 'a\u026a'], 'CHOICE': ['Oil', '\u0254\u026a'],
      'GOAT': ['Oak', '\u0259\u028a'], 'MOUTH': ['Out', 'a\u028a'],
      'COMMA': ['Ado', '\u0259'], 'NURSE': ['Err', '\u025c\u02d0'],
      'NEAR': ['Ear', '\u026a\u0259'], 'SQUARE': ['Air', 'e\u0259'],
      'START': ['Are', '\u0251\u02d0'], 'NORTH': ['Or', '\u0254\u02d0'],
      'YEW': ['Yew', 'ju\u02d0'],
    };
    vowels.forEach((k, v) {
      _ukDefs[k] = _UkDef(_shByName[v[0]] ?? '', v[1], true);
    });
  }

  bool isVowel(String p) => _vowels.contains(p);

  static bool _onset2(String first, String second) {
    if (first == 'S') return !_kSonorant.contains(second);
    if (_kObstr.contains(first) && _kLiquids.contains(second)) return true;
    return false;
  }

  static int _onsetSplit(List<String> pend) {
    final n = pend.length;
    if (n <= 1) return 0;
    if (n >= 3 && _kOnset3.contains('${pend[n - 3]}${pend[n - 2]}${pend[n - 1]}')) {
      return n - 3;
    }
    final last = pend[n - 1];
    final prev = pend[n - 2];
    if (_kGlides.contains(last)) {
      if (!_kSonorant.contains(prev) && !_kLiquids.contains(prev)) return n - 2;
      return n - 1;
    }
    if (_onset2(prev, last)) return n - 2;
    return n - 1;
  }

  String _ipaOf(String ph, int st) {
    if (st == 0 && _ipaReduced.containsKey(ph)) return _ipaReduced[ph]!;
    if (st > 0 && _ipaLong.contains(ph)) return '${_ipa[ph] ?? ''}\u02d0';
    return _ipa[ph] ?? '';
  }

  _UkTok _ukTok(String code, int s) {
    final def = _ukDefs[code]!;
    return _UkTok(code, def.sh, def.ipa, s, def.vowel);
  }

  List<ShavianPhone>? _ukOverride(String word) {
    final raw = _kUkPhoneOverrides[word];
    if (raw == null) return null;
    return _ukOverrideCache.putIfAbsent(word, () {
      final out = <ShavianPhone>[];
      for (final part in raw.trim().split(RegExp(r'\s+'))) {
        final m = _kPhoneRe.firstMatch(part);
        if (m != null) {
          out.add(ShavianPhone(m.group(1)!, m.group(2) != null ? int.parse(m.group(2)!) : 0));
        }
      }
      return out;
    });
  }

  _UkTok? _ukVowelToken(String p, int s, String word) => switch (p) {
    'AA' => _ukTok(_kUkBath.contains(word) ? 'BATH' : 'LOT', s),
    'AE' => _ukTok(_kUkBath.contains(word) ? 'BATH' : 'TRAP', s),
    'EH' => _ukTok('DRESS', s),
    'IH' => _ukTok('KIT', s),
    'IY' => (() {
      final ft = _ukTok('FLEECE', s);
      if (s == 0) ft.ipa = 'i';
      return ft;
    })(),
    'AO' => _ukTok(_kUkCloth.contains(word) ? 'LOT' : 'THOUGHT', s),
    'UH' => _ukTok('FOOT', s),
    'UW' => _ukTok('GOOSE', s),
    'AH' => s == 0 ? _ukTok('COMMA', 0) : _ukTok('STRUT', s),
    'AX' => _ukTok('COMMA', 0),
    'EY' => _ukTok('FACE', s),
    'AY' => _ukTok('PRICE', s),
    'OY' => _ukTok('CHOICE', s),
    'OW' => _ukTok('GOAT', s),
    'AW' => _ukTok('MOUTH', s),
    _ => null,
  };

  List<_UkTok> _ukTokens(List<ShavianPhone> input, String foldedWord) {
    final phones = _ukOverride(foldedWord) ?? input;
    final out = <_UkTok>[];
    final n = phones.length;
    var i = 0;
    while (i < n) {
      final p = phones[i].p;
      final s = phones[i].s;
      final pn = i + 1 < n ? phones[i + 1] : null;
      final pn2 = i + 2 < n ? phones[i + 2] : null;

      if (p == 'Y' && pn != null && pn.p == 'UW') {
        out.add(_ukTok('YEW', pn.s != 0 ? pn.s : s));
        i += 2;
        continue;
      }
      if (p == 'ER' || p == 'AXR') {
        out.add(_ukTok((s == 0 || p == 'AXR') ? 'COMMA' : 'NURSE', s));
        i += 1;
        continue;
      }
      if (isVowel(p)) {
        if (pn != null && pn.p == 'R') {
          final nextVowel = pn2 != null && isVowel(pn2.p);
          _UkTok? t1;
          var linkR = false;
          _UkTok? extra;
          switch (p) {
            case 'AA':
              if (nextVowel) {
                t1 = _ukTok('LOT', s);
                linkR = true;
              } else {
                t1 = _ukTok('START', s);
              }
            case 'AE':
              if (nextVowel) {
                t1 = _ukTok('TRAP', s);
                linkR = true;
              } else {
                t1 = _ukTok('SQUARE', s);
              }
            case 'EH':
              if (nextVowel) {
                t1 = _ukTok('DRESS', s);
                linkR = true;
              } else {
                t1 = _ukTok('SQUARE', s);
              }
            case 'IH':
              if (nextVowel) {
                t1 = _ukTok(_kUkNearR.contains(foldedWord) ? 'NEAR' : 'KIT', s);
                linkR = true;
              } else {
                t1 = _ukTok('NEAR', s);
              }
            case 'IY':
              if (nextVowel) {
                t1 = _ukTok('FLEECE', s);
                linkR = true;
              } else {
                t1 = _ukTok('NEAR', s);
              }
            case 'AO':
              if (nextVowel) {
                t1 = _ukTok('THOUGHT', s);
                linkR = true;
              } else {
                t1 = _ukTok(_kUkCloth.contains(foldedWord) ? 'LOT' : 'NORTH', s);
              }
            case 'UH':
              if (nextVowel) {
                t1 = _ukTok('FOOT', s);
                linkR = true;
              } else {
                t1 = _ukTok('FOOT', s);
                extra = _ukTok('COMMA', 0);
              }
            default:
              t1 = _ukVowelToken(p, s, foldedWord);
              linkR = nextVowel;
          }
          if (t1 != null) {
            out.add(t1);
            if (extra != null) out.add(extra);
            if (linkR) out.add(_ukTok('R', 0));
            i += 2;
            continue;
          }
        }
        final vt = _ukVowelToken(p, s, foldedWord);
        if (vt != null) {
          out.add(vt);
          i += 1;
          continue;
        }
      }
      if (p == 'R') {
        final prevVowel = i > 0 && isVowel(phones[i - 1].p);
        if (prevVowel && !(pn != null && isVowel(pn.p))) {
          i += 1;
          continue;
        }
        out.add(_ukTok('R', 0));
        i += 1;
        continue;
      }
      if (_ukDefs.containsKey(p)) {
        out.add(_ukTok(p, 0));
        i += 1;
        continue;
      }
      i += 1;
    }
    return out;
  }

  String phonesToShavian(
    List<ShavianPhone> phones,
    String mode,
    String foldedWord,
  ) {
    if (mode == 'uk') {
      final buf = StringBuffer();
      for (final tok in _ukTokens(phones, foldedWord)) {
        buf.write(tok.sh);
      }
      return buf.toString();
    }
    final buf = StringBuffer();
    final yew = _shByName['Yew'] ?? '';
    for (var i = 0; i < phones.length; i++) {
      final p = phones[i].p;
      final s = phones[i].s;
      final next = i + 1 < phones.length ? phones[i + 1] : null;
      if (p == 'Y' && next != null && next.p == 'UW') {
        buf.write(yew);
        i++;
        continue;
      }
      if (p == 'AH' && s == 0) {
        buf.write(_ph2shUs['AX'] ?? '');
        continue;
      }
      final c = _ph2shUs[p];
      if (c != null) buf.write(c);
    }
    return buf.toString();
  }

  String phonesToIpa(
    List<ShavianPhone> phones,
    String mode,
    String foldedWord,
  ) {
    if (mode == 'uk') {
      final tokens = _ukTokens(phones, foldedWord);
      final buf = StringBuffer();
      final pend = <_UkTok>[];
      void flush(String mark) {
        if (mark.isEmpty) {
          for (final x in pend) {
            buf.write(x.ipa);
          }
          return;
        }
        final cut = _onsetSplit([for (final x in pend) x.code]);
        for (var j = 0; j < cut; j++) {
          buf.write(pend[j].ipa);
        }
        buf.write(mark);
        for (var j = cut; j < pend.length; j++) {
          buf.write(pend[j].ipa);
        }
      }
      for (final tk in tokens) {
        if (tk.vowel) {
          flush(tk.s == 1 ? '\u02c8' : (tk.s == 2 ? '\u02cc' : ''));
          pend.clear();
          buf.write(tk.ipa);
        } else {
          pend.add(tk);
        }
      }
      flush('');
      return buf.toString();
    }

    final buf = StringBuffer();
    final pend = <({String p, String t})>[];
    void flush(String mark) {
      if (mark.isEmpty) {
        for (final x in pend) {
          buf.write(x.t);
        }
        return;
      }
      final cut = _onsetSplit([for (final x in pend) x.p]);
      for (var j = 0; j < cut; j++) {
        buf.write(pend[j].t);
      }
      buf.write(mark);
      for (var j = cut; j < pend.length; j++) {
        buf.write(pend[j].t);
      }
    }
    for (final ph in phones) {
      if (isVowel(ph.p)) {
        flush(ph.s == 1 ? '\u02c8' : (ph.s == 2 ? '\u02cc' : ''));
        pend.clear();
        buf.write(_ipaOf(ph.p, ph.s));
      } else {
        pend.add((p: ph.p, t: _ipaOf(ph.p, ph.s)));
      }
    }
    flush('');
    return buf.toString();
  }
}
