import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../widgets/dialogs.dart';

class AppLibraryScreen extends StatelessWidget {
  const AppLibraryScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.apps_outlined, size: 56, color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  controller.instanceCount == 0
                      ? 'No virtual applications yet'
                      : '${controller.instanceCount} virtual applications',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Importing installed apps and APK files needs the virtualization engine, which is not installed in this build yet.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => showEngineRequired(context),
                  icon: const Icon(Icons.phone_android),
                  label: const Text('Import installed app'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => showEngineRequired(context),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Import APK file'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
