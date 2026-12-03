// Pure-Dart port of @gege-mn/gege-converter types (MIT).

enum Harmony { masculine, feminine, neutral }

enum TokenKind { word, space, punctuation, number, latin, other }

enum StylisticSuffixes { attached, joined }

enum SuffixCategory {
  genitive,
  accusative,
  dativeLocative,
  ablative,
  instrumental,
  comitative,
  reflexive,
  plural,
  particle,
  casePossessive,
  derivational,
}

enum StemCondition {
  vowel,
  consonant,
  consonantNotN,
  n,
  hard,
  notHard,
  b,
}

enum Provenance { lexicon, harvested, toli, guess }

enum VerbEndingKind {
  converbPerfective,
  converbImperfective,
  converbConditional,
  converbTerminative,
  participlePast,
  participleHabitual,
  tensePresent,
  tensePast,
  evidential,
  negative,
  agent,
}

class Token {
  const Token({
    required this.kind,
    required this.text,
    required this.start,
    required this.end,
  });

  final TokenKind kind;
  final String text;
  final int start;
  final int end;

  Token copyWith({String? text}) => Token(
        kind: kind,
        text: text ?? this.text,
        start: start,
        end: end,
      );
}

class SuffixEntry {
  const SuffixEntry({
    required this.cyrillic,
    required this.classical,
    required this.category,
    required this.separate,
    this.harmony,
    this.after,
    this.stylistic = false,
    this.share,
  });

  final String cyrillic;
  final String classical;
  final SuffixCategory category;
  final Harmony? harmony;
  final StemCondition? after;
  final bool separate;
  final bool stylistic;
  final double? share;
}

class LexiconEntry {
  const LexiconEntry({
    required this.cyrillic,
    required this.classical,
    required this.freq,
    this.hiddenN,
  });

  final String cyrillic;
  final String classical;
  final double freq;
  final bool? hiddenN;
}

class Segmentation {
  const Segmentation({
    required this.stem,
    required this.suffixes,
  });

  final String stem;
  final List<SuffixEntry> suffixes;
}

class Candidate {
  const Candidate({
    required this.classical,
    required this.script,
    required this.prior,
    required this.confidence,
    required this.provenance,
    required this.segmentation,
  });

  final String classical;
  final String script;
  final double prior;
  final double confidence;
  final Provenance provenance;
  final Segmentation segmentation;

  Candidate copyWith({double? confidence}) => Candidate(
        classical: classical,
        script: script,
        prior: prior,
        confidence: confidence ?? this.confidence,
        provenance: provenance,
        segmentation: segmentation,
      );
}

class VerbEnding {
  const VerbEnding({
    required this.kind,
    required this.ending,
  });

  final VerbEndingKind kind;
  final String ending;
}

class VerbSuffixEntry {
  const VerbSuffixEntry({
    required this.cyrillic,
    required this.classical,
    required this.kind,
    required this.share,
    this.harmony,
    this.after,
    this.linking = false,
    this.linkingAfter,
  });

  final String cyrillic;
  final String classical;
  final VerbEndingKind kind;
  final Harmony? harmony;
  final StemCondition? after;
  final double share;
  final bool linking;
  final StemCondition? linkingAfter;
}
