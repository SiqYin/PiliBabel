// Splits input text into typed tokens using Unicode code-point boundaries.

import 'chars.dart';
import 'types.dart';

TokenKind _kindOf(String ch) {
  if (isCyrillicLetter(ch)) return TokenKind.word;
  if (isDigitChar(ch)) return TokenKind.number;
  if (isLatinLetter(ch)) return TokenKind.latin;
  if (isSpaceChar(ch)) return TokenKind.space;
  return TokenKind.punctuation;
}

List<Token> tokenizeMongolianText(String text) {
  final cps = text.runes.map(String.fromCharCode).toList(growable: false);
  final tokens = <Token>[];
  var start = 0;
  while (start < cps.length) {
    final kind = _kindOf(cps[start]);
    var end = start + 1;
    while (end < cps.length && _kindOf(cps[end]) == kind) {
      end++;
    }
    tokens.add(
      Token(
        kind: kind,
        text: cps.sublist(start, end).join(),
        start: start,
        end: end,
      ),
    );
    start = end;
  }
  return tokens;
}
