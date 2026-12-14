import 'package:flutter/services.dart';

class EngineStatus {
  const EngineStatus({required this.available, required this.message});

  final bool available;
  final String message;

  static const EngineStatus unknown =
      EngineStatus(available: false, message: 'Not checked yet.');
}

/// Flutter side of the native bridge (spec section 4.2).
/// The Kotlin adapter and the virtualization engine are not part of this build,
/// so every call falls back to "engine not available".
class EngineService {
  static const MethodChannel _channel = MethodChannel('com.kainuwa.kdual/engine');

  Future<EngineStatus> status() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getStatus');
      final ready = result?['ready'] == true;
      final message = (result?['message'] as String?) ?? (ready ? 'Engine ready.' : 'Engine not ready.');
      return EngineStatus(available: ready, message: message);
    } on MissingPluginException {
      return const EngineStatus(
        available: false,
        message: 'No virtualization engine is installed in this build yet.',
      );
    } on PlatformException catch (e) {
      return EngineStatus(available: false, message: e.message ?? 'Engine error.');
    }
  }
}
