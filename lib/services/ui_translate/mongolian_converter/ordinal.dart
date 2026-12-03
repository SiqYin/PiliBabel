// Ordinal endings (-дугаар², -дахь²) and chachlag fusion.
// Ported from @gege-mn/gege-converter src/ordinal.ts (MIT).

import 'romanize.dart';
import 'stem.dart';
import 'types.dart';

const Set<String> _numerals = <String>{
  'нэг', 'хоёр', 'гурав', 'дөрөв', 'тав', 'зургаа', 'долоо', 'найм', 'ес',
  'арав', 'хорь', 'гуч', 'дөч', 'тавь', 'жар', 'дал', 'ная', 'ер', 'зуу',
  'мянга', 'сая', 'хэд',
};

const List<(String, String)> _ordinalEndings = <(String, String)>[
  ('дугаар', 'duγar'),
  ('дүгээр', 'düger'),
  ('дахь', 'daqi'),
  ('дэх', 'deqi'),
];

final RegExp kChachlagRegExp = RegExp(r'-([ae])$');

String fuseChachlag(String classical) =>
    classical.replaceFirstMapped(kChachlagRegExp, (m) => m.group(1)!);

String _unfused(String numeral, String host) {
  final hostScript = tryToMongolianScript(host);
  for (final m in resolveStem(numeral)) {
    if (m.provenance == Provenance.toli || m.provenance == Provenance.guess) {
      continue;
    }
    if (!kChachlagRegExp.hasMatch(m.classical)) continue;
    if (tryToMongolianScript(fuseChachlag(m.classical)) == hostScript) {
      return m.classical;
    }
  }
  return host;
}

String styleOrdinal(
  String cyrillic,
  String classical,
  StylisticSuffixes style,
) {
  for (final (ending, endingClassical) in _ordinalEndings) {
    if (!cyrillic.endsWith(ending)) continue;
    final numeral = cyrillic.substring(0, cyrillic.length - ending.length);
    if (!_numerals.contains(numeral)) continue;
    if (classical.length <= endingClassical.length) continue;

    final tail = classical.substring(classical.length - endingClassical.length);
    if (tryToMongolianScript(tail) != tryToMongolianScript(endingClassical)) {
      continue;
    }
    var host = classical.substring(0, classical.length - endingClassical.length);
    if (host.endsWith('-')) host = host.substring(0, host.length - 1);
    if (host.isEmpty) continue;

    return style == StylisticSuffixes.joined
        ? '${_unfused(numeral, host)}-$tail'
        : '${fuseChachlag(host)}$tail';
  }
  return classical;
}
