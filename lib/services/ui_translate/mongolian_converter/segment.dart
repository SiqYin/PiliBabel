// Stem + suffix-chain segmentation.
// Ported from @gege-mn/gege-converter src/segment.ts (MIT).

import 'chars.dart';
import 'suffixes.dart';
import 'types.dart';
import 'verb.dart';

const int _minStemLength = 2;
const int _defaultMaxDepth = 3;

const Map<SuffixCategory, int> _slotOrder = <SuffixCategory, int>{
  SuffixCategory.derivational: 0,
  SuffixCategory.plural: 1,
  SuffixCategory.genitive: 2,
  SuffixCategory.accusative: 2,
  SuffixCategory.dativeLocative: 2,
  SuffixCategory.ablative: 2,
  SuffixCategory.instrumental: 2,
  SuffixCategory.comitative: 2,
  SuffixCategory.reflexive: 3,
  SuffixCategory.casePossessive: 3,
  SuffixCategory.particle: 4,
};

bool _fitsOrder(SuffixEntry suffix, List<SuffixEntry> chain) {
  if (chain.isEmpty) return true;
  return _slotOrder[suffix.category]! <= _slotOrder[chain.last.category]!;
}

List<String> _stemForms(String peeled, SuffixEntry suffix) {
  final forms = <String>[peeled];
  if (carriesStemN(suffix)) return forms;
  if (peeled.isEmpty || suffix.cyrillic.isEmpty) return forms;
  final suffixHead = suffix.cyrillic[0];
  final stemTail = peeled[peeled.length - 1];
  if (!isCyrillicVowel(suffixHead) && isCyrillicVowel(stemTail)) {
    forms.add(peeled.substring(0, peeled.length - 1));
  }
  return forms;
}

List<Segmentation> segmentWord(
  String word, {
  int maxDepth = _defaultMaxDepth,
}) {
  final harmony = harmonyOf(word);
  final out = <Segmentation>[];
  final detected = detectVerbEnding(word);
  final habitualEnding = detected?.kind == VerbEndingKind.participleHabitual
      ? detected!.ending
      : null;

  void walk(String rest, List<SuffixEntry> chain) {
    out.add(Segmentation(stem: rest, suffixes: chain.reversed.toList()));
    if (chain.length >= maxDepth) return;
    for (final suffix in suffixesEndingIn(rest)) {
      if (!harmonyAgrees(harmony, suffix.harmony)) continue;
      if (!_fitsOrder(suffix, chain)) continue;
      if (chain.isEmpty &&
          habitualEnding != null &&
          suffix.cyrillic.length <= habitualEnding.length &&
          habitualEnding.endsWith(suffix.cyrillic)) {
        continue;
      }
      final peeled = rest.substring(0, rest.length - suffix.cyrillic.length);
      for (final stem in _stemForms(peeled, suffix)) {
        if (stem.length < _minStemLength) continue;
        walk(stem, [...chain, suffix]);
      }
    }
  }

  walk(word, const []);
  return out;
}
