/// Pure Dart port of `shavian-transliteratar/web/numbers.js` (v0.2.0).
library;

const List<String> _kOnes = <String>[
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight',
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen',
];

const List<String> _kTens = <String>[
  '', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty',
  'ninety',
];

const Map<String, String> _kOrd = <String, String>{
  'one': 'first',
  'two': 'second',
  'three': 'third',
  'five': 'fifth',
  'eight': 'eighth',
  'nine': 'ninth',
  'twelve': 'twelfth',
};

const List<String> _kScales = <String>[
  '',
  'thousand',
  'million',
  'billion',
  'trillion',
  'quadrillion',
  'quintillion',
  'sextillion',
  'septillion',
  'octillion',
  'nonillion',
  'decillion',
];

final RegExp _kLeadingZerosRe = RegExp(r'^0+(?=\d)');
final RegExp _kTimeRe = RegExp(r'^(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$');
final RegExp _kFractionRe = RegExp(r'^(\d+)\/(\d+)$');
final RegExp _kDottedRe = RegExp(r'^(\d+(?:\.\d+){2,})$');
final RegExp _kOrdinalRe = RegExp(r'^(\d+)(st|nd|rd|th)$');
final RegExp _kCommaDecRe = RegExp(r'^(\d{1,3}(?:,\d{3})+)(?:\.(\d+))?$');
final RegExp _kDecRe = RegExp(r'^(\d+)\.(\d+)$');
final RegExp _kIntRe = RegExp(r'^(\d+)$');

String _threeDigitsToWords(int n) {
  final parts = <String>[];
  if (n >= 100) {
    parts.add('${_kOnes[n ~/ 100]} hundred');
    n %= 100;
  }
  if (n >= 20) {
    final rem = n % 10;
    parts.add(rem != 0 ? '${_kTens[n ~/ 10]}-${_kOnes[rem]}' : _kTens[n ~/ 10]);
  } else if (n > 0) {
    parts.add(_kOnes[n]);
  }
  return parts.join(' ');
}

String _digitWords(String s) {
  final buf = <String>[];
  for (var i = 0; i < s.length; i++) {
    buf.add(_kOnes[s.codeUnitAt(i) - 48]);
  }
  return buf.join(' ');
}

String intToWordsStr(String input) {
  final s = input.replaceFirst(_kLeadingZerosRe, '');
  if (s == '0') return 'zero';
  if (s.length > _kScales.length * 3) return _digitWords(s);
  final groups = <String>[];
  for (var end = s.length; end > 0; end -= 3) {
    final start = end - 3 > 0 ? end - 3 : 0;
    groups.insert(0, s.substring(start, end));
  }
  final parts = <String>[];
  for (var gi = 0; gi < groups.length; gi++) {
    final g = int.parse(groups[gi]);
    if (g == 0) continue;
    final scale = _kScales[groups.length - 1 - gi];
    parts.add(
      scale.isNotEmpty
          ? '${_threeDigitsToWords(g)} $scale'
          : _threeDigitsToWords(g),
    );
  }
  return parts.join(' ');
}

String _ordinalizeWords(String words) {
  final parts = words.split(' ');
  final last = parts.last;
  final hy = last.split('-');
  var tail = hy.last;
  if (_kOrd.containsKey(tail)) {
    tail = _kOrd[tail]!;
  } else if (tail.endsWith('y')) {
    tail = '${tail.substring(0, tail.length - 1)}ieth';
  } else {
    tail = '${tail}th';
  }
  hy[hy.length - 1] = tail;
  parts[parts.length - 1] = hy.join('-');
  return parts.join(' ');
}

String _ordinalPlural(String word) {
  if (word == 'half') return 'halves';
  if (word == 'quarter') return 'quarters';
  return '${word}s';
}

String? _fractionToWords(String numStr, String denStr) {
  final numVal = int.parse(numStr);
  final denVal = int.parse(denStr);
  if (denVal == 0 || denVal > 100000) return null;
  final String denBase;
  if (denVal == 2) {
    denBase = 'half';
  } else if (denVal == 4) {
    denBase = 'quarter';
  } else {
    denBase = _ordinalizeWords(intToWordsStr(denStr));
  }
  final numWords = numVal == 1
      ? 'one'
      : intToWordsStr(numStr.replaceFirst(_kLeadingZerosRe, ''));
  return '$numWords ${numVal == 1 ? denBase : _ordinalPlural(denBase)}';
}

String? _timeToWords(RegExpMatch m) {
  final h = int.parse(m.group(1)!);
  final mi = int.parse(m.group(2)!);
  if (h > 23 || mi > 59) return null;
  var out = intToWordsStr(m.group(1)!.replaceFirst(_kLeadingZerosRe, ''));
  if (mi == 0) {
    out += " o'clock";
  } else if (mi < 10) {
    out += ' oh ${_kOnes[mi]}';
  } else {
    out += ' ${intToWordsStr(m.group(2)!)}';
  }
  final secStr = m.group(3);
  if (secStr != null) {
    final ss = int.parse(secStr);
    if (ss > 59) return null;
    out += ' and ${intToWordsStr(secStr)}${ss == 1 ? ' second' : ' seconds'}';
  }
  return out;
}

String _yearToWords(String s) {
  final n = int.parse(s);
  if (n % 1000 == 0) return intToWordsStr(s);
  if (n % 100 == 0) return '${intToWordsStr(s.substring(0, 2))} hundred';
  final hi = intToWordsStr(s.substring(0, 2));
  final lo = int.parse(s.substring(2));
  if (lo == 0) return '$hi hundred';
  if (lo < 10) return '$hi oh ${_kOnes[lo]}';
  return '$hi ${intToWordsStr(s.substring(2))}';
}

String _readDigitGroup(String s) {
  if (s.length > 1 && s.codeUnitAt(0) == 48) return _digitWords(s);
  return intToWordsStr(s);
}

String? numberTokenToWords(String raw) {
  RegExpMatch? m;
  if ((m = _kTimeRe.firstMatch(raw)) != null) return _timeToWords(m!);
  if ((m = _kFractionRe.firstMatch(raw)) != null) {
    return _fractionToWords(m!.group(1)!, m.group(2)!);
  }
  if (_kDottedRe.hasMatch(raw)) {
    return raw.split('.').map(_readDigitGroup).join(' point ');
  }
  if ((m = _kOrdinalRe.firstMatch(raw)) != null) {
    return _ordinalizeWords(intToWordsStr(m!.group(1)!));
  }
  if ((m = _kCommaDecRe.firstMatch(raw)) != null) {
    final intPart = m!.group(1)!.replaceAll(',', '');
    var words = intToWordsStr(intPart);
    final frac = m.group(2);
    if (frac != null) {
      words += ' point ${_digitWords(frac)}';
    }
    return words;
  }
  if ((m = _kDecRe.firstMatch(raw)) != null) {
    return '${intToWordsStr(m!.group(1)!)} point ${_digitWords(m.group(2)!)}';
  }
  if ((m = _kIntRe.firstMatch(raw)) != null) {
    if (raw.length > 1 && raw.codeUnitAt(0) == 48) return _digitWords(raw);
    if (raw.length == 4 &&
        (raw.codeUnitAt(0) == 49 || raw.codeUnitAt(0) == 50)) {
      return _yearToWords(raw);
    }
    return intToWordsStr(raw);
  }
  return null;
}
