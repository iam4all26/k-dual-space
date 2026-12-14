import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../widgets/env_tile.dart';
import '../../widgets/kui.dart';
import 'create_environment_screen.dart';
import 'environment_details_screen.dart';

class EnvironmentsScreen extends StatelessWidget {
  const EnvironmentsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading && controller.environments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Environments', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            if (controller.environments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text('No environments yet. Tap "Create Environment" to add one.', textAlign: TextAlign.center),
                ),
              )
            else
              for (final env in controller.environments)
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
        );
      },
    );
  }
}
