import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../models/environment.dart';
import '../../services/engine_service.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';

class ImportHostAppScreen extends StatefulWidget {
  const ImportHostAppScreen({super.key, required this.controller, required this.envId});

  final AppController controller;
  final String envId;

  @override
  State<ImportHostAppScreen> createState() => _ImportHostAppScreenState();
}

class _ImportHostAppScreenState extends State<ImportHostAppScreen> {
  List<HostApp> apps = [];
  bool loading = true;
  String? error;
  String query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await widget.controller.listHostApps();
      if (mounted) setState(() => apps = list);
    } catch (e) {
      if (mounted) setState(() => error = 'Could not read the installed apps: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _install(Environment env, HostApp app) async {
    final outcome = await runWithProgress(
      context,
      'Adding ${app.name}...',
      () => widget.controller.installHostApp(env, app),
    );
    if (!mounted) return;
    showInstallOutcome(context, outcome, '${app.name} added to ${env.name}.');
  }

  @override
  Widget build(BuildContext context) {
    return KBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Import installed app')),
        body: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final env = widget.controller.envById(widget.envId);
            if (env == null) return const Center(child: Text('This environment no longer exists.'));
            final already = widget.controller.instancesOf(env.id).map((i) => i.packageName).toSet();
            final shown = apps
                .where((a) =>
                    query.isEmpty ||
                    a.name.toLowerCase().contains(query) ||
                    a.packageName.toLowerCase().contains(query))
                .toList();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Search apps',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : error != null
                          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error!)))
                          : shown.isEmpty
                              ? const Center(child: Text('No apps found.'))
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  itemCount: shown.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                                  itemBuilder: (context, i) {
                                    final app = shown[i];
                                    final added = already.contains(app.packageName);
                                    return GlassCard(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      onTap: added ? null : () => _install(env, app),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: KColors.violet.withValues(alpha: 0.3),
                                            child: Text(app.name.isEmpty ? '?' : app.name[0].toUpperCase()),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(app.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                                                Text(app.packageName,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.bodySmall),
                                              ],
                                            ),
                                          ),
                                          Icon(added ? Icons.check_circle : Icons.add_circle_outline,
                                              color: added ? Colors.greenAccent : KColors.violetLight),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
