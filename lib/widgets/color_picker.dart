import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'kui.dart';

/// Grid of all 50 environment colours. Used on the create screen and in the colour dialog.
class EnvColorGrid extends StatelessWidget {
  const EnvColorGrid({super.key, required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in KColors.envPalette)
          GestureDetector(
            onTap: () => onSelect(c.key),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: selected == c.key ? Colors.white : Colors.transparent, width: 2),
              ),
              child: EnvBadge(styleKey: c.key, size: 40),
            ),
          ),
      ],
    );
  }
}

Future<String?> pickEnvColor(BuildContext context, String current) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Choose a colour', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            EnvColorGrid(selected: current, onSelect: (k) => Navigator.pop(ctx, k)),
          ],
        ),
      ),
    ),
  );
}
