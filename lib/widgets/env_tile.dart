import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import '../core/theme.dart';
import '../models/environment.dart';
import 'kui.dart';

class EnvTile extends StatelessWidget {
  const EnvTile({super.key, required this.env, required this.controller, required this.onTap});

  final Environment env;
  final AppController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = KColors.forEnv(env.icon);
    final apps = controller.appsByEnv[env.id] ?? 0;
    final size = formatBytes(controller.storageByEnv[env.id] ?? 0);
    return GlassCard(
      onTap: onTap,
      glow: color,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          EnvBadge(styleKey: env.icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(env.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${env.id}  |  $apps apps  |  $size', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.35),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12)],
            ),
            child: IconButton(onPressed: onTap, icon: const Icon(Icons.chevron_right)),
          ),
        ],
      ),
    );
  }
}
