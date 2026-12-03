// Recognises Khalkha verb endings (longest-first).

import 'types.dart';

const int _minBaseLength = 2;

const List<({VerbEndingKind kind, List<String> forms})> _verbEndingGroups = [
  (kind: VerbEndingKind.negative, forms: ['гүй']),
  (kind: VerbEndingKind.converbPerfective, forms: ['аад', 'ээд', 'оод', 'өөд']),
  (kind: VerbEndingKind.participlePast, forms: ['сан', 'сэн', 'сон', 'сөн']),
  (kind: VerbEndingKind.participleHabitual, forms: ['даг', 'дэг', 'дог', 'дөг']),
  (kind: VerbEndingKind.tensePast, forms: ['лаа', 'лээ', 'лоо', 'лөө']),
  (kind: VerbEndingKind.evidential, forms: ['жээ', 'чээ']),
  (kind: VerbEndingKind.converbConditional, forms: ['вал', 'вэл', 'вол', 'вөл']),
  (kind: VerbEndingKind.converbTerminative, forms: ['тал', 'тэл', 'тол', 'төл']),
  (kind: VerbEndingKind.tensePresent, forms: ['на', 'нэ', 'но', 'нө']),
  (kind: VerbEndingKind.agent, forms: ['гч']),
  (kind: VerbEndingKind.converbImperfective, forms: ['ж', 'ч']),
  (kind: VerbEndingKind.tensePast, forms: ['в']),
];

VerbEnding? detectVerbEnding(String word) {
  final w = word.toLowerCase();
  for (final group in _verbEndingGroups) {
    for (final ending in group.forms) {
      if (!w.endsWith(ending)) continue;
      if (w.length - ending.length < _minBaseLength) continue;
      return VerbEnding(kind: group.kind, ending: ending);
    }
  }
  return null;
}
