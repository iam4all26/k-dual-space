import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';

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
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.apps_outlined, size: 64, color: KColors.violetLight),
                const SizedBox(height: 16),
                Text(
                  controller.instanceCount == 0
                      ? 'No virtual applications yet'
                      : '${controller.instanceCount} virtual applications',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Importing installed apps and APK files needs the virtualization engine, which is not installed in this build yet.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GradientButton(
                  label: 'Import installed app',
                  icon: Icons.phone_android,
                  onPressed: () => showEngineRequired(context),
                ),
                const SizedBox(height: 12),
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
