import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../models/app_instance.dart';
import '../../models/environment.dart';
import '../../widgets/app_icon.dart';
import '../../services/engine_service.dart';
import '../../widgets/color_picker.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';
import '../imports/import_host_app_screen.dart';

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

  Future<void> _launch(BuildContext context, AppInstance app) async {
    final ok = await controller.launch(app);
    if (!ok && context.mounted) showMessage(context, 'Could not open ${app.name}.');
  }

  Future<void> _importApk(BuildContext context, Environment env) async {
    final outcome = await controller.importApk(env);
    if (!context.mounted) return;
    showInstallOutcome(context, outcome, 'App added to ${env.name}.');
  }

  Future<void> _installGms(BuildContext context, Environment env) async {
    final info = await controller.gmsInfo(env);
    if (!context.mounted) return;
    if (!info.supported) {
      showMessage(context, 'Google services are not available on this phone.');
      return;
    }
    if (info.installed) {
      showMessage(context, 'Google services are already installed in this environment.');
      return;
    }
    final ok = await confirmAction(
      context,
      title: 'Install Google services?',
      message: 'This copies the Google apps from your phone into ${env.name}. Sign-in may not work on every phone.',
      action: 'Install',
    );
    if (!ok || !context.mounted) return;
    final outcome = await runWithProgress(context, 'Installing Google services...', () => controller.installGms(env));
    if (!context.mounted) return;
    showInstallOutcome(context, outcome, 'Google services installed.');
  }

  Widget _body(BuildContext context, Environment env) {
    final theme = Theme.of(context);
    final apps = controller.instancesOf(env.id);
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
                  Text('${env.id}  |  $size', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Apps', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (apps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('No apps in this environment yet.'),
          )
        else
          for (final app in apps)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                onTap: () => _launch(context, app),
                child: Row(
                  children: [
                    AppIcon(packageName: app.packageName, name: app.name, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(app.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(app.packageName,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _launch(context, app),
                      icon: const Icon(Icons.play_arrow_rounded),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (a) async {
                        if (a == 'stop') {
                          await controller.stopApp(app);
                        } else if (a == 'clear') {
                          final ok = await confirmAction(context,
                              title: 'Clear data?',
                              message: 'This erases ${app.name} data inside ${env.name} only.',
                              action: 'Clear');
                          if (ok) await controller.clearAppData(app);
                        } else if (a == 'remove') {
                          final ok = await confirmAction(context,
                              title: 'Remove ${app.name}?',
                              message: 'This removes the app and its data from ${env.name} only.',
                              action: 'Remove');
                          if (ok) await controller.uninstallApp(app);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'stop', child: Text('Stop')),
                        PopupMenuItem(value: 'clear', child: Text('Clear data')),
                        PopupMenuItem(value: 'remove', child: Text('Remove')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 8),
        GradientButton(
          label: 'Import installed app',
          icon: Icons.phone_android,
          onPressed: () {
            if (!controller.engine.available) return showEngineRequired(context);
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ImportHostAppScreen(controller: controller, envId: env.id),
            ));
          },
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            if (!controller.engine.available) return showEngineRequired(context);
            _importApk(context, env);
          },
          icon: const Icon(Icons.folder_open_outlined),
          label: const Text('Import APK file'),
        ),
        const SizedBox(height: 20),
        _Row(icon: Icons.storage_outlined, title: 'Storage Usage', trailing: Text(size)),
        _Row(
          icon: Icons.account_circle_outlined,
          title: 'Google Services',
          trailing: FutureBuilder<GmsInfo>(
            future: controller.gmsInfo(env),
            builder: (context, snap) {
              final info = snap.data;
              if (info == null) return const Text('...');
              if (!info.supported) return const Text('Not on phone');
              return Text(info.installed ? 'Installed' : 'Not installed');
            },
          ),
          onTap: () {
            if (!controller.engine.available) return showEngineRequired(context);
            _installGms(context, env);
          },
        ),
        _Row(
          icon: Icons.bug_report_outlined,
          title: 'Google diagnostics',
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            if (!controller.engine.available) return showEngineRequired(context);
            final rows = await runWithProgress(context, 'Checking...', () => controller.googleCheck(env));
            if (!context.mounted) return;
            final text = rows.isEmpty
                ? 'No data.'
                : rows
                    .map((r) =>
                        '${r['package']}\n  phone: ${r['hostVersion'] ?? 'missing'}  splits: ${r['splits']}  enabled: ${r['hostEnabled']}\n  in this environment: ${r['inEnv']}')
                    .join('\n\n');
            final redo = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Google diagnostics'),
                content: SingleChildScrollView(child: SelectableText(text, style: const TextStyle(fontSize: 12))),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Close')),
                  TextButton(
                    onPressed: () async {
                      final log = await controller.captureLog(env);
                      await Clipboard.setData(ClipboardData(text: log));
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('Log copied (${log.isEmpty ? 0 : log.split('\n').length} lines). Paste it into the chat.')),
                        );
                      }
                    },
                    child: const Text('Copy log'),
                  ),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reinstall Google')),
                ],
              ),
            );
            if (redo == true && context.mounted) {
              final o = await runWithProgress(context, 'Reinstalling Google services...', () => controller.reinstallGms(env));
              if (context.mounted) showInstallOutcome(context, o, 'Google services reinstalled.');
            }
          },
        ),
        _Row(
          icon: Icons.palette_outlined,
          title: 'Change Icon & Color',
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final next = await pickEnvColor(context, env.icon);
            if (next != null) await controller.setEnvironmentIcon(env, next);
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
            if (context.mounted) showMessage(context, 'Cache cleared.');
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
              message: 'This removes the environment, its apps and everything stored in it. Other environments are not affected.',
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
            DefaultTextStyle.merge(
              style: TextStyle(color: color),
              child: IconTheme.merge(data: IconThemeData(color: color), child: trailing),
            ),
          ],
        ),
      ),
    );
  }
}
