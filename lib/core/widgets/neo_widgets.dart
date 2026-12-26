import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/store_theme.dart';

class NeoCard extends StatelessWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(14),
    this.radius = 10,
    this.shadowOffset = const Offset(4, 4),
    this.borderWidth = 2.0,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Offset shadowOffset;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.border, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            offset: Offset(isRtl ? -shadowOffset.dx : shadowOffset.dx, shadowOffset.dy),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

class NeoBtn extends StatefulWidget {
  const NeoBtn({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color,
    this.textColor,
    this.height = 42,
    this.progress,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final double height;
  final double? progress; // 0..1 shows live download bar fill
  final bool expanded;

  @override
  State<NeoBtn> createState() => _NeoBtnState();
}

class _NeoBtnState extends State<NeoBtn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    final bg = widget.color ?? p.accent;
    final fg = widget.textColor ?? p.accentInk;
    final active = _down && widget.onTap != null;

    final inner = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      height: widget.height,
      transform: Matrix4.translationValues(active ? 2 : 0, active ? 2 : 0, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.progress != null ? p.surfaceAlt : bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            offset: Offset(active ? 1 : 3, active ? 1 : 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.progress != null)
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: widget.progress!.clamp(0.0, 1.0),
                child: Container(color: bg),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(
                    widget.icon,
                    size: 17,
                    color: widget.progress != null ? p.ink : fg,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: widget.progress != null ? p.ink : fg,
                          letterSpacing: 0.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onTap!();
            },
      child: widget.expanded ? SizedBox(width: double.infinity, child: inner) : inner,
    );
  }
}

class NeoTag extends StatelessWidget {
  const NeoTag({
    super.key,
    required this.label,
    required this.color,
    required this.textColor,
    this.fontSize = 9.5,
  });

  final String label;
  final Color color;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = StorePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: p.border, width: 1.5),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
      ),
    );
  }
}

class AppIconBox extends StatelessWidget {
  const AppIconBox({
    super.key,
    required this.name,
    this.localAsset,
    this.remoteUrl,
    this.accentHex = '#2553F5',
    this.size = 56,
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
      return const Color(0xFF2553F5);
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
        color: _parseColor(accentHex),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: p.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: p.shadow,
            offset: const Offset(2.5, 2.5),
            blurRadius: 0,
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
          fontSize: size * 0.44,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
