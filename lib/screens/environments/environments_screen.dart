import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../models/environment.dart';
import '../../widgets/dialogs.dart';

class EnvironmentsScreen extends StatelessWidget {
  const EnvironmentsScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _create(BuildContext context) async {
    final name = await promptText(context, title: 'New environment', hint: 'Environment name', action: 'Create');
    if (name != null) await controller.createEnvironment(name);
  }

  Future<void> _onAction(BuildContext context, String action, Environment env) async {
    switch (action) {
      case 'open':
        showEngineRequired(context);
        break;
      case 'rename':
        final name = await promptText(context, title: 'Rename environment', initial: env.name);
        if (name != null && name.trim().isNotEmpty) await controller.renameEnvironment(env, name);
        break;
      case 'cache':
        await controller.clearCache(env);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared.')));
        }
        break;
      case 'delete':
        final ok = await confirmAction(
          context,
          title: 'Delete ${env.name}?',
          message: 'This removes the environment and everything stored in it. Other environments are not affected.',
        );
        if (ok) await controller.deleteEnvironment(env);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _create(context),
            icon: const Icon(Icons.add),
            label: const Text('New environment'),
          ),
          body: controller.loading && controller.environments.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : controller.environments.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No environments yet. Tap "New environment" to create one.',
                            textAlign: TextAlign.center),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      itemCount: controller.environments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final env = controller.environments[i];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                            leading: const Icon(Icons.layers_outlined),
                            title: Text(env.name),
                            subtitle: Text(
                                '${env.id}  |  ${env.status}  |  ${formatBytes(controller.storageByEnv[env.id] ?? 0)}'),
                            onTap: () => showEngineRequired(context),
                            trailing: PopupMenuButton<String>(
                              onSelected: (a) => _onAction(context, a, env),
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'open', child: Text('Open')),
                                PopupMenuItem(value: 'rename', child: Text('Rename')),
                                PopupMenuItem(value: 'cache', child: Text('Clear cache')),
                                PopupMenuItem(value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}
