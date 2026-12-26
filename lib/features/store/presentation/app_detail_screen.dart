import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/version_compare.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../domain/store_app.dart';
import 'store_providers.dart';

Future<void> triggerAppAction({
  required BuildContext context,
  required WidgetRef ref,
  required StoreAppEntry app,
}) async {
  final strings = ref.read(storeStringsProvider);
  final installer = ref.read(installerServiceProvider);
  final release = app.latestRelease;

  if (app.isInstalled && !app.hasUpdate) {
    final opened = await installer.openApp(app.packageName);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot open ${app.name}')),
      );
    }
    return;
  }

  if (release == null || !release.hasApk) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('APK coming soon!')),
      );
    }
    return;
  }

  if (installer.isAndroidNative) {
    final canInstall = await installer.canInstallPackages();
    if (!canInstall) {
      if (!context.mounted) return;
      final p = StorePalette.of(context);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(strings.permissionNeededTitle),
          content: Text(strings.permissionNeededBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(strings.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.accentInk,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                installer.openInstallPermissionSettings();
              },
              child: Text(strings.openSettings),
            ),
          ],
        ),
      );
      return;
    }
  }

  final fileName = release.apkName ?? '${app.name}-${release.tagName}.apk';
  final ok = await installer.downloadAndInstall(
    appId: app.id,
    url: release.apkUrl!,
    fileName: fileName,
  );
  if (!ok && context.mounted) {
    await Clipboard.setData(ClipboardData(text: release.apkUrl!));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Link copied: ${release.apkUrl}')),
    );
  }
}

/// Google Play Store style App Detail Screen (NO version history / historique).
class AppDetailScreen extends ConsumerWidget {
  const AppDetailScreen({super.key, required this.appId});

  final String appId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = StorePalette.of(context);
    final strings = ref.watch(storeStringsProvider);
    final apps = ref.watch(storeAppsProvider);
    final downloads = ref.watch(downloadsProvider);
    final app = apps.firstWhere((a) => a.id == appId, orElse: () => apps.first);
    final latest = app.latestRelease;
    final hasApk = latest?.hasApk ?? false;
    final dl = downloads[app.id];

    final ctaLabel = dl != null && dl.status == 'downloading'
        ? '${strings.downloading} ${(dl.progress * 100).round()}%'
        : app.hasUpdate
            ? '${strings.update} (${latest?.tagName ?? ""})'
            : app.isInstalled
                ? strings.open
                : (hasApk ? strings.install : strings.comingSoon);

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (latest?.apkUrl != null)
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: strings.shareLink,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: latest!.apkUrl!));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.shareLink)),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
              physics: const BouncingScrollPhysics(),
              children: [
                // Header: Play icon + name + emerald developer link
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlayAppIcon(
                      name: app.name,
                      localAsset: app.localIconAsset,
                      remoteUrl: app.remoteIconUrl,
                      accentHex: app.accentHex,
                      size: 74,
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.name,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.developerName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: p.accent,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            strings.containsNoAds,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Play Store Stats Strip
                Row(
                  children: [
                    _StatItem(
                      value: latest?.tagName ?? '—',
                      label: strings.version,
                    ),
                    _vDiv(p),
                    _StatItem(
                      value: app.installedVersion != null
                          ? 'v${VersionCompare.normalize(app.installedVersion!)}'
                          : '—',
                      label: strings.installed,
                    ),
                    _vDiv(p),
                    _StatItem(
                      value: VersionCompare.formatBytes(latest?.apkSize ?? 0),
                      label: strings.size,
                    ),
                    _vDiv(p),
                    _StatItem(
                      value: '${app.totalDownloads}',
                      label: strings.downloads,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Full-width Google Play emerald green Install / Update / Open pill button
                PlayButton(
                  label: ctaLabel,
                  expanded: true,
                  height: 44,
                  isPrimary: hasApk && (!app.isInstalled || app.hasUpdate),
                  progress: dl != null && dl.status == 'downloading'
                      ? dl.progress
                      : null,
                  onTap: (!hasApk && !app.isInstalled) ||
                          (dl != null && dl.status == 'downloading')
                      ? null
                      : () => triggerAppAction(
                            context: context,
                            ref: ref,
                            app: app,
                          ),
                ),
                const SizedBox(height: 22),

                // Feature Banner Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 196,
                    width: double.infinity,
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
                              size: 84,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),

                // What's new (latest release notes ONLY — no history list)
                if (latest != null && latest.notes.isNotEmpty) ...[
                  Text(
                    strings.whatsNew,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    latest.notes,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: p.ink,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 24),
                ],

                // About this app
                Text(
                  strings.aboutApp,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  app.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: p.ink,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PlayPillTag(
                      label: app.category,
                      color: p.surfaceAlt,
                      textColor: p.ink,
                    ),
                    if (app.packageName.isNotEmpty)
                      PlayPillTag(
                        label: app.packageName,
                        color: p.surfaceAlt,
                        textColor: p.inkMuted,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vDiv(StorePalette p) => Container(
        width: 1,
        height: 28,
        color: p.divider,
      );
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
