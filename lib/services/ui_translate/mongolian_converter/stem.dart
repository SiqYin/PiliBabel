// Stem resolution + morphological restoration + out-of-vocabulary guesser.
// Ported from @gege-mn/gege-converter src/stem.ts (MIT).

import 'allomorph.dart';
import 'chars.dart';
import 'lexicon_store.dart';
import 'romanize.dart';
import 'types.dart';

class StemMatch {
  const StemMatch({
    required this.classical,
    required this.prior,
    required this.provenance,
    this.hiddenN = false,
  });

  final String classical;
  final double prior;
  final Provenance provenance;
  final bool hiddenN;

  StemMatch copyWith({String? classical}) => StemMatch(
        classical: classical ?? this.classical,
        prior: prior,
        provenance: provenance,
        hiddenN: hiddenN,
      );
}

const double kGuessPrior = 0.15;
const double kHarvestedPrior = 0.5;
const double kToliPrior = 0.25;
const double kRestoredDiscount = 0.8;

String withUnstableN(String classical) {
  if (classical.endsWith('n')) return classical;
  final base = RegExp(r'-[ae]$').hasMatch(classical)
      ? classical.substring(0, classical.length - 2) +
          classical.substring(classical.length - 1)
      : classical;
  return '${base}n';
}

const Map<String, String> _letterMap = <String, String>{
  'а': 'a',
  'б': 'b',
  'в': 'b',
  'д': 'd',
  'е': 'e',
  'ё': 'yo',
  'ж': 'ǰ',
  'з': 'ǰ',
  'и': 'i',
  'й': 'i',
  'к': 'k',
  'л': 'l',
  'м': 'm',
  'н': 'n',
  'о': 'o',
  'ө': 'ö',
  'п': 'p',
  'р': 'r',
  'с': 's',
  'т': 't',
  'у': 'u',
  'ү': 'ü',
  'ф': 'f',
  'ц': 'č',
  'ч': 'č',
  'ш': 'š',
  'щ': 'šč',
  'ъ': '',
  'ы': 'i',
  'ь': 'i',
  'э': 'e',
  'ю': 'yu',
  'я': 'ya',
};

const String _vowels = 'аоуэөүиеёюя';
const List<String> _unstable = <String>['и', 'о', 'ө', 'у', 'ү', 'а', 'э', 'ы'];
const List<String> _absorbedFinalVowels = <String>['а', 'э'];
const int _minSoftSignStem = 3;

({String classical, int end})? _readGlide(List<String> chars, int i) {
  if (i <= 0 || i + 1 >= chars.length) return null;
  final ch = chars[i];
  final prev = chars[i - 1];
  if (_vowels.contains(prev) || 'ыйъь'.contains(prev)) return null;
  if (ch != 'ъ' && ch != 'ь' && ch != 'и') return null;
  final next = chars[i + 1];
  String vowel;
  String lenMark;
  if (next == 'я' || next == 'а') {
    vowel = 'a';
    lenMark = 'а';
  } else if (next == 'е') {
    vowel = 'e';
    lenMark = 'э';
  } else {
    return null;
  }
  if (next == 'а' && ch != 'и') return null;
  var end = i + 2;
  if (end < chars.length && chars[end] == lenMark) {
    end++;
  }
  final isFinal = end == chars.length;
  return (classical: 'iy${isFinal ? '-' : ''}$vowel', end: end);
}

String _closeOpenSyllable(String out, String? lastCyrillic, bool front) {
  switch (lastCyrillic) {
    case 'х':
      return '$out${front ? 'ü' : 'u'}';
    case 'ч':
    case 'ж':
      return '${out}i';
    case 'ц':
      return '$out${front ? 'e' : 'a'}';
    case 'ш':
      if (out.isEmpty) return 'si';
      return '${out.substring(0, out.length - 1)}si';
    default:
      return out;
  }
}

