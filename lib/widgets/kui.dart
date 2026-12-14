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

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        color: dark ? KColors.card.withValues(alpha: 0.85) : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: radius,
        border: Border.all(color: dark ? KColors.cardBorder : scheme.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [KColors.violetDeep, KColors.violetLight]),
        borderRadius: radius,
        boxShadow: [
          BoxShadow(color: KColors.violet.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6)),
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

class EnvBadge extends StatelessWidget {
  const EnvBadge({super.key, required this.styleKey, this.size = 52});

  final String styleKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = KColors.forEnv(styleKey);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c, Color.lerp(c, Colors.black, 0.35)!],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(Icons.layers, color: Colors.white, size: size * 0.55),
    );
  }
}
