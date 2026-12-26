/// Semantic version comparison tailored for GitHub Release tags (`v1.2.3`, `1.2.3+4`, `v2.0`).
class VersionCompare {
  const VersionCompare._();

  static String normalize(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
    return cleaned.split('+').first.split('-').first.trim();
  }

  static List<int> _parts(String raw) {
    final norm = normalize(raw);
    if (norm.isEmpty) return const [0];
    return norm
        .split('.')
        .map((s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList(growable: false);
  }

  /// Returns `true` when [latest] is strictly newer than [installed].
  static bool isNewer(String latest, String installed) {
    final a = _parts(latest);
    final b = _parts(installed);
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av > bv;
    }
    return false;
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return '—';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) return '${mb.toStringAsFixed(1)} MB';
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  /// Formats download counts cleanly (`4`, `1.2K`, `3.4M`).
  static String formatCount(int count) {
    if (count < 0) return '0';
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }
}
