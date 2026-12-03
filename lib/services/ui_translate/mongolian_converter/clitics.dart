// Splits attached Cyrillic clitics (-руу/-рүү/-луу/-лүү, -гүй) into separate words.
// Ported from @gege-mn/gege-converter src/clitics.ts (MIT).

import 'normalize.dart';
import 'stem.dart';
import 'types.dart';

const List<({String form, bool afterR})> _directiveClitics = [
  (form: 'руу', afterR: false),
  (form: 'рүү', afterR: false),
  (form: 'луу', afterR: true),
  (form: 'лүү', afterR: true),
];

const String _negativeEnding = 'гүй';
const String _negativeWord = 'үгүй';
const int _minHostLength = 2;

bool _isAttested(String word) =>
    resolveStem(word).any((m) => m.provenance != Provenance.guess);

List<Token> _splitAt(Token token, int hostLength, [String? overrideWord]) {
  final cps = token.text.runes.map(String.fromCharCode).toList(growable: false);
  final boundary = token.start + hostLength;
  return [
    Token(
      kind: TokenKind.word,
      text: cps.sublist(0, hostLength).join(),
      start: token.start,
      end: boundary,
    ),
    Token(kind: TokenKind.space, text: ' ', start: boundary, end: boundary),
    Token(
      kind: TokenKind.word,
      text: overrideWord ?? cps.sublist(hostLength).join(),
      start: boundary,
      end: token.end,
    ),
  ];
}

List<Token>? _splitOne(Token token) {
  final normalized = normalizeCyrillicWord(token.text);
  if (_isAttested(normalized)) return null;

  for (final clitic in _directiveClitics) {
    if (!normalized.endsWith(clitic.form)) continue;
    final stem = normalized.substring(0, normalized.length - clitic.form.length);
    if (stem.length < _minHostLength || !_isAttested(stem)) continue;
    if (stem.endsWith('р') != clitic.afterR) continue;
    return _splitAt(token, stem.length);
  }

  if (normalized.endsWith(_negativeEnding)) {
    final host = normalized.substring(
      0,
      normalized.length - _negativeEnding.length,
    );
    if (host.length >= _minHostLength) {
      return _splitAt(token, host.length, _negativeWord);
    }
  }
  return null;
}

List<Token> splitMongolianClitics(List<Token> tokens) {
  final out = <Token>[];
  var split = false;
  for (final token in tokens) {
    final parts = token.kind == TokenKind.word ? _splitOne(token) : null;
    if (parts == null) {
      out.add(token);
      continue;
    }
    split = true;
    out.addAll(parts);
  }
  return split ? out : tokens;
}
