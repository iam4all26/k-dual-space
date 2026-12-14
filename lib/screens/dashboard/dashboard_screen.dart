import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../widgets/dialogs.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.controller, required this.onOpenEnvironments});

  final AppController controller;
  final VoidCallback onOpenEnvironments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading && controller.environments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset('assets/icon/app_icon.png', width: 48, height: 48,
                        errorBuilder: (_, __, ___) => Icon(Icons.layers, size: 48, color: theme.colorScheme.primary)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('K-Dual Space', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Multiple environments, one device', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (controller.error != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Could not load data: ${controller.error}', style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ),
              Row(
                children: [
                  Expanded(child: _Stat(icon: Icons.layers_outlined, label: 'Environments', value: '${controller.environments.length}')),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat(icon: Icons.apps_outlined, label: 'Cloned apps', value: '${controller.instanceCount}')),
                ],
              ),
              const SizedBox(height: 12),
              _Stat(icon: Icons.storage_outlined, label: 'Storage used', value: formatBytes(controller.totalStorage)),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: Icon(controller.engine.available ? Icons.check_circle_outline : Icons.info_outline,
                      color: controller.engine.available ? Colors.green : theme.colorScheme.tertiary),
                  title: Text(controller.engine.available ? 'Engine ready' : 'Engine not installed'),
                  subtitle: Text(controller.engine.message),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final name = await promptText(context,
                            title: 'New environment', hint: 'Environment name', action: 'Create');
                        if (name != null) await controller.createEnvironment(name);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create environment'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => showEngineRequired(context),
                icon: const Icon(Icons.download_outlined),
                label: const Text('Import application'),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Text('Environments', style: theme.textTheme.titleMedium)),
                  TextButton(onPressed: onOpenEnvironments, child: const Text('See all')),
                ],
              ),
              if (controller.environments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No environments yet. Create your first one.')),
                )
              else
                for (final env in controller.environments.reversed.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.layers_outlined),
                        title: Text(env.name),
                        subtitle: Text('${env.id}  |  ${formatBytes(controller.storageByEnv[env.id] ?? 0)}'),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(label, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
