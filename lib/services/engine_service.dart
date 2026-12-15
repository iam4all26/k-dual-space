import 'dart:typed_data';

import 'package:flutter/services.dart';

class EngineStatus {
  const EngineStatus({required this.available, required this.message});

  final bool available;
  final String message;

  static const EngineStatus unknown =
      EngineStatus(available: false, message: 'Not checked yet.');
}

class HostApp {
  const HostApp({required this.name, required this.packageName, this.version});

  final String name;
  final String packageName;
  final String? version;
}

class InstallOutcome {
  const InstallOutcome({
    required this.success,
    required this.message,
    this.packageName = '',
    this.name = '',
    this.version,
    this.cancelled = false,
  });

  final bool success;
  final bool cancelled;
  final String message;
  final String packageName;
  final String name;
  final String? version;

  factory InstallOutcome.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return const InstallOutcome(success: false, message: 'No response from the engine.');
    if (m['cancelled'] == true) {
      return const InstallOutcome(success: false, message: 'Cancelled.', cancelled: true);
    }
    return InstallOutcome(
      success: m['success'] == true,
      message: (m['message'] as String?) ?? '',
      packageName: (m['packageName'] as String?) ?? '',
      name: (m['name'] as String?) ?? '',
      version: m['version'] as String?,
    );
  }
}

class GmsInfo {
  const GmsInfo({required this.supported, required this.installed});

  final bool supported;
  final bool installed;
}

/// Flutter side of the native bridge (spec section 4.2). The Kotlin side is
/// android/app/src/main/kotlin/com/kainuwa/dualspace/bridge/EngineBridge.kt.
class EngineService {
  static const MethodChannel _channel = MethodChannel('com.kainuwa.kdual/engine');

  static final Map<String, Future<Uint8List?>> _icons = {};

  /// App icon PNG bytes (cached). Returns null when no icon is available.
  static Future<Uint8List?> iconFor(String packageName) =>
      _icons.putIfAbsent(packageName, () => _loadIcon(packageName));

  static void clearIconCache(String packageName) => _icons.remove(packageName);

  static Future<Uint8List?> _loadIcon(String packageName) async {
    try {
      return await _channel.invokeMethod<Uint8List>('getAppIcon', {'packageName': packageName});
    } catch (_) {
      return null;
    }
  }

  Future<EngineStatus> status() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getStatus');
      final ready = result?['ready'] == true;
      final message = (result?['message'] as String?) ?? (ready ? 'Engine ready.' : 'Engine not ready.');
      return EngineStatus(available: ready, message: message);
    } on MissingPluginException {
      return const EngineStatus(
        available: false,
        message: 'No virtualization engine is installed in this build.',
      );
    } on PlatformException catch (e) {
      return EngineStatus(available: false, message: e.message ?? 'Engine error.');
    }
  }

  Future<bool> createUser(int userId) async => await _bool('createUser', {'userId': userId});

  Future<bool> deleteUser(int userId) async => await _bool('deleteUser', {'userId': userId});

  Future<List<HostApp>> listHostApps() async {
    final raw = await _channel.invokeListMethod<Map<dynamic, dynamic>>('listHostApps') ?? [];
    return raw
        .map((m) => HostApp(
              name: (m['name'] as String?) ?? '',
              packageName: (m['packageName'] as String?) ?? '',
              version: m['version'] as String?,
            ))
        .toList();
  }

  Future<InstallOutcome> installHostApp(String packageName, int userId) async {
    return _install('installHostApp', {'packageName': packageName, 'userId': userId});
  }

  Future<InstallOutcome> importApk(int userId) async {
    return _install('importApk', {'userId': userId});
  }

  Future<bool> launchApp(String packageName, int userId) async =>
      await _bool('launchApp', {'packageName': packageName, 'userId': userId});

  Future<bool> stopApp(String packageName, int userId) async =>
      await _bool('stopApp', {'packageName': packageName, 'userId': userId});

  Future<bool> clearAppData(String packageName, int userId) async =>
      await _bool('clearAppData', {'packageName': packageName, 'userId': userId});

  Future<bool> uninstallApp(String packageName, int userId) async =>
      await _bool('uninstallApp', {'packageName': packageName, 'userId': userId});

  Future<GmsInfo> gmsInfo(int userId) async {
    try {
      final m = await _channel.invokeMapMethod<String, dynamic>('gmsInfo', {'userId': userId});
      return GmsInfo(supported: m?['supported'] == true, installed: m?['installed'] == true);
    } on PlatformException {
      return const GmsInfo(supported: false, installed: false);
    } on MissingPluginException {
      return const GmsInfo(supported: false, installed: false);
    }
  }

  Future<List<Map<String, dynamic>>> googleCheck(int userId) async {
    try {
      final l = await _channel.invokeListMethod<Map>('googleCheck', {'userId': userId});
      return [for (final m in l ?? <Map>[]) Map<String, dynamic>.from(m)];
    } catch (_) {
      return [];
    }
  }

  Future<String> captureLog(int userId) async {
    try {
      return (await _channel.invokeMethod<String>('captureLog', {'userId': userId})) ?? '';
    } catch (e) {
      return 'Could not read the log: $e';
    }
  }

  Future<bool> uninstallGms(int userId) => _bool('uninstallGms', {'userId': userId});

  Future<InstallOutcome> installGms(int userId) async => _install('installGms', {'userId': userId});

  Future<bool> _bool(String method, Map<String, Object?> args) async {
    try {
      return (await _channel.invokeMethod<bool>(method, args)) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<InstallOutcome> _install(String method, Map<String, Object?> args) async {
    try {
      final m = await _channel.invokeMapMethod<dynamic, dynamic>(method, args);
      return InstallOutcome.fromMap(m);
    } on PlatformException catch (e) {
      return InstallOutcome(success: false, message: e.message ?? 'Engine error.');
    } on MissingPluginException {
      return const InstallOutcome(success: false, message: 'No engine in this build.');
    }
  }
}
