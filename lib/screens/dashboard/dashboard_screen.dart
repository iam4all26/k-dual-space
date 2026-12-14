import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../widgets/env_tile.dart';
import '../../widgets/kui.dart';
import '../environments/create_environment_screen.dart';
import '../environments/environment_details_screen.dart';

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
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset('assets/icon/app_icon.png',
                        width: 40,
                        height: 40,
                        errorBuilder: (_, __, ___) => const Icon(Icons.layers, size: 40, color: KColors.violetLight)),
                  ),
                  const SizedBox(width: 12),
                  Text('K-Dual Space', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF3B1D7A), Color(0xFF1E0F3D)],
                  ),
                  border: Border.all(color: KColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Multiple Spaces,\nIndependent Apps',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: Colors.white)),
                          const SizedBox(height: 8),
                          Text('Run the same app multiple times in independent environments.',
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Image.asset('assets/icon/app_icon.png',
                        width: 96,
                        height: 96,
                        errorBuilder: (_, __, ___) => const SizedBox(width: 96, height: 96)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (controller.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Text('Could not load data: ${controller.error}', style: TextStyle(color: theme.colorScheme.error)),
                  ),
                ),
              Row(
                children: [
                  Expanded(child: _Stat(icon: Icons.layers, color: KColors.violet, label: 'Environments', value: '${controller.environments.length}')),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat(icon: Icons.apps, color: KColors.blue, label: 'Installed Apps', value: '${controller.instanceCount}')),
                ],
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Row(
                  children: [
                    const Icon(Icons.storage_outlined, color: KColors.violetLight),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Storage Usage', style: theme.textTheme.titleSmall)),
                    Text(formatBytes(controller.totalStorage), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                child: Row(
                  children: [
                    Icon(controller.engine.available ? Icons.check_circle_outline : Icons.info_outline,
                        color: controller.engine.available ? Colors.greenAccent : KColors.gold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(controller.engine.available ? 'Engine ready' : 'Engine not installed',
                              style: theme.textTheme.titleSmall),
                          Text(controller.engine.message, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Text('Your Environments', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
                  TextButton(onPressed: onOpenEnvironments, child: const Text('See All')),
                ],
              ),
              const SizedBox(height: 8),
              if (controller.environments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('No environments yet. Create your first one.')),
                )
              else
                for (final env in controller.environments.reversed.take(3))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EnvTile(
                      env: env,
                      controller: controller,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => EnvironmentDetailsScreen(controller: controller, envId: env.id),
                      )),
                    ),
                  ),
              const SizedBox(height: 12),
              GradientButton(
                label: 'Create Environment',
                icon: Icons.add,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => CreateEnvironmentScreen(controller: controller)),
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
  const _Stat({required this.icon, required this.color, required this.label, required this.value});

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                Text(label, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
