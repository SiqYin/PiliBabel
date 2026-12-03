// Ranks Mongolian script candidates by frequency prior, suffix penalty, and context.
// Ported from @gege-mn/gege-converter src/rank.ts (MIT).

import 'dart:math' as math;

import 'types.dart';

const double _suffixPenalty = 0.7;
const double _unsegmentedGuessPenalty = 0.6;
const String _directive = 'uruγu';
const double _directiveAfterRBoost = 4.0;

String? _previousWord(List<Token> tokens, int index) {
  for (var i = index - 1; i >= 0; i--) {
    final token = tokens[i];
    if (token.kind == TokenKind.space) continue;
    return token.kind == TokenKind.word ? token.text.toLowerCase() : null;
  }
  return null;
}

double scoreCandidate(Candidate candidate, List<Token> tokens, int index) {
  final suffixCount = candidate.segmentation.suffixes.length;
  final unsupported =
      candidate.provenance == Provenance.guess && suffixCount == 0
          ? _unsegmentedGuessPenalty
          : 1.0;
  final prev = _previousWord(tokens, index);
  final directive =
      candidate.classical == _directive && prev != null && prev.endsWith('р')
          ? _directiveAfterRBoost
          : 1.0;
  return candidate.prior *
      math.pow(_suffixPenalty, suffixCount) *
      unsupported *
      directive;
}

List<Candidate> rankMongolianCandidates(
  List<Candidate> candidates,
  List<Token> tokens,
  int index, {
  int maxCandidates = 5,
}) {
  final scored = <({Candidate candidate, double score})>[
    for (final c in candidates)
      (
        candidate: c,
        score: math.max(0.0, scoreCandidate(c, tokens, index)),
      ),
  ]..sort((a, b) => b.score.compareTo(a.score));

  final seen = <String>{};
  final kept = <({Candidate candidate, double score})>[];
  for (final item in scored) {
    if (!seen.add(item.candidate.script)) continue;
    kept.add(item);
    if (kept.length >= maxCandidates) break;
  }

  final total = kept.fold<double>(0.0, (sum, e) => sum + e.score);
  return [
    for (final item in kept)
      item.candidate.copyWith(confidence: total > 0 ? item.score / total : 0.0),
  ];
}
