import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import '../core/theme.dart';
import '../models/environment.dart';
import 'dialogs.dart';
import 'kui.dart';

class EnvTile extends StatelessWidget {
  const EnvTile({super.key, required this.env, required this.controller, required this.onTap});

  final Environment env;
  final AppController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final apps = controller.appsByEnv[env.id] ?? 0;
    final size = formatBytes(controller.storageByEnv[env.id] ?? 0);
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          EnvBadge(styleKey: env.icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(env.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    if (env.status == 'running') ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Active', style: TextStyle(fontSize: 11, color: Colors.greenAccent)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text('${env.id}  |  $apps apps  |  $size', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: KColors.violet.withValues(alpha: 0.35)),
            onPressed: () => showEngineRequired(context),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}
