import 'package:flutter/material.dart';

import '../models/app_instance.dart';
import '../models/environment.dart';
import '../services/engine_service.dart';
import '../services/environment_service.dart';

class AppController extends ChangeNotifier {
  final EnvironmentService _envService = EnvironmentService();
  final EngineService _engine = EngineService();

  List<Environment> environments = [];
  List<AppInstance> instances = [];
  Map<String, int> storageByEnv = {};
  Map<String, int> appsByEnv = {};
  EngineStatus engine = EngineStatus.unknown;
  ThemeMode themeMode = ThemeMode.dark;
  bool loading = true;
  String? error;
  String? gmsNotice;
  List<HostApp> hostApps = [];
  bool hostAppsLoaded = false;

  int get instanceCount => instances.length;
  int get totalStorage => storageByEnv.values.fold(0, (a, b) => a + b);

  Environment? envById(String id) {
    for (final e in environments) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<AppInstance> instancesOf(String envId) => instances.where((i) => i.environmentId == envId).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      environments = await _envService.list();
      instances = await _envService.allInstances();
      final counts = <String, int>{};
      for (final i in instances) {
        counts[i.environmentId] = (counts[i.environmentId] ?? 0) + 1;
      }
      appsByEnv = counts;
      final usage = <String, int>{};
      for (final env in environments) {
        usage[env.id] = await _envService.storageUsage(env);
      }
      storageByEnv = usage;
      engine = await _engine.status();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refreshEngine() async {
    engine = await _engine.status();
    notifyListeners();
  }

  /// Returns an error message, or null on success.
  Future<String?> createEnvironment(String name, {String icon = 'purple', bool addGoogle = true}) async {
    gmsNotice = null;
    final env = await _envService.create(name, icon: icon);
    String? problem;
    if (engine.available) {
      final ok = await _engine.createUser(env.userId);
      if (!ok) {
        await _envService.delete(env);
        problem = 'The engine could not create this environment.';
      } else {
        if (addGoogle) gmsNotice = await _setupGoogle(env);
      }
    }
    await load();
    return problem;
  }

  /// Installs Google services (Play Store, Play services, Services Framework)
  /// into a new environment. They are copied from this phone, so the phone must have them.
  Future<String?> _setupGoogle(Environment env) async {
    try {
      final info = await _engine.gmsInfo(env.userId);
      if (!info.supported) {
        return 'Google services are not installed on this phone, so none could be added to ${env.name}.';
      }
      if (!info.installed) {
        var r = await _engine.installGms(env.userId);
        var now = await _engine.gmsInfo(env.userId);
        if (!r.success || !now.installed) {
          // One retry: the first attempt can run before the new environment is ready.
          await _engine.uninstallGms(env.userId);
          await Future<void>.delayed(const Duration(seconds: 2));
          r = await _engine.installGms(env.userId);
          now = await _engine.gmsInfo(env.userId);
        }
        if (!r.success || !now.installed) {
          return 'Google services could not be added${r.message.isEmpty ? '' : ': ${r.message}'}. Open the environment info, then Google diagnostics, and tap Reinstall Google.';
        }
      }
      await syncGoogleApps(env);
      return null;
    } catch (e) {
      return 'Google services could not be added: $e';
    }
  }

  /// Makes the Play Store appear in the environment's app grid when Google services exist there.
  Future<void> syncGoogleApps(Environment env) async {
    try {
      const pkg = 'com.android.vending';
      if (instances.any((i) => i.environmentId == env.id && i.packageName == pkg)) return;
      final info = await _engine.gmsInfo(env.userId);
      if (!info.installed) return;
      await _envService.recordInstall(
        environmentId: env.id,
        packageName: pkg,
        name: 'Play Store',
        version: null,
        source: 'google',
      );
      await load();
    } catch (_) {}
  }

  Future<void> loadHostApps({bool force = false}) async {
    if (hostAppsLoaded && !force) return;
    try {
      hostApps = await _engine.listHostApps();
    } catch (_) {
      hostApps = [];
    }
    hostAppsLoaded = true;
    notifyListeners();
  }

  Future<void> renameEnvironment(Environment env, String name) async {
    await _envService.rename(env, name);
    await load();
  }

  Future<void> setEnvironmentIcon(Environment env, String icon) async {
    await _envService.setIcon(env, icon);
    await load();
  }

  Future<void> deleteEnvironment(Environment env) async {
    if (engine.available) await _engine.deleteUser(env.userId);
    await _envService.delete(env);
    await load();
  }

  Future<void> clearCache(Environment env) async {
    await _envService.clearCache(env);
    await load();
  }

  Future<void> clearAllCaches() async {
    for (final env in environments) {
      await _envService.clearCache(env);
    }
    await load();
  }

  Future<List<HostApp>> listHostApps() => _engine.listHostApps();

  Future<InstallOutcome> installHostApp(Environment env, HostApp app) async {
    final outcome = await _engine.installHostApp(app.packageName, env.userId);
    if (outcome.success) {
      EngineService.clearIconCache(app.packageName);
      await _envService.recordInstall(
        environmentId: env.id,
        packageName: app.packageName,
        name: app.name,
        version: app.version,
        source: 'host_app',
      );
      await load();
    }
    return outcome;
  }

  Future<InstallOutcome> importApk(Environment env) async {
    final outcome = await _engine.importApk(env.userId);
    if (outcome.success && outcome.packageName.isNotEmpty) {
      EngineService.clearIconCache(outcome.packageName);
      await _envService.recordInstall(
        environmentId: env.id,
        packageName: outcome.packageName,
        name: outcome.name.isEmpty ? outcome.packageName : outcome.name,
        version: outcome.version,
        source: 'apk_file',
      );
      await load();
    }
    return outcome;
  }

  Future<bool> launch(AppInstance instance) async {
    final env = envById(instance.environmentId);
    if (env == null) return false;
    return _engine.launchApp(instance.packageName, env.userId);
  }

  Future<void> stopApp(AppInstance instance) async {
    final env = envById(instance.environmentId);
    if (env != null) await _engine.stopApp(instance.packageName, env.userId);
  }

  Future<void> clearAppData(AppInstance instance) async {
    final env = envById(instance.environmentId);
    if (env != null) await _engine.clearAppData(instance.packageName, env.userId);
  }

  Future<void> uninstallApp(AppInstance instance) async {
    final env = envById(instance.environmentId);
    if (env != null) await _engine.uninstallApp(instance.packageName, env.userId);
    await _envService.removeInstance(instance);
    await load();
  }

  Future<GmsInfo> gmsInfo(Environment env) => _engine.gmsInfo(env.userId);

  Future<String> captureLog(Environment env) => _engine.captureLog(env.userId);

  Future<List<Map<String, dynamic>>> googleCheck(Environment env) => _engine.googleCheck(env.userId);

  /// Removes and re-adds Google services in one environment.
  Future<InstallOutcome> reinstallGms(Environment env) async {
    await _engine.uninstallGms(env.userId);
    return installGms(env);
  }

  Future<InstallOutcome> installGms(Environment env) async {
    final r = await _engine.installGms(env.userId);
    if (r.success) await syncGoogleApps(env);
    return r;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}
