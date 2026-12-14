import 'package:flutter/material.dart';

import '../../core/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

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
            Text('Settings', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, label: Text('System')),
                        ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                      ],
                      selected: {controller.themeMode},
                      onSelectionChanged: (s) => controller.setThemeMode(s.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Diagnostics', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text('Engine: ${controller.engine.available ? 'ready' : 'not installed'}'),
                    Text(controller.engine.message, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Text('Environments: ${controller.environments.length}'),
                    Text('Storage used: ${formatBytes(controller.totalStorage)}'),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: controller.refreshEngine,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Check engine again'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('K-Dual Space'),
                subtitle: const Text('Version 1.0.0  |  Kainuwa'),
              ),
            ),
          ],
        );
      },
    );
  }
}
