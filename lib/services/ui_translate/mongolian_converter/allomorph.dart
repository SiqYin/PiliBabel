// Suffix allomorph selection conditioned on the Classical stem's final letter.

import 'romanize.dart';
import 'types.dart';

bool _isVowelLetter(int cp) => cp >= 0x1820 && cp <= 0x1827;

const int _naCp = 0x1828;
const int _baCp = 0x182A;

// Хатуу дэвсгэр: б, г/γ, с, д, р.
const Set<int> _hardFinals = <int>{0x182A, 0x182D, 0x1830, 0x1833, 0x1837};

bool allomorphFits(StemCondition? condition, String stemClassical) {
  if (condition == null) return true;
  final cp = finalHudumLetter(stemClassical);
  if (cp == null) return true;
  return switch (condition) {
    StemCondition.vowel => _isVowelLetter(cp),
    StemCondition.consonant => !_isVowelLetter(cp),
    StemCondition.consonantNotN => !_isVowelLetter(cp) && cp != _naCp,
    StemCondition.n => cp == _naCp,
    StemCondition.hard => _hardFinals.contains(cp),
    StemCondition.notHard => !_hardFinals.contains(cp),
    StemCondition.b => cp == _baCp,
  };
}

bool endsInHudumVowel(String stemClassical) {
  final cp = finalHudumLetter(stemClassical);
  return cp != null && _isVowelLetter(cp);
}
