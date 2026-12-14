import 'package:flutter/material.dart';

import '../models/environment.dart';
import '../services/engine_service.dart';
import '../services/environment_service.dart';

class AppController extends ChangeNotifier {
  final EnvironmentService _envService = EnvironmentService();
  final EngineService _engineService = EngineService();

  List<Environment> environments = [];
  Map<String, int> storageByEnv = {};
  int instanceCount = 0;
  EngineStatus engine = EngineStatus.unknown;
  ThemeMode themeMode = ThemeMode.system;
  bool loading = true;
  String? error;

  int get totalStorage => storageByEnv.values.fold(0, (a, b) => a + b);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      environments = await _envService.list();
      instanceCount = await _envService.instanceCount();
      final usage = <String, int>{};
      for (final env in environments) {
        usage[env.id] = await _envService.storageUsage(env);
      }
      storageByEnv = usage;
      engine = await _engineService.status();
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refreshEngine() async {
    engine = await _engineService.status();
    notifyListeners();
  }

  Future<void> createEnvironment(String name) async {
    await _envService.create(name);
    await load();
  }

  Future<void> renameEnvironment(Environment env, String name) async {
    await _envService.rename(env, name);
    await load();
  }

  Future<void> deleteEnvironment(Environment env) async {
    await _envService.delete(env);
    await load();
  }

  Future<void> clearCache(Environment env) async {
    await _envService.clearCache(env);
    await load();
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
