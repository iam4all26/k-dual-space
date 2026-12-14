import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../widgets/kui.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Tools', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Engine', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(controller.engine.available ? 'Ready' : 'Not installed'),
                  Text(controller.engine.message, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: controller.refreshEngine,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check engine again'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Storage by environment', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (controller.environments.isEmpty)
                    const Text('No environments yet.')
                  else
                    for (final env in controller.environments)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(Icons.layers, size: 18, color: KColors.forEnv(env.icon)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(env.name, overflow: TextOverflow.ellipsis)),
                            Text(formatBytes(controller.storageByEnv[env.id] ?? 0)),
                          ],
                        ),
                      ),
                  const SizedBox(height: 8),
                  Text('Total: ${formatBytes(controller.totalStorage)}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: 'Clear all caches',
              icon: Icons.cleaning_services_outlined,
              onPressed: () async {
                await controller.clearAllCaches();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All caches cleared.')));
                }
              },
            ),
          ],
        );
      },
    );
  }
}
