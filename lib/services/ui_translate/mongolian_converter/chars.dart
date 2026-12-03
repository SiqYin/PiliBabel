// Character classes and vowel harmony helpers for Mongolian Cyrillic & Hudum.

import 'types.dart';

/// Suffix connector / chachlag separator (Unicode 16.0 core spec ch. 13.5).
const String kMongolianMvs = '\u180E';

const String _backVowels = 'аоуяёы';
const String _frontVowels = 'эөүе';
const String _neutralVowels = 'ийю';
const String _cyrillicVowels = '$_backVowels$_frontVowels$_neutralVowels';
const String _cyrillicLetters = 'абвгдеёжзийклмнопрстуүфхцчшщъыьэюяө';
const String _cyrillicAll = '$_cyrillicLettersАБВГДЕЁЖЗИЙКЛМНОПРСТУҮФХЦЧШЩЪЫЬЭЮЯӨ';

bool isCyrillicVowel(String ch) =>
    ch.isNotEmpty && _cyrillicVowels.contains(ch);

bool isCyrillicLetter(String ch) =>
    ch.isNotEmpty && _cyrillicAll.contains(ch);

Harmony harmonyOf(String word) {
  final lower = word.toLowerCase();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    if (_backVowels.contains(ch)) return Harmony.masculine;
    if (_frontVowels.contains(ch)) return Harmony.feminine;
  }
  return Harmony.neutral;
}

bool harmonyAgrees(Harmony stem, Harmony? required) {
  if (required == null) return true;
  if (stem == Harmony.neutral) return required == Harmony.feminine;
  return stem == required;
}

bool isLatinLetter(String ch) {
  if (ch.length != 1) return false;
  final u = ch.codeUnitAt(0);
  return (u >= 0x41 && u <= 0x5A) || (u >= 0x61 && u <= 0x7A);
}

bool isDigitChar(String ch) {
  if (ch.length != 1) return false;
  final u = ch.codeUnitAt(0);
  return (u >= 0x30 && u <= 0x39) || (u >= 0x1810 && u <= 0x1819);
}

bool isSpaceChar(String ch) => ch.trim().isEmpty;
