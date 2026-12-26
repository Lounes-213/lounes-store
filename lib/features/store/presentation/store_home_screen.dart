import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/store_strings.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/fuzzy_search.dart';
import '../../../core/utils/version_compare.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../domain/store_app.dart';
import 'app_detail_screen.dart';
import 'store_providers.dart';

/// Google Play Store inspired single-surface home (NO bottom nav bar, NO updates tab).
class StoreHomeScreen extends ConsumerStatefulWidget {
  const StoreHomeScreen({super.key});

  @override
  ConsumerState<StoreHomeScreen> createState() => _StoreHomeScreenState();
}

class _StoreHomeScreenState extends ConsumerState<StoreHomeScreen> {
  String _query = '';
  String _category = 'ALL';
  bool _handledDeepLink = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_handledDeepLink || !mounted) return;
        final param =
            Uri.base.queryParameters['app']?.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
        if (param == null || param.isEmpty) return;
        final apps = ref.read(storeAppsProvider);
        for (final app in apps) {
          final slug = app.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
          if (slug == param) {
            _handledDeepLink = true;
            _openDetail(context, app);
            break;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final strings = ref.watch(storeStringsProvider);
    final apps = ref.watch(storeAppsProvider);
    final downloads = ref.watch(downloadsProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    final q = _query.trim();
    final scored = <(StoreAppEntry, int)>[];
    for (final a in apps) {
      if (_category != 'ALL' && a.category != _category) continue;
      if (q.isEmpty) {
        scored.add((a, 1));
      } else {
        final s = FuzzySearch.score(
          query: q,
          name: a.name,
          category: a.category,
          description: a.description,
        );
        if (s > 0) scored.add((a, s));
      }
    }
    scored.sort((x, y) => y.$2.compareTo(x.$2));
    final filtered = scored.map((e) => e.$1).toList(growable: false);
    final outdated = apps.where((a) => a.hasUpdate).toList();
    final checking = apps.any((a) => a.isChecking);

    final categories = [
      ('ALL', strings.catForYou),
      ('FITNESS', strings.catFitness),
      ('BOOKS', strings.catBooks),
      ('APPS', strings.catApps),
    ];

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: RefreshIndicator(
              color: p.accent,
              onRefresh: () => ref.read(storeAppsProvider.notifier).refreshAll(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // 1. Google Play Store Pill Search Bar + Store Icon + Profile/Settings Avatar
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: p.searchBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      'assets/images/store_icon.jpg',
                                      width: 28,
                                      height: 28,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      onChanged: (v) =>
                                          setState(() => _query = v),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: 15),
                                      decoration: InputDecoration(
                                        hintText: strings.searchHint,
                                        hintStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 15),
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  if (checking)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: p.accent,
                                        ),
                                      ),
                                    )
                                  else
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(
                                        Icons.refresh_rounded,
                                        size: 21,
                                        color: p.inkMuted,
                                      ),
                                      tooltip: strings.checkUpdates,
                                      onPressed: () {
                                        HapticFeedback.lightImpact();
                                        ref
                                            .read(storeAppsProvider.notifier)
                                            .refreshAll();
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Profile / Settings Avatar (holds Add App, Auto-Scan, Theme, Lang, APK)
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              _openAccountMenu(context, p, strings);
                            },
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: p.accent,
                                  child: Text(
                                    'L',
                                    style: TextStyle(
                                      color: p.accentInk,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                if (outdated.isNotEmpty)
                                  Positioned(
                                    top: -2,
                                    right: -2,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: p.danger,
                                        shape: BoxShape.circle,
                                        border:
                                            Border.all(color: p.bg, width: 2),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Google Play Underline Category Tabs (no bottom nav bar!)
                  SliverToBoxAdapter(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: p.divider, width: 1),
                        ),
                      ),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 24),
                        itemBuilder: (_, i) {
                          final (key, label) = categories[i];
                          final active = _category == key;
                          return InkWell(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _category = key);
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          fontSize: 14,
                                          color: active ? p.accent : p.inkMuted,
                                          fontWeight: active
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  height: 3,
                                  width: active ? 46 : 0,
                                  decoration: BoxDecoration(
                                    color: p.accent,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(3),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // 3. Brand Editorial Hero Banner (on default view)
                  if (q.isEmpty && _category == 'ALL')
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            height: isWide ? 240 : 178,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  'assets/images/store_hero.jpg',
                                  fit: BoxFit.cover,
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.72),
                                        Colors.black.withValues(alpha: 0.08),
                                      ],
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 20,
                                  right: 20,
                                  bottom: 18,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              strings.appTitle,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              strings.containsNoAds,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(alpha: 0.9),
                                                    fontSize: 12.5,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PlayButton(
                                        label: strings.getStoreApk,
                                        height: 36,
                                        color: Colors.white,
                                        textColor: const Color(0xFF01875F),
                                        horizontalPadding: 14,
                                        onTap: () => ref
                                            .read(installerServiceProvider)
                                            .openExternalUrl(
                                              kDirectStoreApkUrl,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  // 4. Inline Live Updates Strip (ONLY when an update actually exists!)
                  if (outdated.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.system_update_rounded,
                                    color: p.accent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${strings.updatesReadyTitle} (${outdated.length})',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: p.accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              for (final app in outdated)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _PlayAppRow(
                                    app: app,
                                    dl: downloads[app.id],
                                    strings: strings,
                                    onTap: () => _openDetail(context, app),
                                    onAction: () => triggerAppAction(
                                      context: context,
                                      ref: ref,
                                      app: app,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 5. Recommended Horizontal Feature Cards (Play Store carousel)
                  if (q.isEmpty && _category == 'ALL' && apps.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                strings.featuredTitle,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            Icon(Icons.arrow_forward_rounded,
                                size: 20, color: p.inkMuted),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 218,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: apps.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 14),
                          itemBuilder: (_, i) {
                            final app = apps[i];
                            return _PlayFeatureCard(
                              app: app,
                              dl: downloads[app.id],
                              strings: strings,
                              onTap: () => _openDetail(context, app),
                              onAction: () => triggerAppAction(
                                context: context,
                                ref: ref,
                                app: app,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],

                  // 6. Main Apps List / Grid
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                      child: Text(
                        strings.allAppsTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),

                  if (filtered.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: Center(
                          child: Text(
                            strings.noResults,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    )
                  else if (isWide)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 20,
                          mainAxisExtent: 86,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) {
                            final app = filtered[i];
                            return _PlayAppRow(
                              app: app,
                              dl: downloads[app.id],
                              strings: strings,
                              onTap: () => _openDetail(context, app),
                              onAction: () => triggerAppAction(
                                context: context,
                                ref: ref,
                                app: app,
                              ),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
                      sliver: SliverList.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 18,
                          indent: 72,
                          color: p.divider,
                        ),
                        itemBuilder: (_, i) {
                          final app = filtered[i];
                          return _PlayAppRow(
                            app: app,
                            dl: downloads[app.id],
                            strings: strings,
                            onTap: () => _openDetail(context, app),
                            onAction: () => triggerAppAction(
                              context: context,
                              ref: ref,
                              app: app,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, StoreAppEntry app) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AppDetailScreen(appId: app.id)),
    );
  }

  Future<void> _openAccountMenu(
    BuildContext context,
    StorePalette initialPalette,
    StoreStrings initialStrings,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          // Watch settings INSIDE the sheet so theme & language update LIVE in real time!
          final settings = ref.watch(storeSettingsProvider);
          final strings = ref.watch(storeStringsProvider);
          final p = settings.darkMode ? StorePalette.dark : StorePalette.light;
          return Directionality(
            textDirection: settings.language.direction,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: p.divider,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/store_icon.jpg',
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              strings.appTitle,
                              style: Theme.of(ctx)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: p.ink),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(color: p.divider),
                      SwitchListTile(
                        secondary:
                            Icon(Icons.dark_mode_outlined, color: p.ink),
                        title: Text(
                          strings.darkMode,
                          style: TextStyle(color: p.ink),
                        ),
                        value: settings.darkMode,
                        activeThumbColor: p.accent,
                        onChanged: (v) => ref
                            .read(storeSettingsProvider.notifier)
                            .setDarkMode(v),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.language_rounded,
                                color: p.ink, size: 22),
                            const SizedBox(width: 14),
                            Text(
                              strings.language,
                              style: Theme.of(ctx)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: p.ink),
                            ),
                            const Spacer(),
                            for (final lang in StoreLang.values)
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(start: 6),
                                child: ChoiceChip(
                                  label: Text(
                                    lang.label,
                                    style: TextStyle(
                                      color: settings.language == lang
                                          ? p.accent
                                          : p.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  selected: settings.language == lang,
                                  backgroundColor: p.surfaceAlt,
                                  selectedColor: p.accentSoft,
                                  side: BorderSide(
                                    color: settings.language == lang
                                        ? p.accent
                                        : p.divider,
                                  ),
                                  onSelected: (_) => ref
                                      .read(storeSettingsProvider.notifier)
                                      .setLanguage(lang),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PlayFeatureCard extends StatelessWidget {
  const _PlayFeatureCard({
    required this.app,
    required this.dl,
    required this.strings,
    required this.onTap,
    required this.onAction,
  });

  final StoreAppEntry app;
  final DownloadTaskState? dl;
  final StoreStrings strings;
  final VoidCallback onTap;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final latest = app.latestRelease;
    final hasApk = latest?.hasApk ?? false;
    final label = dl != null && dl!.status == 'downloading'
        ? '${(dl!.progress * 100).round()}%'
        : app.isInstalled && !app.hasUpdate
            ? strings.open
            : app.isLatestApkDownloaded
                ? strings.install
                : (hasApk ? strings.download : strings.comingSoon);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 268,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 142,
                width: 268,
                child: app.localBannerAsset != null
                    ? Image.asset(app.localBannerAsset!, fit: BoxFit.cover)
                    : Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF1D4ED8), Color(0xFF01875F)],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: PlayAppIcon(
                          name: app.name,
                          localAsset: app.localIconAsset,
                          size: 62,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                PlayAppIcon(
                  name: app.name,
                  localAsset: app.localIconAsset,
                  remoteUrl: app.remoteIconUrl,
                  accentHex: app.accentHex,
                  size: 46,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        '${app.category} · ${latest?.tagName ?? strings.comingSoon}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                PlayButton(
                  label: label,
                  height: 32,
                  horizontalPadding: 14,
                  isPrimary: hasApk && (!app.isInstalled || app.hasUpdate),
                  progress: dl != null && dl!.status == 'downloading'
                      ? dl!.progress
                      : null,
                  onTap: (!hasApk && !app.isInstalled) ||
                          (dl != null && dl!.status == 'downloading')
                      ? null
                      : onAction,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayAppRow extends StatelessWidget {
  const _PlayAppRow({
    required this.app,
    required this.dl,
    required this.strings,
    required this.onTap,
    required this.onAction,
  });

  final StoreAppEntry app;
  final DownloadTaskState? dl;
  final StoreStrings strings;
  final VoidCallback onTap;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final latest = app.latestRelease;
    final hasApk = latest?.hasApk ?? false;
    final label = dl != null && dl!.status == 'downloading'
        ? '${(dl!.progress * 100).round()}%'
        : app.isInstalled && !app.hasUpdate
            ? strings.open
            : app.isLatestApkDownloaded
                ? strings.install
                : (hasApk ? strings.download : strings.comingSoon);

    final subParts = <String>[
      app.category,
      if (latest != null) latest.tagName,
      if (latest != null && latest.apkSize > 0)
        VersionCompare.formatBytes(latest.apkSize),
      if (app.totalDownloads > 0)
        '${VersionCompare.formatCount(app.totalDownloads)} ↓',
    ];

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            PlayAppIcon(
              name: app.name,
              localAsset: app.localIconAsset,
              remoteUrl: app.remoteIconUrl,
              accentHex: app.accentHex,
              size: 58,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    app.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                        ),
                  ),
                  if (app.hasUpdate) ...[
                    const SizedBox(height: 4),
                    PlayPillTag(
                      label:
                          'v${VersionCompare.normalize(app.installedVersion!)} → ${latest?.tagName ?? ""}',
                      color: p.accentSoft,
                      textColor: p.accent,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            PlayButton(
              label: label,
              height: 36,
              horizontalPadding: 16,
              isPrimary: hasApk && (!app.isInstalled || app.hasUpdate),
              progress:
                  dl != null && dl!.status == 'downloading' ? dl!.progress : null,
              onTap: (!hasApk && !app.isInstalled) ||
                      (dl != null && dl!.status == 'downloading')
                  ? null
                  : onAction,
            ),
          ],
        ),
      ),
    );
  }
}
