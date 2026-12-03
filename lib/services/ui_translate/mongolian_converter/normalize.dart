// Cyrillic-side normalisation: lowercase + Latin homoglyph folding.

const Map<String, String> _homoglyphs = <String, String>{
  'a': 'а',
  'c': 'с',
  'e': 'е',
  'o': 'о',
  'p': 'р',
  'x': 'х',
  'y': 'у',
  'A': 'А',
  'B': 'В',
  'C': 'С',
  'E': 'Е',
  'H': 'Н',
  'K': 'К',
  'M': 'М',
  'O': 'О',
  'P': 'Р',
  'T': 'Т',
  'X': 'Х',
  'Y': 'У',
};

String normalizeCyrillicWord(String word) {
  final buf = StringBuffer();
  for (var i = 0; i < word.length; i++) {
    final ch = word[i];
    buf.write(_homoglyphs[ch] ?? ch);
  }
  return buf.toString().toLowerCase();
}
