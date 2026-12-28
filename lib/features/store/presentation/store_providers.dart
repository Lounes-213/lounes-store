import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/l10n/store_strings.dart';
import '../../../core/services/android_installer_service.dart';
import '../../../core/services/github_store_service.dart';
import '../domain/store_app.dart';

final storePrefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('Override storePrefsProvider in main.dart'),
);

final installerServiceProvider =
    Provider<AndroidInstallerService>((_) => const AndroidInstallerService());

final githubStoreServiceProvider =
    Provider<GithubStoreService>((_) => const GithubStoreService());

const _kDarkKey = 'ls_dark_mode';
const _kLangKey = 'ls_lang';
const _kOwnerKey = 'ls_github_owner';
const _kRegistryKey = 'ls_registry_url';
const _kAppsKey = 'ls_tracked_apps_v1';

final List<StoreAppEntry> kSeedApps = [
  const StoreAppEntry(
    id: 'Lounes-213/gymy-releases',
    name: 'GYMY',
    owner: 'Lounes-213',
    repo: 'gymy-releases',
    packageName: 'com.gymy.app.gymy',
    category: 'FITNESS',
    description:
        'Multilingual fitness studio with 1,250+ illustrated & real-photo exercises, 8 seasonal themes, custom workout plans, and lightweight .gym sharing.',
    localIconAsset: 'assets/images/gymy_icon.jpg',
    localBannerAsset: 'assets/images/gymy_banner.jpg',
    accentHex: '#2553F5',
  ),
  const StoreAppEntry(
    id: 'Lounes-213/elib-releases',
    name: 'E.LIB',
    owner: 'Lounes-213',
    repo: 'elib-releases',
    packageName: 'com.aistudio.libris.qxvkmb',
    category: 'BOOKS',
    description:
        'Open-world offline digital library with global public-domain book search, offline reading, 4 languages (AR/FR/EN/ES), dark mode, and reading reminders.',
    localIconAsset: 'assets/images/elib_icon.jpg',
    localBannerAsset: 'assets/images/elib_banner.jpg',
    accentHex: '#1D4ED8',
  ),
  const StoreAppEntry(
    id: 'Lounes-213/qr2027',
    name: 'QR Studio',
    owner: 'Lounes-213',
    repo: 'qr2027',
    packageName: 'com.qr.studio.qr_app',
    category: 'APPS',
    description:
        'Free, 100% offline Neo-Brutalist QR Code Generator & Touch Canvas Studio. 14 dot shapes (incl. Star & Heart), 8 frames, 12 studio background images, 15 offline fonts (incl. Arabic), EN/AR/FR, dark mode, and PNG/SVG/PDF/JPG export.',
    localIconAsset: 'assets/images/qr_studio_icon.png',
    localBannerAsset: 'assets/images/qr_studio_banner.png',
    webUrl: 'https://qr2027.vercel.app',
    accentHex: '#FFE135',
  ),
];

class StoreSettingsState {
  const StoreSettingsState({
    required this.darkMode,
    required this.language,
    required this.githubOwner,
    required this.registryUrl,
  });

  final bool darkMode;
  final StoreLang language;
  final String githubOwner;
  final String registryUrl;

  StoreSettingsState copyWith({
    bool? darkMode,
    StoreLang? language,
    String? githubOwner,
    String? registryUrl,
  }) =>
      StoreSettingsState(
        darkMode: darkMode ?? this.darkMode,
        language: language ?? this.language,
        githubOwner: githubOwner ?? this.githubOwner,
        registryUrl: registryUrl ?? this.registryUrl,
      );
}

class StoreSettingsNotifier extends Notifier<StoreSettingsState> {
  @override
  StoreSettingsState build() {
    final p = ref.watch(storePrefsProvider);
    return StoreSettingsState(
      darkMode: p.getBool(_kDarkKey) ?? false,
      language: StoreLang.fromCode(p.getString(_kLangKey)),
      githubOwner: p.getString(_kOwnerKey) ?? 'Lounes-213',
      registryUrl: p.getString(_kRegistryKey) ?? '',
    );
  }

  Future<void> setDarkMode(bool v) async {
    if (state.darkMode == v) return;
    HapticFeedback.lightImpact();
    state = state.copyWith(darkMode: v);
    await ref.read(storePrefsProvider).setBool(_kDarkKey, v);
  }

  Future<void> setLanguage(StoreLang lang) async {
    if (state.language == lang) return;
    HapticFeedback.lightImpact();
    state = state.copyWith(language: lang);
    await ref.read(storePrefsProvider).setString(_kLangKey, lang.code);
  }

