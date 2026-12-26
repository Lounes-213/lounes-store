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
  StoreRelease? specificRelease,
}) async {
  final strings = ref.read(storeStringsProvider);
  final installer = ref.read(installerServiceProvider);
  final release = specificRelease ?? app.latestRelease;

  // If no specific older release requested and app is up-to-date, open it!
  if (specificRelease == null && app.isInstalled && !app.hasUpdate) {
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
        const SnackBar(content: Text('No APK asset found in latest release')),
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: p.border, width: 2),
          ),
          title: Text(strings.permissionNeededTitle),
          content: Text(strings.permissionNeededBody),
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
      SnackBar(content: Text('Download link copied: ${release.apkUrl}')),
    );
  }
}

class AppDetailScreen extends ConsumerWidget {
  const AppDetailScreen({super.key, required this.appId});

  final String appId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = StorePalette.of(context);
    final strings = ref.watch(storeStringsProvider);
    final apps = ref.watch(storeAppsProvider);
    final downloads = ref.watch(downloadsProvider);
    final app = apps.firstWhere(
      (a) => a.id == appId,
      orElse: () => apps.first,
    );
    final latest = app.latestRelease;
    final dl = downloads[app.id];

    final ctaLabel = dl != null && dl.status == 'downloading'
        ? '${strings.downloading} ${(dl.progress * 100).round()}%'
        : app.hasUpdate
            ? '${strings.update} ${latest?.tagName ?? ""}'
            : app.isInstalled
                ? strings.open
                : strings.install;
    final ctaColor = app.hasUpdate
        ? p.green
        : (app.isInstalled ? p.surfaceAlt : p.accent);
    final ctaInk = app.hasUpdate
        ? p.greenInk
        : (app.isInstalled ? p.ink : p.accentInk);
    final ctaIcon = app.hasUpdate
        ? Icons.system_update_rounded
        : (app.isInstalled ? Icons.open_in_new_rounded : Icons.download_rounded);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: NeoCard(
                      padding: const EdgeInsets.all(10),
                      radius: 8,
                      shadowOffset: const Offset(2.5, 2.5),
                      child: Icon(Icons.arrow_back_rounded, size: 20, color: p.ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      app.repoSlug,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: p.inkMuted,
                          ),
                    ),
                  ),
                  if (latest?.apkUrl != null)
                    GestureDetector(
                      onTap: () async {
                        await Clipboard.setData(
                          ClipboardData(text: latest!.apkUrl!),
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${strings.copyLink} OK')),
                        );
                      },
                      child: NeoCard(
                        padding: const EdgeInsets.all(10),
                        radius: 8,
                        shadowOffset: const Offset(2.5, 2.5),
                        child: Icon(Icons.link_rounded, size: 20, color: p.ink),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                physics: const BouncingScrollPhysics(),
                children: [
                  Row(
                    children: [
                      AppIconBox(
                        name: app.name,
                        localAsset: app.localIconAsset,
                        remoteUrl: app.remoteIconUrl,
                        accentHex: app.accentHex,
                        size: 76,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              app.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                NeoTag(
                                  label: app.category,
                                  color: p.yellow,
                                  textColor: p.yellowInk,
                                ),
                                if (app.hasUpdate)
                                  NeoTag(
                                    label: strings.updateAvailable,
                                    color: p.green,
                                    textColor: p.greenInk,
                                  )
                                else if (app.isInstalled)
                                  NeoTag(
                                    label: strings.upToDate,
                                    color: p.surfaceAlt,
                                    textColor: p.ink,
                                  ),
                              ],
                            ),
                            if (app.packageName.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                app.packageName,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: p.inkMuted,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Key Metrics strip
                  NeoCard(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                    child: Row(
                      children: [
                        _Metric(
                          value: latest?.tagName ?? '—',
                          label: strings.latestLabel,
                        ),
                        _Metric(
                          value: app.installedVersion != null
                              ? 'v${VersionCompare.normalize(app.installedVersion!)}'
                              : '—',
                          label: strings.installedLabel,
                        ),
                        _Metric(
                          value: VersionCompare.formatBytes(latest?.apkSize ?? 0),
                          label: strings.sizeLabel,
                        ),
                        _Metric(
                          value: '${app.totalDownloads}',
                          label: strings.downloadsLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    app.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: p.ink,
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 18),

                  // Changelog
                  if (latest != null && latest.notes.isNotEmpty) ...[
                    NeoCard(
                      color: p.surfaceAlt,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${strings.changelogTitle} · ${latest.tagName}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            latest.notes,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: p.ink,
                                  height: 1.45,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Version History
                  Text(
                    strings.versionHistory,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  for (final rel in app.releases) ...[
                    NeoCard(
                      padding: const EdgeInsets.all(12),
                      shadowOffset: const Offset(2.5, 2.5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${rel.tagName} ${rel.name != rel.tagName ? '· ${rel.name}' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${VersionCompare.formatBytes(rel.apkSize)} · ${rel.downloadCount} dl${rel.publishedAt != null ? ' · ${rel.publishedAt!.toIso8601String().substring(0, 10)}' : ''}',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                        color: p.inkMuted,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (rel.hasApk)
                            NeoBtn(
                              label: 'APK',
                              icon: Icons.download_rounded,
                              height: 34,
                              expanded: false,
                              color: p.yellow,
                              textColor: p.yellowInk,
                              onTap: () => triggerAppAction(
                                context: context,
                                ref: ref,
                                app: app,
                                specificRelease: rel,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),

            // Sticky bottom action button
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                14 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: BoxDecoration(
                color: p.bg,
                border: Border(top: BorderSide(color: p.border, width: 2)),
              ),
              child: NeoBtn(
                label: ctaLabel,
                icon: dl != null && dl.status == 'downloading' ? null : ctaIcon,
                color: ctaColor,
                textColor: ctaInk,
                height: 50,
                progress: dl != null && dl.status == 'downloading'
                    ? dl.progress
                    : null,
                onTap: dl != null && dl.status == 'downloading'
                    ? null
                    : () => triggerAppAction(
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
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: p.inkMuted,
                  fontSize: 9,
                ),
          ),
        ],
      ),
    );
  }
}
