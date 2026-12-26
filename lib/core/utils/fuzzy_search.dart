import 'dart:math' as math;

/// Smart, typo-tolerant, order-independent, accent/diacritic-folding search engine
/// for Lns .dev Store (handles EN, FR, and AR).
class FuzzySearch {
  const FuzzySearch._();

  static String normalize(String input) {
    var s = input.toLowerCase().trim();
    // Fold French/Latin accents
    const accents = {
      'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
      'ç': 'c',
      'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
      'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
      'ñ': 'n',
      'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
      'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
      'ý': 'y', 'ÿ': 'y',
    };
    accents.forEach((k, v) => s = s.replaceAll(k, v));
    // Fold Arabic diacritics & alef variants
    s = s
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
    // Remove punctuation separators (so `e.lib`, `e-lib`, `elib` match smoothly)
    s = s.replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Standard Levenshtein edit distance for fuzzy typo tolerance.
  static int editDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final prev = List<int>.generate(b.length + 1, (i) => i);
    final curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      for (var j = 0; j <= b.length; j++) {
        prev[j] = curr[j];
      }
    }
    return prev[b.length];
  }

  /// Returns a positive relevance score if [query] matches the item fields, or `0` if no match.
  static int score({
    required String query,
    required String name,
    required String category,
    required String description,
  }) {
    final normQ = normalize(query);
    if (normQ.isEmpty) return 1;

    final compactQ = normQ.replaceAll(' ', '');
    final normName = normalize(name);
    final compactName = normName.replaceAll(' ', '');
    final normCat = normalize(category);
    final normDesc = normalize(description);

    var total = 0;

    // 1. Strong direct / dot-stripped name match (`elib` -> `E.LIB`, `gym` -> `GYMY`)
    if (compactName == compactQ) return 1000;
    if (compactName.startsWith(compactQ)) total += 320;
    if (compactName.contains(compactQ)) total += 220;
    if (normName.contains(normQ)) total += 180;
    if (normCat.contains(normQ)) total += 90;
    if (normDesc.contains(normQ)) total += 50;

    // 2. Order-independent token + fuzzy edit-distance match
    final qTokens = normQ.split(' ').where((t) => t.isNotEmpty).toList();
    final targetWords = <String>{
      ...normName.split(' '),
      compactName,
      ...normCat.split(' '),
      ...normDesc.split(' '),
    }.where((w) => w.isNotEmpty).toList();

    var matchedTokens = 0;
    for (final qt in qTokens) {
      var bestTokenScore = 0;
      for (final tw in targetWords) {
        if (tw == qt) {
          bestTokenScore = math.max(bestTokenScore, 140);
        } else if (tw.startsWith(qt) || (qt.length >= 3 && qt.startsWith(tw))) {
          bestTokenScore = math.max(bestTokenScore, 100);
        } else if (tw.contains(qt) && qt.length >= 2) {
          bestTokenScore = math.max(bestTokenScore, 75);
        } else {
          // Typo tolerance scaled by word length
          final maxDist = qt.length <= 3 ? 1 : (qt.length <= 6 ? 2 : 3);
          if ((tw.length - qt.length).abs() <= maxDist) {
            final d = editDistance(qt, tw);
            if (d <= maxDist) {
              bestTokenScore = math.max(bestTokenScore, 65 - d * 15);
            }
          }
        }
      }
      if (bestTokenScore > 0) {
        matchedTokens++;
        total += bestTokenScore;
      }
    }

    // Require either direct compact match OR all query tokens matched fuzzily
    if (matchedTokens < qTokens.length && !compactName.contains(compactQ)) {
      return 0;
    }
    return total;
  }
}
