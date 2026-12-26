import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/store_strings.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/version_compare.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../domain/store_app.dart';
import 'app_detail_screen.dart';
import 'store_providers.dart';

class StoreHomeScreen extends ConsumerStatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  ConsumerState<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends ConsumerState<StoreHomeScreen> {
  int _tab = 0;
  String _query = '';
  String _category = 'ALL';
  bool _scanning = false;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final strings = ref.watch(storeStringsProvider);
    final apps = ref.watch(storeAppsProvider);
    final updatesCount = apps.where((a) => a.hasUpdate).length;
    final isWide = MediaQuery.sizeOf(context).width >= 860;

    final body = switch (_tab) {
      0 => _buildStoreTab(context, apps, p, strings, isWide: isWide),
      1 => _buildUpdatesTab(context, apps, p, strings, isWide: isWide),
      2 => _buildMyAppsTab(context, apps, p, strings, isWide: isWide),
      _ => _buildSettingsTab(context, p, strings),
    };

    if (isWide) {
      return Scaffold(
        backgroundColor: p.bg,
        body: Row(
          children: [
            // Desktop / Tablet Web Sidebar
            Container(
              width: 248,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(
                  right: BorderSide(color: p.border, width: 2.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: p.accent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.border, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: p.shadow,
                              offset: const Offset(2.5, 2.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'LOUNES\nSTORE',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(height: 1.05, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  NeoTag(
                    label: strings.liveBadge,
                    color: p.green,
                    textColor: p.greenInk,
                    fontSize: 9,
                  ),
                  const SizedBox(height: 22),
                  _SidebarNavTile(
                    icon: Icons.storefront_rounded,
                    label: strings.tabStore,
                    selected: _tab == 0,
                    onTap: () => _setTab(0),
                  ),
                  const SizedBox(height: 8),
                  _SidebarNavTile(
                    icon: Icons.system_update_rounded,
                    label: strings.tabUpdates,
                    selected: _tab == 1,
                    badgeCount: updatesCount,
                    onTap: () => _setTab(1),
                  ),
                  const SizedBox(height: 8),
                  _SidebarNavTile(
                    icon: Icons.apps_rounded,
                    label: strings.tabMyApps,
                    selected: _tab == 2,
                    onTap: () => _setTab(2),
                  ),
                  const SizedBox(height: 8),
                  _SidebarNavTile(
                    icon: Icons.tune_rounded,
                    label: strings.tabSettings,
                    selected: _tab == 3,
                    onTap: () => _setTab(3),
                  ),
                  const Spacer(),
                  NeoBtn(
                    label: 'STORE APK',
                    icon: Icons.android_rounded,
                    color: p.yellow,
                    textColor: p.yellowInk,
                    height: 42,
                    onTap: () => ref
                        .read(installerServiceProvider)
                        .openExternalUrl(
                          'https://github.com/Lounes-213/lounes-store/releases/latest',
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: body,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(child: body),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: NeoCard(
            padding: const EdgeInsets.all(5),
            radius: 12,
            shadowOffset: const Offset(3, 3),
            child: Row(
              children: [
                _NavTile(
                  icon: Icons.storefront_rounded,
                  label: strings.tabStore,
                  selected: _tab == 0,
                  onTap: () => _setTab(0),
                ),
                _NavTile(
                  icon: Icons.system_update_rounded,
                  label: strings.tabUpdates,
                  selected: _tab == 1,
                  badgeCount: updatesCount,
                  onTap: () => _setTab(1),
                ),
                _NavTile(
                  icon: Icons.apps_rounded,
                  label: strings.tabMyApps,
                  selected: _tab == 2,
                  onTap: () => _setTab(2),
                ),
                _NavTile(
                  icon: Icons.tune_rounded,
                  label: strings.tabSettings,
                  selected: _tab == 3,
                  onTap: () => _setTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setTab(int idx) {
    if (_tab == idx) return;
    HapticFeedback.lightImpact();
    setState(() => _tab = idx);
  }

  // ==================== TAB 0: STORE ====================
  Widget _buildStoreTab(
    BuildContext context,
    List<StoreAppEntry> apps,
    StorePalette p,
    StoreStrings strings, {
    bool isWide = false,
  }) {
    final categories = <String>{'ALL', ...apps.map((a) => a.category)}.toList();
    final q = _query.trim().toLowerCase();
    final filtered = apps.where((a) {
      if (_category != 'ALL' && a.category != _category) return false;
      if (q.isEmpty) return true;
      return a.name.toLowerCase().contains(q) ||
          a.repoSlug.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q);
    }).toList();
    final featured = apps.isNotEmpty ? apps.first : null;
    final downloads = ref.watch(downloadsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(storeAppsProvider.notifier).refreshAll(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.subtitle,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: p.inkMuted,
                          ),
                    ),
                    Text(
                      strings.appTitle,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ],
                ),
              ),
              NeoTag(
                label: strings.liveBadge,
                color: p.green,
                textColor: p.greenInk,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Featured Hero Card
          if (featured != null && q.isEmpty && _category == 'ALL') ...[
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AppDetailScreen(appId: featured.id),
                ),
              ),
              child: NeoCard(
                color: p.accent,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    AppIconBox(
                      name: featured.name,
                      localAsset: featured.localIconAsset,
                      remoteUrl: featured.remoteIconUrl,
                      accentHex: featured.accentHex,
                      size: 68,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NeoTag(
                            label: strings.featuredLabel,
                            color: p.yellow,
                            textColor: p.yellowInk,
                            fontSize: 8.5,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            featured.name,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: p.accentInk),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${featured.latestRelease?.tagName ?? 'LIVE'} · ${VersionCompare.formatBytes(featured.latestRelease?.apkSize ?? 0)}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: p.accentInk.withValues(alpha: 0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, color: p.accentInk),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Search box
          NeoCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            shadowOffset: const Offset(2.5, 2.5),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                icon: Icon(Icons.search_rounded, color: p.accent),
                hintText: strings.searchHint,
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Category chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = categories[i];
                final active = c == _category;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _category = c);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? p.yellow : p.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.border, width: 1.8),
                    ),
                    child: Text(
                      c,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: active ? p.yellowInk : p.ink,
                          ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          if (isWide)
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 900 ? 2 : 1;
                final gap = 14.0;
                final cardW = (c.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final app in filtered)
                      SizedBox(
                        width: cardW,
                        child: _AppRowCard(
                          app: app,
                          dl: downloads[app.id],
                          strings: strings,
                          onOpenDetail: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AppDetailScreen(appId: app.id),
                            ),
                          ),
                          onAction: () => triggerAppAction(
                            context: context,
                            ref: ref,
                            app: app,
                          ),
                        ),
                      ),
                  ],
                );
              },
            )
          else
            for (final app in filtered) ...[
              _AppRowCard(
                app: app,
                dl: downloads[app.id],
                strings: strings,
                onOpenDetail: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AppDetailScreen(appId: app.id),
                  ),
                ),
                onAction: () => triggerAppAction(
                  context: context,
                  ref: ref,
                  app: app,
                ),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  // ==================== TAB 1: UPDATES ====================
  Widget _buildUpdatesTab(
    BuildContext context,
    List<StoreAppEntry> apps,
    StorePalette p,
    StoreStrings strings, {
    bool isWide = false,
  }) {
    final outdated = apps.where((a) => a.hasUpdate).toList();
    final downloads = ref.watch(downloadsProvider);
    final checking = apps.any((a) => a.isChecking);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strings.tabUpdates,
                style: Theme.of(context).textTheme.displayLarge,
              ),
            ),
            NeoBtn(
              label: checking ? '...' : strings.checkNow,
              icon: Icons.refresh_rounded,
              height: 38,
              expanded: false,
              color: p.yellow,
              textColor: p.yellowInk,
              onTap: checking
                  ? null
                  : () => ref.read(storeAppsProvider.notifier).refreshAll(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (outdated.isEmpty)
          NeoCard(
            color: p.surfaceAlt,
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(Icons.verified_rounded, size: 46, color: p.green),
                const SizedBox(height: 10),
                Text(
                  strings.allUpToDateTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  strings.allUpToDateBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else ...[
          NeoBtn(
            label: '${strings.updateAll} (${outdated.length})',
            icon: Icons.system_update_rounded,
            color: p.green,
            textColor: p.greenInk,
            height: 46,
            onTap: () {
              for (final a in outdated) {
                triggerAppAction(context: context, ref: ref, app: a);
              }
            },
          ),
          const SizedBox(height: 14),
          for (final app in outdated) ...[
            _AppRowCard(
              app: app,
              dl: downloads[app.id],
              strings: strings,
              showVersionDiff: true,
              onOpenDetail: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AppDetailScreen(appId: app.id),
                ),
              ),
              onAction: () => triggerAppAction(
                context: context,
                ref: ref,
                app: app,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }

  // ==================== TAB 2: MY APPS / REPO MANAGER ====================
  Widget _buildMyAppsTab(
    BuildContext context,
    List<StoreAppEntry> apps,
    StorePalette p,
    StoreStrings strings, {
    bool isWide = false,
  }) {
    final settings = ref.watch(storeSettingsProvider);
    final downloads = ref.watch(downloadsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          strings.tabMyApps,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: NeoBtn(
                label: strings.addApp,
                icon: Icons.add_rounded,
                color: p.yellow,
                textColor: p.yellowInk,
                height: 44,
                onTap: () => _showAddRepoDialog(context, p, strings),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: NeoBtn(
                label: _scanning ? '...' : strings.autoScan,
                icon: Icons.radar_rounded,
                color: p.accent,
                textColor: p.accentInk,
                height: 44,
                onTap: _scanning
                    ? null
                    : () async {
                        setState(() => _scanning = true);
                        try {
                          final added = await ref
                              .read(storeAppsProvider.notifier)
                              .autoScanOwner(settings.githubOwner);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                added > 0
                                    ? 'Found & added $added new APK repo(s)!'
                                    : 'No new APK repos found under ${settings.githubOwner}',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$e')),
                          );
                        } finally {
                          if (mounted) setState(() => _scanning = false);
                        }
                      },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final app in apps) ...[
          GestureDetector(
            onLongPress: () => _confirmRemove(context, app, p, strings),
            child: _AppRowCard(
              app: app,
              dl: downloads[app.id],
              strings: strings,
              showVersionDiff: true,
              onOpenDetail: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AppDetailScreen(appId: app.id),
                ),
              ),
              onAction: () => triggerAppAction(
                context: context,
                ref: ref,
                app: app,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  // ==================== TAB 3: SETTINGS ====================
  Widget _buildSettingsTab(
    BuildContext context,
    StorePalette p,
    StoreStrings strings,
  ) {
    final settings = ref.watch(storeSettingsProvider);
    final ownerCtrl = TextEditingController(text: settings.githubOwner);
    final regCtrl = TextEditingController(text: settings.registryUrl);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      physics: const BouncingScrollPhysics(),
      children: [
        Text(
          strings.tabSettings,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        const SizedBox(height: 14),
        NeoCard(
          child: Row(
            children: [
              Icon(Icons.dark_mode_rounded, color: p.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  strings.darkTheme,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Switch(
                value: settings.darkMode,
                onChanged: (v) =>
                    ref.read(storeSettingsProvider.notifier).setDarkMode(v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NeoCard(
          child: Row(
            children: [
              for (final lang in StoreLang.values) ...[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: NeoBtn(
                      label: lang.label,
                      height: 40,
                      color: settings.language == lang ? p.accent : p.surfaceAlt,
                      textColor:
                          settings.language == lang ? p.accentInk : p.ink,
                      onTap: () => ref
                          .read(storeSettingsProvider.notifier)
                          .setLanguage(lang),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        NeoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.githubOwner,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ownerCtrl,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (v) => ref
                    .read(storeSettingsProvider.notifier)
                    .setGithubOwner(v),
              ),
              const SizedBox(height: 12),
              Text(
                strings.remoteRegistry,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: regCtrl,
                decoration: const InputDecoration(
                  hintText: 'https://raw.githubusercontent.com/.../apps.json',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              NeoBtn(
                label: strings.syncFromRegistry,
                icon: Icons.cloud_sync_rounded,
                height: 42,
                color: p.green,
                textColor: p.greenInk,
                onTap: () async {
                  await ref
                      .read(storeSettingsProvider.notifier)
                      .setGithubOwner(ownerCtrl.text);
                  await ref
                      .read(storeSettingsProvider.notifier)
                      .setRegistryUrl(regCtrl.text);
                  if (regCtrl.text.trim().isEmpty) return;
                  try {
                    final added = await ref
                        .read(storeAppsProvider.notifier)
                        .syncRemoteRegistry(regCtrl.text);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Synced registry (+$added apps)')),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$e')),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NeoBtn(
          label: strings.clearCache,
          icon: Icons.cleaning_services_rounded,
          color: p.danger,
          textColor: Colors.white,
          height: 46,
          onTap: () async {
            await ref.read(installerServiceProvider).clearApkCache();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(strings.cacheCleared)),
            );
          },
        ),
      ],
    );
  }

  Future<void> _showAddRepoDialog(
    BuildContext context,
    StorePalette p,
    StoreStrings strings,
  ) async {
    final repoCtrl = TextEditingController(text: 'Lounes-213/');
    final nameCtrl = TextEditingController();
    final pkgCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: p.border, width: 2),
        ),
        title: Text(strings.addAppDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: repoCtrl,
              decoration: const InputDecoration(
                labelText: 'GitHub owner/repo',
                hintText: 'Lounes-213/my-app-releases',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Display name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: pkgCtrl,
              decoration: const InputDecoration(
                labelText: 'Android package (for live update check)',
                hintText: 'com.lounes.myapp',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.accent,
              foregroundColor: p.accentInk,
            ),
            onPressed: () async {
              try {
                await ref.read(storeAppsProvider.notifier).addApp(
                      ownerRepo: repoCtrl.text,
                      name: nameCtrl.text,
                      packageName: pkgCtrl.text,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('$e')),
                );
              }
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    StoreAppEntry app,
    StorePalette p,
    StoreStrings strings,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        title: Text('${strings.remove} ${app.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.remove),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(storeAppsProvider.notifier).removeApp(app.id);
    }
  }
}

class _AppRowCard extends StatelessWidget {
  const _AppRowCard({
    required this.app,
    required this.dl,
    required this.strings,
    required this.onOpenDetail,
    required this.onAction,
    this.showVersionDiff = false,
  });

  final StoreAppEntry app;
  final DownloadTaskState? dl;
  final StoreStrings strings;
  final VoidCallback onOpenDetail;
  final VoidCallback onAction;
  final bool showVersionDiff;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final latest = app.latestRelease;
    final btnLabel = dl != null && dl!.status == 'downloading'
        ? '${(dl!.progress * 100).round()}%'
        : app.hasUpdate
            ? strings.update
            : app.isInstalled
                ? strings.open
                : strings.install;
    final btnColor = app.hasUpdate
        ? p.green
        : (app.isInstalled ? p.surfaceAlt : p.accent);
    final btnInk = app.hasUpdate
        ? p.greenInk
        : (app.isInstalled ? p.ink : p.accentInk);

    return GestureDetector(
      onTap: onOpenDetail,
      child: NeoCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            AppIconBox(
              name: app.name,
              localAsset: app.localIconAsset,
              remoteUrl: app.remoteIconUrl,
              accentHex: app.accentHex,
              size: 56,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    showVersionDiff && app.isInstalled && latest != null
                        ? 'v${VersionCompare.normalize(app.installedVersion!)} → ${latest.tagName}'
                        : '${latest?.tagName ?? (app.isChecking ? "…" : "NO RELEASE")} · ${VersionCompare.formatBytes(latest?.apkSize ?? 0)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: app.hasUpdate ? p.green : p.inkMuted,
                          fontWeight:
                              app.hasUpdate ? FontWeight.w900 : FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    children: [
                      NeoTag(
                        label: app.category,
                        color: p.yellow,
                        textColor: p.yellowInk,
                        fontSize: 8.5,
                      ),
                      if (app.hasUpdate)
                        NeoTag(
                          label: strings.updateAvailable,
                          color: p.green,
                          textColor: p.greenInk,
                          fontSize: 8.5,
                        )
                      else if (app.isInstalled)
                        NeoTag(
                          label: strings.installedBadge,
                          color: p.surfaceAlt,
                          textColor: p.ink,
                          fontSize: 8.5,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 102,
              child: NeoBtn(
                label: btnLabel,
                height: 38,
                color: btnColor,
                textColor: btnInk,
                progress:
                    dl != null && dl!.status == 'downloading' ? dl!.progress : null,
                onTap:
                    dl != null && dl!.status == 'downloading' ? null : onAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? p.accent : p.surfaceAlt,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.border, width: 1.8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: p.shadow,
                    offset: const Offset(2.5, 2.5),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: selected ? p.accentInk : p.ink),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? p.accentInk : p.ink,
                    ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: p.green,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: p.border, width: 1.2),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: p.greenInk,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: selected ? Border.all(color: p.border, width: 1.6) : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 19,
                    color: selected ? p.accentInk : p.ink,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: selected ? p.accentInk : p.inkMuted,
                          fontSize: 9.5,
                        ),
                  ),
                ],
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -3,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: p.green,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: p.border, width: 1.2),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: p.greenInk,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
