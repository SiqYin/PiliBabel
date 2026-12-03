// Lazy-loaded compressed lexicon store for Cyrillic -> Traditional Mongolian.

import 'dart:async';
import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import 'types.dart';

class VerbStem {
  const VerbStem({
    required this.cyrillic,
    required this.classical,
    required this.provenance,
  });

  final String cyrillic;
  final String classical;
  final Provenance provenance;
}

class MongolianLexiconStore {
  static const String assetPath = 'assets/mongolian/cyrl_to_mong_lexicon.json.gz';
  static const int _minVerbStemLength = 2;
  static final RegExp _infinitiveRegExp = RegExp(r'(qu|qü|ku|kü)$');

  static bool _loaded = false;
  static Future<void>? _loading;

  static final Map<String, List<LexiconEntry>> _lexiconIndex = {};
  static final Map<String, List<LexiconEntry>> _harvestedIndex = {};
  static final Map<String, List<String>> _toliIndex = {};
  static final Map<String, VerbStem> _verbStems = {};

  static bool get isLoaded => _loaded;

  static List<LexiconEntry>? lookupLexicon(String key) => _lexiconIndex[key];
  static List<LexiconEntry>? lookupHarvested(String key) => _harvestedIndex[key];
  static List<String>? lookupToli(String key) => _toliIndex[key];
  static VerbStem? lookupVerbStem(String key) => _verbStems[key];

  static bool hasAnyAttested(String key) =>
      _lexiconIndex.containsKey(key) ||
      _harvestedIndex.containsKey(key) ||
      _toliIndex.containsKey(key);

  /// Lazily loads and decompresses the bundled lexicon asset once.
  static Future<void> ensureLoaded() {
    if (_loaded) return Future<void>.value();
    return _loading ??= _loadFromBundle().whenComplete(() {
      _loading = null;
    });
  }

  static Future<void> _loadFromBundle() async {
    try {
      final bd = await rootBundle.load(assetPath);
      final bytes = bd.buffer.asUint8List(bd.offsetInBytes, bd.lengthInBytes);
      loadFromGzipBytes(bytes);
    } catch (_) {
      // Safe fallback when called in environments without asset bundle:
      // rule-based guesser still produces pure Traditional Mongolian without throwing.
      _loaded = true;
    }
  }

  /// Decodes raw gzipped lexicon JSON bytes into memory (used by bundle loader & tests).
  static void loadFromGzipBytes(Uint8List gzipBytes) {
    final rawBytes = gzip.decode(gzipBytes);
    final decoded = jsonDecode(utf8.decode(rawBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid Mongolian lexicon payload');
    }

    _lexiconIndex.clear();
    _harvestedIndex.clear();
    _toliIndex.clear();
    _verbStems.clear();

    void registerVerbStem(
      String cyrillic,
      String classical,
      Provenance provenance,
    ) {
      if (!cyrillic.endsWith('х') || !_infinitiveRegExp.hasMatch(classical)) {
        return;
      }
      final stemCyrl = cyrillic.substring(0, cyrillic.length - 1);
      final stemClass = classical.replaceFirst(_infinitiveRegExp, '');
      if (stemCyrl.length < _minVerbStemLength ||
          stemClass.length < _minVerbStemLength) {
        return;
      }
      _verbStems[stemCyrl] = VerbStem(
        cyrillic: stemCyrl,
        classical: stemClass,
        provenance: provenance,
      );
    }

    final harvestedRaw = decoded['h'];
    if (harvestedRaw is Map<String, dynamic>) {
      for (final entry in harvestedRaw.entries) {
        final key = entry.key;
        final vals = entry.value;
        if (vals is! List) continue;
        final bucket = <LexiconEntry>[];
        for (final item in vals) {
          if (item is! String) continue;
          bucket.add(
            LexiconEntry(cyrillic: key, classical: item, freq: 0.5),
          );
          registerVerbStem(key, item, Provenance.harvested);
        }
        if (bucket.isNotEmpty) {
          _harvestedIndex[key] = bucket;
        }
      }
    }

    final curatedRaw = decoded['l'];
    if (curatedRaw is Map<String, dynamic>) {
      for (final entry in curatedRaw.entries) {
        final key = entry.key;
        final vals = entry.value;
        if (vals is! List) continue;
        final bucket = <LexiconEntry>[];
        for (final row in vals) {
          if (row is! List || row.isEmpty) continue;
          final classical = row[0];
          if (classical is! String) continue;
          final freq = row.length > 1 && row[1] is num
              ? (row[1] as num).toDouble()
              : 1.0;
          bool? hiddenN;
          if (row.length > 2 && row[2] != null) {
            hiddenN = row[2] == 1 || row[2] == true;
          }
          bucket.add(
            LexiconEntry(
              cyrillic: key,
              classical: classical,
              freq: freq,
              hiddenN: hiddenN,
            ),
          );
          registerVerbStem(key, classical, Provenance.lexicon);
        }
        if (bucket.isNotEmpty) {
          _lexiconIndex[key] = bucket;
        }
      }
    }

    final toliRaw = decoded['t'];
    if (toliRaw is Map<String, dynamic>) {
      for (final entry in toliRaw.entries) {
        final vals = entry.value;
        if (vals is! List) continue;
        final list = <String>[
          for (final v in vals)
            if (v is String) v,
        ];
        if (list.isNotEmpty) {
          _toliIndex[entry.key] = list;
        }
      }
    }

    _loaded = true;
  }
}
