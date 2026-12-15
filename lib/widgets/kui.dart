import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Dark gradient background from the mockup (plain surface in light mode).
class KBackground extends StatelessWidget {
  const KBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [KColors.bgTop, KColors.bgBottom],
              )
            : null,
        color: dark ? null : Theme.of(context).colorScheme.surface,
      ),
      child: child,
    );
  }
}

/// A raised, 3D-looking card: lit top edge, depth shadow, optional coloured glow.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.glow,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  /// When set, the card gets a soft glow and a tinted edge in this colour.
  final Color? glow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final r = BorderRadius.circular(radius);
    final tint = glow;
    final base = dark ? KColors.card : scheme.surfaceContainerHighest;
    final top = Color.lerp(base, tint ?? Colors.white, tint != null ? 0.22 : 0.10)!;
    final bottom = Color.lerp(base, Colors.black, dark ? 0.30 : 0.05)!;
    final edge = tint != null
        ? tint.withValues(alpha: 0.65)
        : (dark ? KColors.cardBorder : scheme.outlineVariant);
    return Container(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [top, bottom]),
        border: Border.all(color: edge, width: 1.2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.55 : 0.18), blurRadius: 18, offset: const Offset(0, 9)),
          if (tint != null) BoxShadow(color: tint.withValues(alpha: 0.38), blurRadius: 22, spreadRadius: 0.5),
        ],
      ),
      child: Stack(
        children: [
          // Light catching the top edge.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: r,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: r,
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KColors.violetLight, KColors.violetDeep],
        ),
        borderRadius: radius,
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(color: KColors.violet.withValues(alpha: 0.55), blurRadius: 22, offset: const Offset(0, 7)),
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 8)],
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Glowing 3D environment badge in the environment's colour.
class EnvBadge extends StatelessWidget {
  const EnvBadge({super.key, required this.styleKey, this.size = 52});

  final String styleKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = KColors.forEnv(styleKey);
    final r = BorderRadius.circular(size * 0.3);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(c, Colors.white, 0.25)!, c, Color.lerp(c, Colors.black, 0.45)!],
          stops: const [0, 0.45, 1],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: c.withValues(alpha: 0.65), blurRadius: size * 0.45, spreadRadius: 0.5),
          BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: size * 0.2, offset: Offset(0, size * 0.1)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size * 0.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(topLeft: r.topLeft, topRight: r.topRight),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withValues(alpha: 0.28), Colors.white.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Icon(Icons.layers, color: Colors.white, size: size * 0.55),
        ],
      ),
    );
  }
}
