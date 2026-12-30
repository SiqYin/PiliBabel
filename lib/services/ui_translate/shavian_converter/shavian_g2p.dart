/// Pure Dart port of `shavian-transliteratar/web/g2p.js` (v0.2.0).
library;

import 'package:PiliPlus/services/ui_translate/shavian_converter/shavian_phonetics.dart';

class _LtsRule {
  const _LtsRule({
    required this.left,
    required this.text,
    required this.right,
    required this.phones,
  });

  final RegExp? left;
  final String text;
  final RegExp? right;
  final List<String> phones;
}

class ShavianG2p {
  ShavianG2p({
    required List<dynamic> rawRules,
    required String Function(String) foldWord,
    required bool Function(String) isVowel,
  }) : _foldWord = foldWord,
       _isVowel = isVowel {
    for (final entry in rawRules) {
      final r = entry as List<dynamic>;
      final l = r[0] as String;
      final t = r[1] as String;
      final ri = r[2] as String;
      final ps = (r[3] as List<dynamic>).cast<String>();
      _rules.add(
        _LtsRule(
          left: l.isNotEmpty ? RegExp('(?:$l)\$') : null,
          text: t,
          right: ri.isNotEmpty ? RegExp('^(?:$ri)') : null,
          phones: ps,
        ),
      );
    }
  }

  final String Function(String) _foldWord;
  final bool Function(String) _isVowel;
  final List<_LtsRule> _rules = <_LtsRule>[];

  static const Map<String, String> _kConsDefault = <String, String>{
    'b': 'B', 'c': 'K', 'd': 'D', 'f': 'F', 'g': 'G', 'h': 'HH', 'j': 'JH',
    'k': 'K', 'l': 'L', 'm': 'M', 'n': 'N', 'p': 'P', 'q': 'K', 'r': 'R',
    's': 'S', 't': 'T', 'v': 'V', 'w': 'W', 'y': 'Y', 'z': 'Z',
  };

  static final RegExp _kFinalStress = RegExp(
    r'(?:ee|eer|ese|ette|esque|ique|oon|ade|ier|aire|eur)$',
  );
  static final RegExp _kPenult = RegExp(
    r'(?:ic|ics|ion|ions|ious|ial|ian|ia|ium|eo|eum)$',
  );
  static final RegExp _kAntepenult = RegExp(
    r'(?:ity|ety|ical|ify|ology|omy|ony|ular)$',
  );
  static final RegExp _kNamePenult = RegExp(
    r'(?:ella|ello|etta|etto|ina|ino|ita|ito|illa|illo|essa|esse|elle|anne|enne|ova|ev)$',
  );
  static const Set<String> _kPrefixCv = <String>{
    'ab', 'abs', 'ac', 'ad', 'af', 'ag', 'al', 'an', 'ap', 'ar', 'as', 'at',
    'be', 'de', 're', 'con', 'com', 'pre', 'pro', 'per', 'sur', 'sub', 'for',
    'fore', 'with', 'up',
  };
  static const Set<String> _kPrefixAny = <String>{
    'ab', 'abs', 'ac', 'ad', 'af', 'ag', 'al', 'an', 'ap', 'ar', 'as', 'at',
    'ex', 'en', 'em', 'in', 'im', 'un', 'dis', 'mis', 'ob', 'oc', 'of', 'op',
    'trans', 'inter', 'under', 'over', 'out',
  };
  static final RegExp _kCvRest = RegExp(r'^[bcdfghjklmnpqrstvwxz][aeiouy]');
  static final RegExp _kVRest = RegExp(r'^[aeiouy]');
  static final RegExp _kIze = RegExp(r'(?:ize|ise|ify)$');
  static final RegExp _kNonAlpha = RegExp(r"[^a-z']");
  static final RegExp _kPhoneRe = RegExp(r'^([A-Z]+)([012])?$');

  List<ShavianPhone> _applyStress(List<ShavianPhone> phones, String word) {
    final vidx = <int>[];
    for (var i = 0; i < phones.length; i++) {
      if (_isVowel(phones[i].p)) vidx.add(i);
    }
    final nv = vidx.length;
    if (nv == 0) return phones;

    var primary = 0;
    if (nv == 1) {
      primary = 0;
    } else if (_kFinalStress.hasMatch(word)) {
      primary = nv - 1;
    } else if (_kNamePenult.hasMatch(word)) {
      primary = nv - 2;
    } else if (_kAntepenult.hasMatch(word) && nv >= 3) {
      primary = nv - 3;
    } else if (_kPenult.hasMatch(word) && nv >= 2) {
      primary = nv - 2;
    } else if (nv >= 2) {
      var prefixOk = false;
      final maxCut = word.length - 3 < 5 ? word.length - 3 : 5;
      for (var cut = maxCut; cut >= 2; cut--) {
        final pre = word.substring(0, cut);
        final rest = word.substring(cut);
        if (_kPrefixCv.contains(pre) && _kCvRest.hasMatch(rest)) {
          prefixOk = true;
          break;
        }
        if (cut <= 4 && _kPrefixAny.contains(pre) && _kVRest.hasMatch(rest)) {
          prefixOk = true;
          break;
        }
      }
      if (prefixOk) primary = 1;
    }

    var secondary = -1;
    if (primary > 0 && nv >= 3) secondary = 0;
    if (_kIze.hasMatch(word) && nv >= 2 && primary != nv - 1) {
      secondary = nv - 1;
    }

    final out = List<ShavianPhone>.from(phones);
    for (var v = 0; v < nv; v++) {
      final idx = vidx[v];
      final st = v == primary ? 1 : (v == secondary ? 2 : 0);
      var p = out[idx].p;
      if (st == 0 &&
          (p == 'AE' || p == 'EH' || p == 'AA' || p == 'AO' || p == 'UH')) {
        p = 'AH';
      }
      out[idx] = ShavianPhone(p, st);
    }
    return out;
  }

  List<ShavianPhone>? lts(String word) {
    final w = _foldWord(word).replaceAll(_kNonAlpha, '');
    if (w.isEmpty) return null;
    final phones = <ShavianPhone>[];
    var i = 0;
    var guard = 0;
    while (i < w.length && guard++ < 400) {
      final left = w.substring(0, i);
      final right = w.substring(i);
      _LtsRule? best;
      for (final rule in _rules) {
        if (best != null && rule.text.length <= best.text.length) continue;
        if (!right.startsWith(rule.text)) continue;
        if (rule.left != null && !rule.left!.hasMatch(left)) continue;
        if (rule.right != null &&
            !rule.right!.hasMatch(right.substring(rule.text.length))) {
          continue;
        }
        best = rule;
      }
      if (best != null) {
        for (final ps in best.phones) {
          final m = _kPhoneRe.firstMatch(ps);
          if (m != null) {
            phones.add(
              ShavianPhone(
                m.group(1)!,
                m.group(2) != null ? int.parse(m.group(2)!) : 0,
              ),
            );
          }
        }
        i += best.text.length;
      } else {
        final ch = w[i];
        if (ch == "'") {
          i += 1;
          continue;
        }
        final cons = _kConsDefault[ch];
        if (cons != null) {
          phones.add(ShavianPhone(cons));
        } else if ('aeiou'.contains(ch)) {
          phones.add(const ShavianPhone('AH'));
        }
        i += 1;
      }
    }
    if (phones.isEmpty) return null;
    return _applyStress(phones, w);
  }
}