String guessStem(String cyrillic) {
  final harmony = harmonyOf(cyrillic);
  final front = harmony == Harmony.feminine || harmony == Harmony.neutral;
  final chars = cyrillic.toLowerCase().split('');
  final buf = StringBuffer();
  var seenVowel = false;
  for (var i = 0; i < chars.length; i++) {
    final ch = chars[i];
    if (_vowels.contains(ch) && i + 1 < chars.length && chars[i + 1] == ch) {
      continue;
    }
    final glide = _readGlide(chars, i);
    if (glide != null) {
      buf.write(glide.classical);
      seenVowel = true;
      i = glide.end - 1;
      continue;
    }
    if ((ch == 'ю' && i + 1 < chars.length && chars[i + 1] == 'у') ||
        (ch == 'я' && i + 1 < chars.length && chars[i + 1] == 'а')) {
      buf.write(ch == 'ю' ? 'yu' : 'ya');
      seenVowel = true;
      i++;
      continue;
    }
    if (ch == 'н' &&
        i + 1 < chars.length &&
        (chars[i + 1] == 'г' || chars[i + 1] == 'х')) {
      buf.write('ng');
    } else if (ch == 'г') {
      buf.write(front ? 'g' : 'γ');
    } else if (ch == 'х') {
      buf.write(front ? 'k' : 'q');
    } else if (ch == 'в') {
      buf.write(i == 0 ? 'w' : 'b');
    } else if (ch == 'о') {
      buf.write(seenVowel ? 'u' : 'o');
    } else if (ch == 'ө') {
      buf.write(seenVowel ? 'ü' : 'ö');
    } else if (ch == 'ё') {
      buf.write(seenVowel ? 'yu' : 'yo');
    } else {
      buf.write(_letterMap[ch] ?? '');
    }
    if (_vowels.contains(ch)) seenVowel = true;
  }
  return _closeOpenSyllable(
    buf.toString(),
    chars.isEmpty ? null : chars.last,
    front,
  );
}

List<String> _restoreUnstableVowel(String cyrillic) {
  if (cyrillic.length < 3) return const [];
  final last = cyrillic[cyrillic.length - 1];
  final prev = cyrillic[cyrillic.length - 2];
  if (_vowels.contains(last) || _vowels.contains(prev)) return const [];
  final head = cyrillic.substring(0, cyrillic.length - 1);
  return [
    for (final v in _unstable)
      if (MongolianLexiconStore.hasAnyAttested('$head$v$last')) '$head$v$last',
  ];
}

List<String> _dropLinkingN(String cyrillic) {
  if (cyrillic.length < 4) return const [];
  if (cyrillic[cyrillic.length - 1] != 'н') return const [];
  final linkingVowel = cyrillic[cyrillic.length - 2];
  if (!_vowels.contains(linkingVowel)) return const [];
  final stem = cyrillic.substring(0, cyrillic.length - 2);
  return MongolianLexiconStore.hasAnyAttested(stem) ? [stem] : const [];
}

List<String> _dropLinkingG(String cyrillic, SuffixEntry? innermost) {
  if (innermost == null || innermost.cyrillic.isEmpty) return const [];
  final head = innermost.cyrillic[0];
  if (!isCyrillicVowel(head)) return const [];
  if (cyrillic.length < 4) return const [];
  if (cyrillic[cyrillic.length - 1] != 'г') return const [];
  final stem = cyrillic.substring(0, cyrillic.length - 1);
  final last = stem[stem.length - 1];
  if (!_vowels.contains(last) && last != 'й' && last != 'н') return const [];
  return MongolianLexiconStore.hasAnyAttested(stem) ? [stem] : const [];
}

List<String> _unstableNStems(String cyrillic) {
  if (cyrillic.length < 4) return const [];
  if (cyrillic[cyrillic.length - 1] != 'н') return const [];
  final stem = cyrillic.substring(0, cyrillic.length - 1);
  if (stem.endsWith('й')) return const [];
  return MongolianLexiconStore.hasAnyAttested(stem) ? [stem] : const [];
}

List<String> _softSignStems(String cyrillic, SuffixEntry? innermost) {
  if (innermost == null || innermost.cyrillic.isEmpty) return const [];
  final head = innermost.cyrillic[0];
  if (cyrillic.length < _minSoftSignStem) return const [];
  final last = cyrillic[cyrillic.length - 1];
  if (head == 'й') {
    if (!_vowels.contains(last)) return const [];
    final cand = '${cyrillic}й';
    return MongolianLexiconStore.hasAnyAttested(cand) ? [cand] : const [];
  }
  if (!isCyrillicVowel(head)) return const [];
  if (last == 'ь' || _vowels.contains(last)) return const [];
  final proposals = <String>[
    '${cyrillic}ь',
    for (final v in _absorbedFinalVowels) '$cyrillic$v',
  ];
  return [
    for (final p in proposals)
      if (MongolianLexiconStore.hasAnyAttested(p)) p,
  ];
}

