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
        final apps = controller.instances;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Apps', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            if (!controller.engine.available)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: KColors.gold),
                      const SizedBox(width: 12),
                      Expanded(child: Text(controller.engine.message)),
                    ],
                  ),
                ),
              ),
            if (apps.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'No apps yet. Open an environment and import an installed app or an APK file.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              for (final app in apps)
                Builder(builder: (context) {
                  final env = controller.envById(app.environmentId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                      onTap: () async {
                        final ok = await controller.launch(app);
                        if (!ok && context.mounted) showMessage(context, 'Could not open ${app.name}.');
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: KColors.forEnv(env?.icon ?? 'purple').withValues(alpha: 0.3),
                            child: Text(app.name.isEmpty ? '?' : app.name[0].toUpperCase()),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(app.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                Text(env?.name ?? app.environmentId,
                                    maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          const Icon(Icons.play_arrow_rounded),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  );
                }),
          ],
        );
      },
    );
  }
}
