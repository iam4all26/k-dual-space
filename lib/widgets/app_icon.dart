import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/engine_service.dart';

/// Shows an app's real icon, or a letter tile while the icon is missing.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.packageName, required this.name, this.size = 52});

  final String packageName;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);
    return FutureBuilder<Uint8List?>(
      future: EngineService.iconFor(packageName),
      builder: (context, snap) {
        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          return ClipRRect(
            borderRadius: radius,
            child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
          );
        }
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: KColors.violet.withValues(alpha: 0.3), borderRadius: radius),
          alignment: Alignment.center,
          child: Text(
            name.isEmpty ? '?' : name[0].toUpperCase(),
            style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}