bool _takesUnstableN(LexiconEntry entry) =>
    entry.hiddenN ?? endsInHudumVowel(entry.classical);

List<StemMatch> resolveStem(String cyrillic, [SuffixEntry? innermost]) {
  final curated = MongolianLexiconStore.lookupLexicon(cyrillic);
  if (curated != null && curated.isNotEmpty) {
    return [
      for (final e in curated)
        StemMatch(
          classical: e.classical,
          prior: e.freq,
          provenance: Provenance.lexicon,
          hiddenN: _takesUnstableN(e),
        ),
    ];
  }

  final harvested = MongolianLexiconStore.lookupHarvested(cyrillic);
  if (harvested != null && harvested.isNotEmpty) {
    return [
      for (final e in harvested)
        StemMatch(
          classical: e.classical,
          prior: kHarvestedPrior,
          provenance: Provenance.harvested,
          hiddenN: _takesUnstableN(e),
        ),
    ];
  }

  List<StemMatch> lookupAttested(String form) {
    final cur = MongolianLexiconStore.lookupLexicon(form);
    if (cur != null && cur.isNotEmpty) {
      return [
        for (final e in cur)
          StemMatch(
            classical: e.classical,
            prior: e.freq * kRestoredDiscount,
            provenance: Provenance.lexicon,
            hiddenN: _takesUnstableN(e),
          ),
      ];
    }
    final har = MongolianLexiconStore.lookupHarvested(form);
    if (har != null && har.isNotEmpty) {
      return [
        for (final e in har)
          StemMatch(
            classical: e.classical,
            prior: kHarvestedPrior * kRestoredDiscount,
            provenance: Provenance.harvested,
            hiddenN: _takesUnstableN(e),
          ),
      ];
    }
    final toli = MongolianLexiconStore.lookupToli(form);
    if (toli == null || toli.isEmpty) return const [];
    return [
      for (final classical in toli)
        StemMatch(
          classical: classical,
          prior: kToliPrior * kRestoredDiscount,
          provenance: Provenance.toli,
          hiddenN: _takesUnstableN(
            LexiconEntry(cyrillic: form, classical: classical, freq: kToliPrior),
          ),
        ),
    ];
  }

  final restored = [
    for (final form in _restoreUnstableVowel(cyrillic)) ...lookupAttested(form),
  ];
  if (restored.isNotEmpty) return restored;

  final softened = [
    for (final form in _softSignStems(cyrillic, innermost))
      ...lookupAttested(form),
  ];

  final spelledOut = [
    for (final form in _unstableNStems(cyrillic))
      for (final m in lookupAttested(form))
        if (m.hiddenN) m.copyWith(classical: withUnstableN(m.classical)),
  ];

  final unlinked = [
    for (final form in _dropLinkingN(cyrillic)) ...lookupAttested(form),
  ];

  final behindTheN = [...spelledOut, ...unlinked];
  if (behindTheN.isNotEmpty) return [...softened, ...behindTheN];

  final unlinkedG = [
    for (final form in _dropLinkingG(cyrillic, innermost))
      ...lookupAttested(form),
  ];
  if (unlinkedG.isNotEmpty) return [...softened, ...unlinkedG];

  final toli = MongolianLexiconStore.lookupToli(cyrillic);
  if (toli != null && toli.isNotEmpty) {
    return [
      ...softened,
      for (final classical in toli)
        StemMatch(
          classical: classical,
          prior: kToliPrior,
          provenance: Provenance.toli,
          hiddenN: _takesUnstableN(
            LexiconEntry(
              cyrillic: cyrillic,
              classical: classical,
              freq: kToliPrior,
            ),
          ),
        ),
    ];
  }

  final guess = guessStem(cyrillic);
  if (guess.isEmpty || !isRomanizable(guess)) return softened;
  return [
    ...softened,
    StemMatch(
      classical: guess,
      prior: kGuessPrior,
      provenance: Provenance.guess,
    ),
  ];
}
