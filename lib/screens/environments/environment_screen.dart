import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../models/app_instance.dart';
import '../../models/environment.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';
import '../imports/import_host_app_screen.dart';
import 'environment_details_screen.dart';

/// The inside of an environment: a grid of its apps. Info and settings live behind the info button.
class EnvironmentScreen extends StatefulWidget {
  const EnvironmentScreen({super.key, required this.controller, required this.envId});

  final AppController controller;
  final String envId;

  @override
  State<EnvironmentScreen> createState() => _EnvironmentScreenState();
}

class _EnvironmentScreenState extends State<EnvironmentScreen> {
  String query = '';

  @override
  void initState() {
    super.initState();
    final env = widget.controller.envById(widget.envId);
    if (env != null) widget.controller.syncGoogleApps(env);
  }

  Future<void> _launch(AppInstance app) async {
    final ok = await widget.controller.launch(app);
    if (!ok && mounted) showMessage(context, 'Could not open ${app.name}.');
  }

  void _appMenu(Environment env, AppInstance app) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(app.name, style: const TextStyle(fontWeight: FontWeight.w700))),
            ListTile(
              leading: const Icon(Icons.stop_circle_outlined),
              title: const Text('Stop'),
              onTap: () async {
                Navigator.pop(ctx);
                await widget.controller.stopApp(app);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cleaning_services_outlined),
              title: const Text('Clear data'),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await confirmAction(context,
                    title: 'Clear data?',
                    message: 'This erases ${app.name} data inside ${env.name} only.',
                    action: 'Clear');
                if (ok) await widget.controller.clearAppData(app);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: KColors.danger),
              title: const Text('Remove', style: TextStyle(color: KColors.danger)),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await confirmAction(context,
                    title: 'Remove ${app.name}?',
                    message: 'This removes the app and its data from ${env.name} only.',
                    action: 'Remove');
                if (ok) await widget.controller.uninstallApp(app);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addInstalled(Environment env) {
    if (!widget.controller.engine.available) {
      showEngineRequired(context);
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ImportHostAppScreen(controller: widget.controller, envId: env.id),
    ));
  }

  Future<void> _addApk(Environment env) async {
    if (!widget.controller.engine.available) {
      showEngineRequired(context);
      return;
    }
    final outcome = await widget.controller.importApk(env);
    if (!mounted) return;
    showInstallOutcome(context, outcome, 'App added to ${env.name}.');
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final env = c.envById(widget.envId);
        if (env == null) {
          return KBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(),
              body: const Center(child: Text('This environment no longer exists.')),
            ),
          );
        }
        final apps = c
            .instancesOf(env.id)
            .where((a) => query.isEmpty || a.name.toLowerCase().contains(query))
            .toList();
        return KBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Row(
                children: [
                  EnvBadge(styleKey: env.icon, size: 32),
                  const SizedBox(width: 10),
                  Flexible(child: Text(env.name, overflow: TextOverflow.ellipsis)),
                ],
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => _addApk(env),
                  icon: const Icon(Icons.android, size: 18),
                  label: const Text('APK', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                IconButton(
                  tooltip: 'Environment info',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => EnvironmentDetailsScreen(controller: c, envId: env.id),
                  )),
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Search apps in this space...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 18,
                      crossAxisSpacing: 6,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: apps.length + 1,
                    itemBuilder: (context, i) {
                      if (i == apps.length) return _AddTile(onTap: () => _addInstalled(env));
                      final app = apps[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _launch(app),
                        onLongPress: () => _appMenu(env, app),
                        child: Column(
                          children: [
                            AppIcon(packageName: app.packageName, name: app.name, size: 60, glow: KColors.forEnv(env.icon)),
                            const SizedBox(height: 6),
                            Text(app.name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [KColors.violetLight.withValues(alpha: 0.45), KColors.violetDeep.withValues(alpha: 0.25)],
              ),
              borderRadius: BorderRadius.circular(60 * 0.24),
              border: Border.all(color: KColors.violetLight.withValues(alpha: 0.7)),
              boxShadow: [
                BoxShadow(color: KColors.violet.withValues(alpha: 0.5), blurRadius: 16),
                BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4)),
              ],
            ),
            child: const Icon(Icons.add, size: 30),
          ),
          const SizedBox(height: 6),
          Text('Add', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
