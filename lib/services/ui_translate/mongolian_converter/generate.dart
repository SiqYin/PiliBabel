// Assembles Classical stems and suffix chains into Traditional Mongolian script candidates.
// Ported from @gege-mn/gege-converter src/generate.ts (MIT).

import 'allomorph.dart';
import 'normalize.dart';
import 'ordinal.dart';
import 'romanize.dart';
import 'segment.dart';
import 'stem.dart';
import 'suffixes.dart';
import 'types.dart';
import 'verb_stem.dart';

const double _offConvention = 0.25;

bool _endsInJoinedSuffix(String classical) =>
    classical.contains('-') && !kChachlagRegExp.hasMatch(classical);

String? assembleClassical(
  String stemClassical,
  Segmentation segmentation, [
  StylisticSuffixes stylistic = StylisticSuffixes.attached,
]) {
  var out = stemClassical;
  for (final suffix in segmentation.suffixes) {
    if (!allomorphFits(suffix.after, out)) return null;
    if (!suffix.stylistic) {
      out += '${suffix.separate ? '-' : ''}${suffix.classical}';
    } else if (stylistic == StylisticSuffixes.joined ||
        _endsInJoinedSuffix(out)) {
      out += '-${suffix.classical}';
    } else {
      out = '${fuseChachlag(out)}${suffix.classical}';
    }
  }
  return out;
}

List<String> _stemReadings(StemMatch match, Segmentation segmentation) {
  if (!match.hiddenN || segmentation.suffixes.isEmpty) {
    return [match.classical];
  }
  final innermost = segmentation.suffixes.first;
  if (!carriesStemN(innermost)) return [match.classical];
  final restored = withUnstableN(match.classical);
  return restored == match.classical
      ? [restored]
      : [match.classical, restored];
}

double _chainShare(Segmentation segmentation) {
  var product = 1.0;
  for (final suffix in segmentation.suffixes) {
    if (suffix.share != null) product *= suffix.share!;
  }
  return product;
}

StylisticSuffixes _otherStyle(StylisticSuffixes style) =>
    style == StylisticSuffixes.attached
        ? StylisticSuffixes.joined
        : StylisticSuffixes.attached;

bool _onTwinRow(Segmentation segmentation) =>
    segmentation.suffixes.any((s) => s.stylistic && !s.separate);

List<({String classical, double weight})> _spellings(
  String stemClassical,
  Segmentation segmentation,
  StylisticSuffixes style,
) {
  String? spell(StylisticSuffixes s) => assembleClassical(
        styleOrdinal(segmentation.stem, stemClassical, s),
        segmentation,
        s,
      );

  final other = spell(_otherStyle(style));
  if (_onTwinRow(segmentation)) {
    return other == null ? const [] : [(classical: other, weight: _offConvention)];
  }
  final preferred = spell(style);
  if (preferred == null) return const [];
  if (other == null || other == preferred) {
    return [(classical: preferred, weight: 1.0)];
  }
  return [
    (classical: preferred, weight: 1.0),
    (classical: other, weight: _offConvention),
  ];
}

List<Candidate> buildMongolianCandidates(
  String word, {
  StylisticSuffixes stylisticSuffixes = StylisticSuffixes.attached,
}) {
  final normalized = normalizeCyrillicWord(word);
  final found = <Candidate>[];

  for (final segmentation in segmentWord(normalized)) {
    final innermost =
        segmentation.suffixes.isEmpty ? null : segmentation.suffixes.first;
    for (final match in resolveStem(segmentation.stem, innermost)) {
      for (final stemClassical in _stemReadings(match, segmentation)) {
        for (final sp in _spellings(
          stemClassical,
          segmentation,
          stylisticSuffixes,
        )) {
          final script = tryToMongolianScript(sp.classical);
          if (script == null || script.isEmpty) continue;
          found.add(
            Candidate(
              classical: sp.classical,
              script: script,
              prior: match.prior * _chainShare(segmentation) * sp.weight,
              confidence: 0,
              provenance: match.provenance,
              segmentation: segmentation,
            ),
          );
        }
      }
    }
  }

  final hasHighTrust = found.any(
    (c) =>
        c.provenance == Provenance.lexicon ||
        c.provenance == Provenance.harvested,
  );
  if (!hasHighTrust) {
    final verb = parseVerb(normalized);
    if (verb != null) {
      final script = tryToMongolianScript(verb.classical);
      if (script != null && script.isNotEmpty) {
        found.add(
          Candidate(
            classical: verb.classical,
            script: script,
            prior: (verb.stem.provenance == Provenance.lexicon
                    ? 1.0
                    : kHarvestedPrior) *
                verb.suffix.share *
                (verb.restored ? kRestoredDiscount : 1.0),
            confidence: 0,
            provenance: verb.stem.provenance,
            segmentation: Segmentation(
              stem: verb.stem.cyrillic,
              suffixes: const [],
            ),
          ),
        );
      }
    }
  }

  return found;
}