  Future<void> setGithubOwner(String owner) async {
    final trimmed = owner.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(githubOwner: trimmed);
    await ref.read(storePrefsProvider).setString(_kOwnerKey, trimmed);
  }

  Future<void> setRegistryUrl(String url) async {
    final trimmed = url.trim();
    state = state.copyWith(registryUrl: trimmed);
    await ref.read(storePrefsProvider).setString(_kRegistryKey, trimmed);
  }
}

final storeSettingsProvider =
    NotifierProvider<StoreSettingsNotifier, StoreSettingsState>(
  StoreSettingsNotifier.new,
);

final storeStringsProvider = Provider<StoreStrings>(
  (ref) => StoreStrings.of(ref.watch(storeSettingsProvider).language),
);

class StoreAppsNotifier extends Notifier<List<StoreAppEntry>> {
  @override
  List<StoreAppEntry> build() {
    final prefs = ref.watch(storePrefsProvider);
    final raw = prefs.getString(_kAppsKey);
    List<StoreAppEntry> initial = [...kSeedApps];
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final parsed = decoded
            .whereType<Map<String, dynamic>>()
            .map(StoreAppEntry.fromConfigJson)
            .toList();
        if (parsed.isNotEmpty) {
          initial = parsed;
          // Ensure newly added seed apps (e.g. E.LIB) always appear seamlessly
          for (final seed in kSeedApps) {
            if (!initial.any((a) => a.id.toLowerCase() == seed.id.toLowerCase())) {
              initial.add(seed);
            } else {
              final i = initial.indexWhere((a) => a.id.toLowerCase() == seed.id.toLowerCase());
              if (initial[i].localBannerAsset == null && seed.localBannerAsset != null) {
                initial[i] = initial[i].copyWith(localBannerAsset: seed.localBannerAsset);
              }
              if (initial[i].webUrl == null && seed.webUrl != null) {
                initial[i] = initial[i].copyWith(webUrl: seed.webUrl);
              }
            }
          }
        }
      } catch (_) {}
    }
    Future.microtask(refreshAll);
    return initial;
  }

  Future<void> _saveConfigs(List<StoreAppEntry> apps) async {
    await ref.read(storePrefsProvider).setString(
          _kAppsKey,
          jsonEncode(apps.map((a) => a.toConfigJson()).toList()),
        );
  }

  Future<void> refreshAll() async {
    final installer = ref.read(installerServiceProvider);
    final gh = ref.read(githubStoreServiceProvider);

    // 1. Mark checking
    state = state
        .map((a) => a.copyWith(isChecking: true, clearError: true))
        .toList(growable: false);

    // 2. Query real installed Android package versions in one batch
    final pkgs = state
        .map((a) => a.packageName)
        .where((p) => p.trim().isNotEmpty)
        .toList(growable: false);
    final installedMap = await installer.getInstalledVersionsBatch(pkgs);

    // 3. Fetch live GitHub Releases in parallel
    final updated = await Future.wait(
      state.map((app) async {
        final instVer =
            app.packageName.isNotEmpty ? installedMap[app.packageName] : null;
        try {
          final releases = await gh.fetchReleases(app.owner, app.repo);
          final latestApk = releases
              .where((r) => r.hasApk)
              .map((r) => r.apkName ?? '${app.name}-${r.tagName}.apk')
              .firstOrNull;
          final cached = latestApk != null
              ? await installer.isApkDownloaded(latestApk)
              : false;
          return app.copyWith(
            installedVersion: instVer,
            clearInstalled: instVer == null,
            isLatestApkDownloaded: cached,
            releases: releases,
            isChecking: false,
            clearError: true,
          );
        } catch (e) {
          return app.copyWith(
            installedVersion: instVer,
            clearInstalled: instVer == null,
            isChecking: false,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          );
        }
      }),
    );
    state = updated;
  }

  Future<void> markApkDownloaded(String appId, bool downloaded) async {
    state = state
        .map((a) => a.id == appId
            ? a.copyWith(isLatestApkDownloaded: downloaded)
            : a)
        .toList(growable: false);
  }

  Future<void> refreshInstalledVersionsOnly() async {
    final installer = ref.read(installerServiceProvider);
    final pkgs = state
        .map((a) => a.packageName)
        .where((p) => p.trim().isNotEmpty)
        .toList(growable: false);
    final installedMap = await installer.getInstalledVersionsBatch(pkgs);
    final next = <StoreAppEntry>[];
    for (final app in state) {
      final instVer =
          app.packageName.isNotEmpty ? installedMap[app.packageName] : null;
      final latestApk = app.latestRelease?.hasApk == true
          ? (app.latestRelease!.apkName ??
              '${app.name}-${app.latestRelease!.tagName}.apk')
          : null;
      final cached = latestApk != null
          ? await installer.isApkDownloaded(latestApk)
          : false;
      next.add(
        app.copyWith(
          installedVersion: instVer,
          clearInstalled: instVer == null,
          isLatestApkDownloaded: cached,
        ),
      );
    }
    state = next;
  }

  Future<void> addApp({
    required String ownerRepo,
    String? name,
    String? packageName,
    String category = 'APPS',
    String description = '',
  }) async {
    final parts = ownerRepo
        .trim()
        .replaceFirst(RegExp(r'^https?://github\.com/'), '')
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length < 2) {
      throw Exception('Use format: owner/repo');
    }
    final owner = parts[0];
    final repo = parts[1];
    final id = '$owner/$repo';
    if (state.any((a) => a.id.toLowerCase() == id.toLowerCase())) {
      throw Exception('App already in store');
    }
    final entry = StoreAppEntry(
      id: id,
      name: (name?.trim().isNotEmpty ?? false)
          ? name!.trim()
          : repo.replaceAll('-', ' ').toUpperCase(),
      owner: owner,
      repo: repo,
      packageName: packageName?.trim() ?? '',
      category: category.toUpperCase(),
      description: description.trim().isEmpty
          ? 'Android app hosted on GitHub Releases ($id).'
          : description.trim(),
    );
    final next = [...state, entry];
    state = next;
    await _saveConfigs(next);
    await refreshAll();
  }

  Future<void> removeApp(String id) async {
    final next = state.where((a) => a.id != id).toList(growable: false);
    state = next;
    await _saveConfigs(next);
  }

  Future<int> autoScanOwner(String username) async {
    final gh = ref.read(githubStoreServiceProvider);
    final found = await gh.scanUserApkRepos(username);
    var added = 0;
    final next = [...state];
    for (final f in found) {
      if (!next.any((a) => a.id.toLowerCase() == f.id.toLowerCase())) {
        next.add(f);
        added++;
      }
    }
    if (added > 0) {
      state = next;
      await _saveConfigs(next);
      await refreshAll();
    }
    return added;
  }

  Future<int> syncRemoteRegistry(String url) async {
    final gh = ref.read(githubStoreServiceProvider);
    final remoteApps = await gh.fetchRemoteRegistry(url);
    var added = 0;
    final next = [...state];
    for (final ra in remoteApps) {
      final idx =
          next.indexWhere((a) => a.id.toLowerCase() == ra.id.toLowerCase());
      if (idx < 0) {
        next.add(ra);
        added++;
      } else {
        // Update metadata from remote registry while keeping live releases
        next[idx] = next[idx].copyWith(
          name: ra.name,
          packageName:
              ra.packageName.isNotEmpty ? ra.packageName : next[idx].packageName,
          category: ra.category,
          description: ra.description,
          remoteIconUrl: ra.remoteIconUrl,
          accentHex: ra.accentHex,
        );
      }
    }
    state = next;
    await _saveConfigs(next);
    await refreshAll();
    return added;
  }
}

final storeAppsProvider =
    NotifierProvider<StoreAppsNotifier, List<StoreAppEntry>>(
  StoreAppsNotifier.new,
);

class DownloadsNotifier extends Notifier<Map<String, DownloadTaskState>> {
  StreamSubscription<(String, DownloadTaskState)>? _sub;

  @override
  Map<String, DownloadTaskState> build() {
    final installer = ref.watch(installerServiceProvider);
    _sub?.cancel();
    _sub = installer.progressStream.listen((event) {
      final (appId, task) = event;
      state = {...state, appId: task};
      if (task.status == 'downloaded' || task.status == 'ready') {
        ref.read(storeAppsProvider.notifier).markApkDownloaded(appId, true);
      }
      if (task.status == 'downloaded' ||
          task.status == 'ready' ||
          task.status == 'error') {
        Future<void>.delayed(const Duration(milliseconds: 900), () {
          final next = {...state}..remove(appId);
          state = next;
        });
      }
    });
    ref.onDispose(() => _sub?.cancel());
    return const {};
  }
}

final downloadsProvider =
    NotifierProvider<DownloadsNotifier, Map<String, DownloadTaskState>>(
  DownloadsNotifier.new,
);
