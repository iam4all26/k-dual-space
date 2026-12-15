import 'package:flutter/material.dart';

import '../../core/app_controller.dart';
import '../../core/theme.dart';
import '../../widgets/color_picker.dart';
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
    final notice = widget.controller.gmsNotice;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    if (notice != null) messenger.showSnackBar(SnackBar(content: Text(notice), duration: const Duration(seconds: 8)));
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
            EnvColorGrid(selected: style, onSelect: (k) => setState(() => style = k)),
            const SizedBox(height: 20),
            const GlassCard(
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: KColors.gold),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Google Play Store and Google services are added automatically so you can sign in with a real Google account. They are copied from this phone, so this takes a moment.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: saving ? 'Creating and adding Google services...' : 'Create Now', onPressed: saving ? null : _create),
          ],
        ),
      ),
    );
  }
}
