import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/store/domain/store_app.dart';

class GithubStoreService {
  const GithubStoreService();

  Map<String, String> get _headers => const {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'LounesStore-App/1.0',
      };

  /// Fetches ALL published releases (with APK assets & real download counts) for `owner/repo`.
  Future<List<StoreRelease>> fetchReleases(String owner, String repo) async {
    final uri = Uri.https(
      'api.github.com',
      '/repos/$owner/$repo/releases',
      {'per_page': '15'},
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode == 404) {
      throw Exception('Repo not found or private ($owner/$repo)');
    }
    if (res.statusCode == 403) {
      throw Exception('GitHub API rate limit — try again in a minute');
    }
    if (res.statusCode != 200) {
      throw Exception('GitHub HTTP ${res.statusCode}');
    }

    final list = jsonDecode(res.body) as List<dynamic>;
    final out = <StoreRelease>[];
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) continue;
      if (raw['draft'] == true) continue;
      final assets = (raw['assets'] as List?) ?? const [];
      Map<String, dynamic>? apkAsset;
      var totalDl = 0;
      for (final a in assets) {
        if (a is! Map<String, dynamic>) continue;
        final n = (a['name'] ?? '').toString();
        totalDl += (a['download_count'] as num?)?.toInt() ?? 0;
        if (apkAsset == null && n.toLowerCase().endsWith('.apk')) {
          apkAsset = a;
        }
      }
      out.add(
        StoreRelease(
          tagName: (raw['tag_name'] ?? 'v1.0.0').toString(),
          name: (raw['name'] ?? raw['tag_name'] ?? '').toString(),
          notes: (raw['body'] ?? '').toString().trim(),
          publishedAt:
              DateTime.tryParse((raw['published_at'] ?? '').toString()),
          htmlUrl: (raw['html_url'] ?? '').toString(),
          apkUrl: apkAsset?['browser_download_url']?.toString(),
          apkName: apkAsset?['name']?.toString(),
          apkSize: (apkAsset?['size'] as num?)?.toInt() ?? 0,
          downloadCount: totalDl,
        ),
      );
    }
    return out;
  }

  /// Auto-discovers public repos under [username] that publish `.apk` GitHub Releases.
  Future<List<StoreAppEntry>> scanUserApkRepos(String username) async {
    final uri = Uri.https(
      'api.github.com',
      '/users/$username/repos',
      {'per_page': '100', 'sort': 'updated'},
    );
    final res = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Scan failed: HTTP ${res.statusCode}');
    }
    final repos = jsonDecode(res.body) as List<dynamic>;
    final discovered = <StoreAppEntry>[];

    // Check up to 25 most recently updated repos to stay well within anonymous API quota
    for (final raw in repos.take(25)) {
      if (raw is! Map<String, dynamic>) continue;
      if (raw['fork'] == true || raw['archived'] == true) continue;
      final repoName = (raw['name'] ?? '').toString();
      if (repoName.isEmpty) continue;
      try {
        final releases = await fetchReleases(username, repoName);
        if (releases.any((r) => r.hasApk)) {
          final pretty = repoName
              .replaceAll(RegExp(r'[-_]?releases?$', caseSensitive: false), '')
              .replaceAll(RegExp(r'[-_]'), ' ')
              .trim();
          discovered.add(
            StoreAppEntry(
              id: '$username/$repoName',
              name: pretty.isEmpty ? repoName : pretty.toUpperCase(),
              owner: username,
              repo: repoName,
              packageName: '',
              category: repoName.toLowerCase().contains('gym')
                  ? 'FITNESS'
                  : 'APPS',
              description: (raw['description'] ?? 'Android APK release from GitHub')
                  .toString(),
              releases: releases,
            ),
          );
        }
      } catch (_) {}
    }
    return discovered;
  }

  /// Loads an optional remote `apps.json` registry so all phones sync automatically.
  Future<List<StoreAppEntry>> fetchRemoteRegistry(String registryUrl) async {
    final uri = Uri.parse(registryUrl.trim());
    final res = await http.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) {
      throw Exception('Registry HTTP ${res.statusCode}');
    }
    final decoded = jsonDecode(res.body);
    final rawList = decoded is Map<String, dynamic>
        ? (decoded['apps'] as List? ?? const [])
        : (decoded is List ? decoded : const []);
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(StoreAppEntry.fromConfigJson)
        .where((a) => a.owner.isNotEmpty && a.repo.isNotEmpty)
        .toList(growable: false);
  }
}
