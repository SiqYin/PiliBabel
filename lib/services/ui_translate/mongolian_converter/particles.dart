// Attaching particles (ч and people-plural нар) written apart in Cyrillic.
// Ported from @gege-mn/gege-converter src/particles.ts (MIT).

import 'chars.dart';
import 'generate.dart';
import 'normalize.dart';
import 'people_plural.dart';
import 'romanize.dart';
import 'types.dart';

const Map<String, ({String masculine, String feminine})> _particles = {
  'ч': (masculine: 'ču', feminine: 'čü'),
};

final RegExp _capitalisedRegExp = RegExp(r'^[А-ЯЁӨҮ][а-яёөү]');
final RegExp _initialRegExp = RegExp(r'^[А-ЯЁӨҮ][а-яёөү]?$');
final RegExp _notANameRegExp = RegExp(
  r'(?:ийн|ын|йн|ны|ний|ийг|ыг|аас|ээс|оос|өөс|аар|ээр|оор|өөр|тай|тэй|той|[сдх](?:ан|эн|он|өн)|[дл][аэоө]г|х)$',
);

int? _wordBefore(List<Token> tokens, int index) {
  if (index - 1 < 0 || tokens[index - 1].kind != TokenKind.space) return null;
  if (index - 2 >= 0 && tokens[index - 2].kind == TokenKind.word) {
    return index - 2;
  }
  return null;
}

String? _nextWord(List<Token> tokens, int index) {
  if (index + 1 >= tokens.length || tokens[index + 1].kind != TokenKind.space) {
    return null;
  }
  if (index + 2 >= tokens.length) return null;
  final next = tokens[index + 2];
  return next.kind == TokenKind.word ? normalizeCyrillicWord(next.text) : null;
}

bool _startsSentence(List<Token> tokens, int index) {
  if (index - 1 < 0) return true;
  final before = tokens[index - 1];
  if (before.kind == TokenKind.space && before.text.contains('\n')) return true;
  final mark =
      before.kind == TokenKind.space && index - 2 >= 0 ? tokens[index - 2] : before;
  return mark.kind == TokenKind.punctuation &&
      !const {',', '-', '\u2010', '\u2011', '\u2013'}.contains(mark.text);
}

bool _followsInitial(List<Token> tokens, int index) {
  final dot = index - 1 >= 0 && tokens[index - 1].kind == TokenKind.space
      ? index - 2
      : index - 1;
  if (dot < 1 || dot >= tokens.length) return false;
  return tokens[dot].text == '.' &&
      _initialRegExp.hasMatch(tokens[dot - 1].text);
}

bool _isPersonName(List<Token> tokens, int index) {
  final text = tokens[index].text;
  final word = normalizeCyrillicWord(text);
  if (!_capitalisedRegExp.hasMatch(text)) return false;
  if (kGivenNames.contains(word)) return true;
  if (kNotNames.contains(word) || _notANameRegExp.hasMatch(word)) return false;
  if (_followsInitial(tokens, index)) return true;
  final attested = buildMongolianCandidates(word)
      .where((c) => c.provenance != Provenance.guess)
      .toList(growable: false);
  if (_startsSentence(tokens, index)) return attested.isEmpty;
  return attested.isEmpty ||
      attested.any((c) => c.segmentation.suffixes.isEmpty);
}

bool _isPersonNoun(String word) =>
    kPeopleNouns.contains(word) ||
    (word.length > 3 && word.endsWith('гч') && !kSunAgentNouns.contains(word));

bool _isPluralOf(List<Token> tokens, int host, int index) {
  if (index - 1 >= 0 && tokens[index - 1].text.contains('\n')) return false;
  final text = tokens[index].text;
  final form = normalizeCyrillicWord(text);
  final next = _nextWord(tokens, index) ?? '';
  if (form == 'нар' && kSunNextPrefixes.any(next.startsWith)) return false;
  if (form == 'нарт' && kSunlitNextPrefixes.any(next.startsWith)) return false;
  if (_isPersonNoun(normalizeCyrillicWord(tokens[host].text))) return true;
  return text == text.toLowerCase() && _isPersonName(tokens, host);
}

Token? _hostOf(List<Token> tokens, int index) {
  if (index < 0 || index >= tokens.length) return null;
  final token = tokens[index];
  if (token.kind != TokenKind.word) return null;
  final word = normalizeCyrillicWord(token.text);
  if (!_particles.containsKey(word) && !kPluralForms.containsKey(word)) {
    return null;
  }
  final host = _wordBefore(tokens, index);
  if (host == null) return null;
  if (kPluralForms.containsKey(word) && !_isPluralOf(tokens, host, index)) {
    return null;
  }
  return tokens[host];
}

Candidate? particleCandidate(
  List<Token> tokens,
  int index, {
  StylisticSuffixes stylisticSuffixes = StylisticSuffixes.attached,
}) {
  final host = _hostOf(tokens, index);
  if (host == null) return null;
  final word = normalizeCyrillicWord(tokens[index].text);
  final plural = kPluralForms[word];
  final String classical;
  if (plural != null) {
    classical = plural.replaceAll(
      '+',
      stylisticSuffixes == StylisticSuffixes.joined ? '-' : '',
    );
  } else {
    final forms = _particles[word]!;
    classical = harmonyOf(normalizeCyrillicWord(host.text)) == Harmony.masculine
        ? forms.masculine
        : forms.feminine;
  }
  return Candidate(
    classical: classical,
    script: toMongolianScript(classical),
    prior: 1.0,
    confidence: 0,
    provenance: Provenance.lexicon,
    segmentation: Segmentation(stem: word, suffixes: const []),
  );
}

List<Token> attachMongolianParticles(List<Token> tokens) {
  var changed = false;
  final out = <Token>[];
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    if (token.kind == TokenKind.space && _hostOf(tokens, i + 1) != null) {
      changed = true;
      out.add(token.copyWith(text: kMongolianMvs));
    } else {
      out.add(token);
    }
  }
  return changed ? out : tokens;
}
