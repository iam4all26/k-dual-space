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
  bool copyGoogle = true;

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
    final problem = await widget.controller.createEnvironment(nameController.text, icon: style, addGoogle: copyGoogle);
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
            GlassCard(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: copyGoogle,
                onChanged: saving ? null : (v) => setState(() => copyGoogle = v),
                title: const Text('Copy Google apps from this phone'),
                subtitle: const Text(
                  'On: Play Store and Google services are copied from your phone. Off: the environment starts without them, so you can import your own Google APKs with the APK button.',
                ),
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: saving ? 'Creating...' : 'Create Now', onPressed: saving ? null : _create),
          ],
        ),
      ),
    );
  }
}
