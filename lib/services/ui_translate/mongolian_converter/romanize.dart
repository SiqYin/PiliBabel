// Classical Mongolian romanization -> Unicode Mongolian script (Hudum).
// Ported from @gege-mn/mongol-bichig (MIT).

const int _mvsCp = 0x180E;
const int _shaCp = 0x1831;
const int _fvs2Cp = 0x180C;
const int _hyphenCp = 0x1806;
const int _niruguCp = 0x180A;

const Set<int> _fvsCps = <int>{0x180B, 0x180C, 0x180D, 0x180F};

const Map<String, int> _romanToCp = <String, int>{
  'ng': 0x1829,
  'gh': 0x182D,
  'ch': 0x1834,
  'sh': 0x1831,
  'a': 0x1820,
  'e': 0x1821,
  'i': 0x1822,
  'o': 0x1823,
  'u': 0x1824,
  'ö': 0x1825,
  'ü': 0x1826,
  'ē': 0x1827,
  'n': 0x1828,
  'b': 0x182A,
  'p': 0x182B,
  'q': 0x182C,
  'k': 0x182C,
  'γ': 0x182D,
  'g': 0x182D,
  'm': 0x182E,
  'l': 0x182F,
  's': 0x1830,
  'š': 0x1831,
  't': 0x1832,
  'd': 0x1833,
  'č': 0x1834,
  'ǰ': 0x1835,
  'j': 0x1835,
  'y': 0x1836,
  'r': 0x1837,
  'w': 0x1838,
  'v': 0x1838,
  'f': 0x1839,
  'c': 0x183C,
  'z': 0x183D,
  'kh': 0x183B,
  '-': _mvsCp,
  '=': _hyphenCp,
  '_': _niruguCp,
  '1': 0x180B,
  '2': 0x180C,
  '3': 0x180D,
  '4': 0x180F,
};

// Ordered longest-first so digraphs (`ng`, `gh`, `ch`, `sh`, `kh`) beat single letters.
const List<String> _keys = <String>[
  'ng',
  'gh',
  'ch',
  'sh',
  'kh',
  'a',
  'e',
  'i',
  'o',
  'u',
  'ö',
  'ü',
  'ē',
  'n',
  'b',
  'p',
  'q',
  'k',
  'γ',
  'g',
  'm',
  'l',
  's',
  'š',
  't',
  'd',
  'č',
  'ǰ',
  'j',
  'y',
  'r',
  'w',
  'v',
  'f',
  'c',
  'z',
  '-',
  '=',
  '_',
  '1',
  '2',
  '3',
  '4',
];

class RomanizationException implements Exception {
  const RomanizationException(this.message, this.input, this.offset);

  final String message;
  final String input;
  final int offset;

  @override
  String toString() => 'RomanizationException($offset): $message';
}

/// Converts Classical Mongolian romanization to Unicode Mongolian script (U+1800–U+18AF).
String toMongolianScript(String roman) {
  final src = roman.toLowerCase();
  final buf = StringBuffer();
  var i = 0;
  while (i < src.length) {
    if (src[i] == '.') {
      i++;
      continue;
    }
    String? key;
    for (final k in _keys) {
      if (src.startsWith(k, i)) {
        key = k;
        break;
      }
    }
    if (key == null) {
      throw RomanizationException('Unmapped char "${src[i]}"', roman, i);
    }
    final cp = _romanToCp[key];
    if (cp != null) {
      buf.writeCharCode(cp);
    }
    i += key.length;
    if (cp == _shaCp && i < src.length && src[i] == 'i') {
      buf.writeCharCode(_fvs2Cp);
    }
  }
  return buf.toString();
}

/// Code point of the last Hudum letter in [roman], skipping MVS/nirugu/FVS, or null.
int? finalHudumLetter(String roman) {
  final script = tryToMongolianScript(roman);
  if (script == null || script.isEmpty) return null;
  for (var i = script.length - 1; i >= 0; i--) {
    final c = script.codeUnitAt(i);
    if (c != _mvsCp && c != _niruguCp && !_fvsCps.contains(c)) {
      return c;
    }
  }
  return null;
}

String? tryToMongolianScript(String roman) {
  try {
    return toMongolianScript(roman);
  } on RomanizationException {
    return null;
  }
}

bool isRomanizable(String roman) => tryToMongolianScript(roman) != null;
