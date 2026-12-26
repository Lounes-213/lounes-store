import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/store_theme.dart';

/// Google Play Store style pill button with optional live 0→100% download progress.
class PlayButton extends StatelessWidget {
  const PlayButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isPrimary = true,
    this.height = 38,
    this.progress,
    this.expanded = false,
    this.icon,
    this.horizontalPadding = 20,
    this.color,
    this.textColor,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final double height;
  final double? progress;
  final bool expanded;
  final IconData? icon;
  final double horizontalPadding;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final bg = color ?? (isPrimary ? p.accent : p.surface);
    final fg = textColor ?? (isPrimary ? p.accentInk : p.accent);
    final isDownloading = progress != null;

    final content = Material(
      color: isDownloading ? p.accentSoft : bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: isPrimary && !isDownloading
            ? BorderSide.none
            : BorderSide(color: p.divider, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onTap!();
              },
        child: SizedBox(
          height: height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isDownloading)
                Positioned.fill(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: progress!.clamp(0.0, 1.0),
                    child: Container(color: p.accent),
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null && !isDownloading) ...[
                      Icon(icon, size: 17, color: fg),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: isDownloading ? p.ink : fg,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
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
    );

    return expanded ? SizedBox(width: double.infinity, child: content) : content;
  }
}

/// Google Play Store rounded squircle app icon with subtle hairline shadow.
class PlayAppIcon extends StatelessWidget {
  const PlayAppIcon({
    super.key,
    required this.name,
    this.localAsset,
    this.remoteUrl,
    this.accentHex = '#01875F',
    this.size = 58,
  });

  final String name;
  final String? localAsset;
  final String? remoteUrl;
  final String accentHex;
  final double size;

  Color _parseColor(String hex) {
    try {
      final clean = hex.replaceFirst('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    } catch (_) {
      return const Color(0xFF01875F);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    Widget inner;
    if (localAsset != null && localAsset!.isNotEmpty) {
      inner = Image.asset(localAsset!, fit: BoxFit.cover);
    } else if (remoteUrl != null && remoteUrl!.isNotEmpty) {
      inner = Image.network(
        remoteUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else {
      inner = _fallback();
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: p.divider, width: 0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.35 : 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: inner,
    );
  }

  Widget _fallback() {
    final letter = name.isNotEmpty ? name[0].toUpperCase() : 'A';
    return Container(
      color: _parseColor(accentHex),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PlayPillTag extends StatelessWidget {
  const PlayPillTag({
    super.key,
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
