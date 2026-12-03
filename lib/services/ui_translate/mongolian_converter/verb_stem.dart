// Verb morphology parsing off `-х` infinitive stems.
// Ported from @gege-mn/gege-converter src/verb-stem.ts (MIT).

import 'allomorph.dart';
import 'chars.dart';
import 'lexicon_store.dart';
import 'types.dart';
import 'verb_suffixes.dart';

const int _minStemLength = 2;
const List<String> _stemVowels = <String>['э', 'а', 'о', 'ө', 'и', 'у', 'ү'];
const String _cyrillicVowels = 'аэиоөуүяеёюы';
const String _classicalVowels = 'aeiouüö';

class VerbParse {
  const VerbParse({
    required this.stem,
    required this.suffix,
    required this.classical,
    this.restored = false,
  });

  final VerbStem stem;
  final VerbSuffixEntry suffix;
  final String classical;
  final bool restored;
}

List<VerbStem> _restoreStemVowel(String head) {
  if (head.isEmpty) return const [];
  final last = head[head.length - 1];
  if (_cyrillicVowels.contains(last)) return const [];
  final out = <VerbStem>[];
  for (final v in _stemVowels) {
    final stem = MongolianLexiconStore.lookupVerbStem('$head$v');
    if (stem != null) out.add(stem);
  }
  return out;
}

String _joinVerb(String stem, VerbSuffixEntry suffix) {
  final last = stem.isEmpty ? '' : stem[stem.length - 1];
  final links =
      suffix.linking &&
      last.isNotEmpty &&
      !_classicalVowels.contains(last) &&
      allomorphFits(suffix.linkingAfter, stem);
  if (!links) return '$stem${suffix.classical}';
  return '$stem${suffix.harmony == Harmony.feminine ? 'ü' : 'u'}${suffix.classical}';
}

VerbParse? parseVerb(String word) {
  final harmony = harmonyOf(word);
  for (final suffix in verbSuffixesEndingIn(word)) {
    if (!harmonyAgrees(harmony, suffix.harmony)) continue;
    final head = word.substring(0, word.length - suffix.cyrillic.length);
    for (var i = head.length; i >= _minStemLength; i--) {
      final stem = MongolianLexiconStore.lookupVerbStem(head.substring(0, i));
      if (stem == null) continue;
      if (i != head.length) break;
      if (!allomorphFits(suffix.after, stem.classical)) break;
      return VerbParse(
        stem: stem,
        suffix: suffix,
        classical: _joinVerb(stem.classical, suffix),
      );
    }

    for (final s in _restoreStemVowel(head)) {
      if (allomorphFits(suffix.after, s.classical)) {
        return VerbParse(
          stem: s,
          suffix: suffix,
          classical: _joinVerb(s.classical, suffix),
          restored: true,
        );
      }
    }
  }
  return null;
}
