/// Pure Dart port of `shavian-transliteratar/web/phonetics.js` (v1.0.0).
///
/// General American spelling (`spellTokens`): r-coloured vowels use the
/// ReadLex ligatures (Are / Or / Air / Err / Array / Ear / Ian / Yew), the
/// LOT vowel is On (𐑪), and unstressed vowels follow ReadLex conventions.
/// `sameSounds` lets a ReadLex conventional spelling win when it differs from
/// the American tokens only by spelling convention.
library;

class ShavianPhone {
  const ShavianPhone(this.p, [this.s = 0]);
  final String p;
  final int s;
}

/// One Shavian letter produced from a phoneme, with its stress level.
class ShavianSpellToken {
  const ShavianSpellToken(this.c, this.s);
  final String c;
  final int s;
}

class ShavianPhonetics {
  ShavianPhonetics(Map<String, dynamic> tables) {
    final ph2sh = tables['ph2sh_us'] as Map<String, dynamic>;
    for (final e in ph2sh.entries) {
      _ph2shUs[e.key] = e.value as String;
    }

    final ipaMap = tables['ipa'] as Map<String, dynamic>;
    for (final e in ipaMap.entries) {
      _ipa[e.key] = e.value as String;
    }

    for (final p in (tables['ipaLong'] as List<dynamic>)) {
      _ipaLong.add(p as String);
    }

    final redMap = tables['ipaReduced'] as Map<String, dynamic>;
    for (final e in redMap.entries) {
      _ipaReduced[e.key] = e.value as String;
    }

    for (final l in (tables['letters'] as List<dynamic>)) {
      final m = l as Map<String, dynamic>;
      _shByName[m['n'] as String] = m['c'] as String;
    }

    for (final v in (tables['vowels'] as List<dynamic>)) {
      _vowels.add(v as String);
    }

    _initSpellTables();
  }

  final Map<String, String> _ph2shUs = <String, String>{};
  final Map<String, String> _ipa = <String, String>{};
  final Set<String> _ipaLong = <String>{};
  final Map<String, String> _ipaReduced = <String, String>{};
  final Map<String, String> _shByName = <String, String>{};
  final Set<String> _vowels = <String>{};

  /// Shavian ligature -> its two component letters (for `sameSounds`).
  final Map<String, List<String>> _unfold = <String, List<String>>{};

  /// Vowel pairs that always count as the same sound.
  final Set<String> _always = <String>{};

  /// Vowel pairs that count as the same sound only when unstressed.
  final Set<String> _unstressed = <String>{};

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

  static const Map<String, String> _kLinking = <String, String>{
    'AA': 'Are',
    'AO': 'Or',
    'IY': 'Ear',
  };
  static const Map<String, String> _kCoda = <String, String>{
    'AA': 'Are',
    'AO': 'Or',
    'EH': 'Air',
    'IH': 'Ear',
    'IY': 'Ear',
  };

  void _initSpellTables() {
    const unfold = <List<String>>[
      ['Are', 'Ah', 'Roar'],
      ['Or', 'Awe', 'Roar'],
      ['Air', 'Egg', 'Roar'],
      ['Err', 'Ado', 'Roar'],
      ['Array', 'Ado', 'Roar'],
      ['Ear', 'If', 'Roar'],
      ['Ian', 'If', 'Ado'],
      ['Yew', 'Yea', 'Ooze'],
    ];
    for (final x in unfold) {
      _unfold[_shByName[x[0]] ?? ''] = [
        _shByName[x[1]] ?? '',
        _shByName[x[2]] ?? '',
      ];
    }

    void addPairs(Set<String> target, List<List<String>> list) {
      for (final x in list) {
        final a = _shByName[x[0]] ?? '';
        final b = _shByName[x[1]] ?? '';
        target
          ..add('$a$b')
          ..add('$b$a');
      }
    }

    addPairs(_always, const [
      ['On', 'Ah'],
      ['On', 'Awe'],
      ['Ah', 'Awe'],
      ['On', 'Up'],
      ['On', 'Ado'],
      ['Ado', 'Up'],
    ]);
    addPairs(_unstressed, const [
      ['Ado', 'If'],
      ['If', 'Eat'],
      ['Ado', 'Ash'],
    ]);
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

  /// Rhotic spelling (General American) as tokens {c, s}: one Shavian letter
  /// plus its stress.
  List<ShavianSpellToken> spellTokens(List<ShavianPhone> phones) {
    final out = <ShavianSpellToken>[];
    final n = phones.length;
    void put(String? c, int s) {
      if (c == null) return;
      out.add(ShavianSpellToken(c, s));
    }

    for (var i = 0; i < n; i++) {
      final p = phones[i].p;
      var s = phones[i].s;
      final next = i + 1 < n ? phones[i + 1] : null;
      final after = i + 2 < n ? phones[i + 2] : null;
      if (p == 'Y' && next != null && next.p == 'UW') {
        put(_shByName['Yew'], next.s != 0 ? next.s : 0);
        i++;
        continue;
      }
      if (s == 2 &&
          p == 'IY' &&
          (next == null ||
              (after == null && (next.p == 'Z' || next.p == 'D')))) {
        s = 0;
      }
      if (p == 'UH' && next != null && next.p == 'R') {
        put(_shByName['Wool'], s);
        put(_shByName['Array'], 0);
        i++;
        continue;
      }
      if (p == 'ER' || p == 'AXR') {
        put(s != 0 ? _shByName['Err'] : _shByName['Array'], s);
        continue;
      }
      if (next != null && next.p == 'R') {
        final linking = after != null && isVowel(after.p);
        String? lig = linking ? _kLinking[p] : _kCoda[p];
        if (p == 'AH' && s == 0 && !linking) lig = 'Array';
        if (lig != null) {
          put(_shByName[lig], s);
          i++;
          continue;
        }
      }
      if (p == 'IY' && next != null && next.p == 'AH' && next.s == 0) {
        put(_shByName['Ian'], s);
        i++;
        continue;
      }
      if (p == 'AH') {
        put(s != 0 ? _shByName['Up'] : _shByName['Ado'], s);
        continue;
      }
      if (p == 'AA') {
        put(next != null ? _shByName['On'] : _shByName['Ah'], s);
        continue;
      }
      if (p == 'IY') {
        put(s != 0 ? _shByName['Eat'] : _shByName['If'], s);
        continue;
      }
      final c = _ph2shUs[p];
      if (c != null) put(c, s);
    }
    return out;
  }

  String phonesToShavian(List<ShavianPhone> phones) {
    final buf = StringBuffer();
    for (final t in spellTokens(phones)) {
      buf.write(t.c);
    }
    return buf.toString();
  }

  /// True when a ReadLex spelling differs from the American tokens only by
  /// spelling convention, so the conventional spelling can be kept.
  bool sameSounds(List<ShavianSpellToken> tokens, String spelling) {
    final a = <ShavianSpellToken>[];
    for (final t in tokens) {
      final parts = _unfold[t.c] ?? <String>[t.c];
      for (final c in parts) {
        a.add(ShavianSpellToken(c, t.s));
      }
    }
    final b = <String>[];
    for (final rune in spelling.runes) {
      final c = String.fromCharCode(rune);
      final parts = _unfold[c] ?? <String>[c];
      b.addAll(parts);
    }
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final key = '${a[i].c}${b[i]}';
      if (a[i].c != b[i] && !_always.contains(key) &&
          !(a[i].s == 0 && _unstressed.contains(key))) {
        return false;
      }
    }
    return true;
  }

  String phonesToIpa(List<ShavianPhone> phones) {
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
