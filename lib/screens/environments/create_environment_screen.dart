import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/kui.dart';

class CreateEnvironmentScreen extends StatefulWidget {
  const CreateEnvironmentScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CreateEnvironmentScreen> createState() => _CreateEnvironmentScreenState();
}

class _CreateEnvironmentScreenState extends State<CreateEnvironmentScreen> {
  late final TextEditingController nameController;
  String style = 'purple';
  bool saving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: 'Environment ${widget.controller.environments.length + 1}');
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (saving) return;
    setState(() => saving = true);
    final problem = await widget.controller.createEnvironment(nameController.text, icon: style);
    if (!mounted) return;
    if (problem != null) {
      setState(() => saving = false);
      showMessage(context, problem);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Create Environment')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: EnvBadge(styleKey: style, size: 96)),
            const SizedBox(height: 24),
            Text('Environment Name', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Environment name'),
            ),
            const SizedBox(height: 20),
            Text('Icon & Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final key in KColors.envStyles)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => setState(() => style = key),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: style == key ? Colors.white : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: EnvBadge(styleKey: key, size: 56),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const GlassCard(
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: KColors.gold),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can install Google services into an environment from its details screen after it is created.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: saving ? 'Creating...' : 'Create Now', onPressed: _create),
          ],
        ),
      ),
    );
  }
}
