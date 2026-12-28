import '../../../core/utils/version_compare.dart';

class StoreRelease {
  const StoreRelease({
    required this.tagName,
    required this.name,
    required this.notes,
    required this.publishedAt,
    required this.htmlUrl,
    this.apkUrl,
    this.apkName,
    this.apkSize = 0,
    this.downloadCount = 0,
  });

  final String tagName;
  final String name;
  final String notes;
  final DateTime? publishedAt;
  final String htmlUrl;
  final String? apkUrl;
  final String? apkName;
  final int apkSize;
  final int downloadCount;

  bool get hasApk => apkUrl != null && apkUrl!.isNotEmpty;
}

class StoreAppEntry {
  const StoreAppEntry({
    required this.id,
    required this.name,
    required this.owner,
    required this.repo,
    required this.packageName,
    required this.category,
    required this.description,
    this.localIconAsset,
    this.localBannerAsset,
    this.remoteIconUrl,
    this.webUrl,
    this.accentHex = '#01875F',
    this.installedVersion,
    this.isLatestApkDownloaded = false,
    this.releases = const [],
    this.isChecking = false,
    this.errorMessage,
  });

  final String id;
  final String name;
  final String owner;
  final String repo;
  final String packageName;
  final String category;
  final String description;
  final String? localIconAsset;
  final String? localBannerAsset;
  final String? remoteIconUrl;
  final String? webUrl;
  final String accentHex;
  final String? installedVersion;
  final bool isLatestApkDownloaded;
  final List<StoreRelease> releases;
  final bool isChecking;
  final String? errorMessage;

  String get repoSlug => '$owner/$repo';

  StoreRelease? get latestRelease {
    for (final r in releases) {
      if (r.hasApk) return r;
    }
    return releases.isNotEmpty ? releases.first : null;
  }

  bool get isInstalled =>
      installedVersion != null && installedVersion!.trim().isNotEmpty;

  bool get hasUpdate {
    final latest = latestRelease;
    if (latest == null || !isInstalled) return false;
    return VersionCompare.isNewer(latest.tagName, installedVersion!);
  }

  int get totalDownloads =>
      releases.fold<int>(0, (sum, r) => sum + r.downloadCount);

  StoreAppEntry copyWith({
    String? name,
    String? packageName,
    String? category,
    String? description,
    String? localIconAsset,
    String? localBannerAsset,
    String? remoteIconUrl,
    String? webUrl,
    String? accentHex,
    String? installedVersion,
    bool clearInstalled = false,
    bool? isLatestApkDownloaded,
    List<StoreRelease>? releases,
    bool? isChecking,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StoreAppEntry(
      id: id,
      name: name ?? this.name,
      owner: owner,
      repo: repo,
      packageName: packageName ?? this.packageName,
      category: category ?? this.category,
      description: description ?? this.description,
      localIconAsset: localIconAsset ?? this.localIconAsset,
      localBannerAsset: localBannerAsset ?? this.localBannerAsset,
      remoteIconUrl: remoteIconUrl ?? this.remoteIconUrl,
      webUrl: webUrl ?? this.webUrl,
      accentHex: accentHex ?? this.accentHex,
      installedVersion:
          clearInstalled ? null : (installedVersion ?? this.installedVersion),
      isLatestApkDownloaded:
          isLatestApkDownloaded ?? this.isLatestApkDownloaded,
      releases: releases ?? this.releases,
      isChecking: isChecking ?? this.isChecking,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  Map<String, dynamic> toConfigJson() => {
        'id': id,
        'name': name,
        'owner': owner,
        'repo': repo,
        'packageName': packageName,
        'category': category,
        'description': description,
        if (localIconAsset != null) 'localIconAsset': localIconAsset,
        if (localBannerAsset != null) 'localBannerAsset': localBannerAsset,
        if (remoteIconUrl != null) 'remoteIconUrl': remoteIconUrl,
        if (webUrl != null) 'webUrl': webUrl,
        'accentHex': accentHex,
      };

  factory StoreAppEntry.fromConfigJson(Map<String, dynamic> json) {
    final owner = (json['owner'] ?? '').toString().trim();
    final repo = (json['repo'] ?? '').toString().trim();
    return StoreAppEntry(
      id: (json['id'] ?? '$owner/$repo').toString(),
      name: (json['name'] ?? repo).toString(),
      owner: owner,
      repo: repo,
      packageName: (json['packageName'] ?? '').toString(),
      category: (json['category'] ?? 'APPS').toString().toUpperCase(),
      description: (json['description'] ?? '').toString(),
      localIconAsset: json['localIconAsset']?.toString(),
      localBannerAsset: json['localBannerAsset']?.toString(),
      remoteIconUrl: json['remoteIconUrl']?.toString(),
      webUrl: json['webUrl']?.toString(),
      accentHex: (json['accentHex'] ?? '#2553F5').toString(),
    );
  }
}

class DownloadTaskState {
  const DownloadTaskState({
    required this.progress,
    required this.downloadedBytes,
    required this.totalBytes,
    required this.status,
  });

  final double progress;
  final int downloadedBytes;
  final int totalBytes;
  final String status; // downloading | ready | error
}
