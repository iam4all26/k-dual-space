import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/engine_service.dart';

/// An app's real icon on a raised 3D tile, optionally glowing in [glow].
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.packageName, required this.name, this.size = 52, this.glow});

  final String packageName;
  final String name;
  final double size;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);
    return FutureBuilder<Uint8List?>(
      future: EngineService.iconFor(packageName),
      builder: (context, snap) {
        final bytes = snap.data;
        final Widget face;
        if (bytes != null && bytes.isNotEmpty) {
          face = ClipRRect(
            borderRadius: radius,
            child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
          );
        } else {
          face = Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [KColors.violetLight.withValues(alpha: 0.7), KColors.violetDeep.withValues(alpha: 0.5)],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(fontSize: size * 0.4, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          );
        }
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: size * 0.22, offset: Offset(0, size * 0.1)),
              if (glow != null) BoxShadow(color: glow!.withValues(alpha: 0.55), blurRadius: size * 0.4),
            ],
          ),
          child: Stack(
            children: [
              face,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: size * 0.45,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(topLeft: radius.topLeft, topRight: radius.topRight),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
