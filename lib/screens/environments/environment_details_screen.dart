import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../models/environment.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';

class EnvironmentDetailsScreen extends StatelessWidget {
  const EnvironmentDetailsScreen({super.key, required this.controller, required this.envId});

  final AppController controller;
  final String envId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final env = controller.envById(envId);
        return KBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(title: Text(env == null ? 'Environment' : '${env.name} Details')),
            body: env == null
                ? const Center(child: Text('This environment no longer exists.'))
                : _body(context, env),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, Environment env) {
    final theme = Theme.of(context);
    final apps = controller.appsByEnv[env.id] ?? 0;
    final size = formatBytes(controller.storageByEnv[env.id] ?? 0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            EnvBadge(styleKey: env.icon, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(env.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text(env.id, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _Row(
          icon: Icons.play_arrow_rounded,
          title: 'Launch Environment',
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showEngineRequired(context),
        ),
        _Row(icon: Icons.apps, title: 'Installed Apps', trailing: Text('$apps apps')),
        _Row(icon: Icons.storage_outlined, title: 'Storage Usage', trailing: Text(size)),
        _Row(
          icon: Icons.account_circle_outlined,
          title: 'Google Account',
          trailing: const Text('Needs engine'),
          onTap: () => showEngineRequired(context),
        ),
        _Row(
          icon: Icons.backup_outlined,
          title: 'Backup & Restore',
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showEngineRequired(context),
        ),
        _Row(
          icon: Icons.palette_outlined,
          title: 'Change Icon & Color',
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final next = KColors.envStyles[(KColors.envStyles.indexOf(env.icon) + 1) % KColors.envStyles.length];
            await controller.setEnvironmentIcon(env, next);
          },
        ),
        _Row(
          icon: Icons.edit_outlined,
          title: 'Rename',
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final name = await promptText(context, title: 'Rename environment', initial: env.name);
            if (name != null && name.trim().isNotEmpty) await controller.renameEnvironment(env, name);
          },
        ),
        _Row(
          icon: Icons.cleaning_services_outlined,
          title: 'Clear Cache',
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await controller.clearCache(env);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared.')));
            }
          },
        ),
        _Row(
          icon: Icons.delete_outline,
          title: 'Delete Environment',
          danger: true,
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final ok = await confirmAction(
              context,
              title: 'Delete ${env.name}?',
              message: 'This removes the environment and everything stored in it. Other environments are not affected.',
            );
            if (ok) {
              await controller.deleteEnvironment(env);
              if (context.mounted) Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.trailing, this.onTap, this.danger = false});

  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? KColors.danger : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color ?? KColors.violetLight),
            const SizedBox(width: 14),
            Expanded(child: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color))),
            DefaultTextStyle.merge(style: TextStyle(color: color), child: IconTheme.merge(data: IconThemeData(color: color), child: trailing)),
          ],
        ),
      ),
    );
  }
}
