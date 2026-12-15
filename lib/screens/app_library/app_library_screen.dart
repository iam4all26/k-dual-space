import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../models/environment.dart';
import '../../services/engine_service.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';

/// Apps installed on this phone. Tap one to choose which environments to clone it into.
class AppLibraryScreen extends StatefulWidget {
  const AppLibraryScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<AppLibraryScreen> createState() => _AppLibraryScreenState();
}

class _AppLibraryScreenState extends State<AppLibraryScreen> {
  String query = '';

  bool _requested = false;

  void _ensureLoaded() {
    final c = widget.controller;
    if (_requested || !c.engine.available || c.hostAppsLoaded) return;
    _requested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => c.loadHostApps());
  }

  Future<void> _pick(HostApp app) async {
    final c = widget.controller;
    if (!c.engine.available) {
      showEngineRequired(context);
      return;
    }
    if (c.environments.isEmpty) {
      showMessage(context, 'Create an environment first.');
      return;
    }
    final chosen = await showModalBottomSheet<List<Environment>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CloneSheet(controller: c, app: app),
    );
    if (chosen == null || chosen.isEmpty || !mounted) return;
    var ok = 0;
    final failed = <String>[];
    for (final env in chosen) {
      final outcome = await runWithProgress(context, 'Cloning ${app.name} into ${env.name}...', () => c.installHostApp(env, app));
      if (outcome.cancelled) continue;
      if (outcome.success) {
        ok++;
      } else {
        failed.add('${env.name}${outcome.message.isEmpty ? '' : ' (${outcome.message})'}');
      }
      if (!mounted) return;
    }
    if (!mounted) return;
    if (failed.isEmpty) {
      showMessage(context, '${app.name} cloned into $ok environment${ok == 1 ? '' : 's'}.');
    } else {
      showMessage(context, '${app.name}: $ok done, failed in ${failed.join(', ')}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        _ensureLoaded();
        final shown = c.hostApps
            .where((a) => query.isEmpty || a.name.toLowerCase().contains(query) || a.packageName.toLowerCase().contains(query))
            .toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Phone Apps', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh),
                    onPressed: c.engine.available ? () => c.loadHostApps(force: true) : null,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
                decoration: const InputDecoration(hintText: 'Search phone apps...', prefixIcon: Icon(Icons.search)),
              ),
            ),
            if (!c.engine.available)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: KColors.gold),
                      const SizedBox(width: 12),
                      Expanded(child: Text(c.engine.message)),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: !c.hostAppsLoaded && c.engine.available
                  ? const Center(child: CircularProgressIndicator())
                  : shown.isEmpty
                      ? const Center(child: Text('No apps found.'))
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 6,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: shown.length,
                          itemBuilder: (context, i) {
                            final app = shown[i];
                            return InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _pick(app),
                              child: Column(
                                children: [
                                  AppIcon(packageName: app.packageName, name: app.name, size: 60, glow: KColors.violet),
                                  const SizedBox(height: 6),
                                  Text(app.name,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _CloneSheet extends StatefulWidget {
  const _CloneSheet({required this.controller, required this.app});

  final AppController controller;
  final HostApp app;

  @override
  State<_CloneSheet> createState() => _CloneSheetState();
}

class _CloneSheetState extends State<_CloneSheet> {
  final Set<String> selected = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final theme = Theme.of(context);
    final already = <String>{
      for (final i in c.instances)
        if (i.packageName == widget.app.packageName) i.environmentId,
    };
    final free = c.environments.where((e) => !already.contains(e.id)).toList();
    final allSelected = free.isNotEmpty && selected.length == free.length;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  AppIcon(packageName: widget.app.packageName, name: widget.app.name, size: 46),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.app.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Clone into which environments?', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (free.length > 1)
                    TextButton(
                      onPressed: () => setState(() {
                        if (allSelected) {
                          selected.clear();
                        } else {
                          selected
                            ..clear()
                            ..addAll(free.map((e) => e.id));
                        }
                      }),
                      child: Text(allSelected ? 'Clear' : 'Select all'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final env in c.environments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          glow: selected.contains(env.id) ? KColors.forEnv(env.icon) : null,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          onTap: already.contains(env.id)
                              ? null
                              : () => setState(() {
                                    if (!selected.remove(env.id)) selected.add(env.id);
                                  }),
                          child: Row(
                            children: [
                              EnvBadge(styleKey: env.icon, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(env.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    if (already.contains(env.id)) Text('Already added', style: theme.textTheme.bodySmall),
                                  ],
                                ),
                              ),
                              Icon(
                                already.contains(env.id)
                                    ? Icons.check_circle
                                    : (selected.contains(env.id) ? Icons.check_box : Icons.check_box_outline_blank),
                                color: already.contains(env.id) ? Colors.greenAccent : KColors.violetLight,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              GradientButton(
                label: selected.isEmpty ? 'Choose environments' : 'Clone into ${selected.length}',
                icon: Icons.copy_all,
                onPressed: selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, c.environments.where((e) => selected.contains(e.id)).toList()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
