import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/app_instance.dart';
import '../models/environment.dart';

/// Manages environment records, installed-app records and storage folders (spec sections 5, 8, 10).
class EnvironmentService {
  static const List<String> subFolders = [
    'packages',
    'data',
    'accounts',
    'google_services',
    'cache',
  ];

  Future<Directory> _root() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'kdual', 'environments'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<Environment>> list() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('environments', orderBy: 'created_at ASC');
    return rows.map(Environment.fromMap).toList();
  }

  Future<List<AppInstance>> allInstances() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('app_instances', orderBy: 'installed_at ASC');
    return rows.map(AppInstance.fromMap).toList();
  }

  /// Records an installed app: one virtual_apps row per package, one app_instances row per environment.
  Future<void> recordInstall({
    required String environmentId,
    required String packageName,
    required String name,
    String? version,
    required String source,
  }) async {
    final db = await AppDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      final existing = await txn.query('virtual_apps',
          where: 'package_name = ?', whereArgs: [packageName], limit: 1);
      final int appId;
      if (existing.isEmpty) {
        appId = await txn.insert('virtual_apps', {
          'app_name': name,
          'package_name': packageName,
          'original_version': version,
          'source_type': source,
          'created_at': now,
        });
      } else {
        appId = existing.first['id'] as int;
      }
      await txn.delete('app_instances',
          where: 'environment_id = ? AND package_name = ?', whereArgs: [environmentId, packageName]);
      await txn.insert('app_instances', {
        'environment_id': environmentId,
        'virtual_app_id': appId,
        'instance_name': name,
        'package_name': packageName,
        'version': version,
        'installation_source': source,
        'status': 'installed',
        'installed_at': now,
      });
    });
  }

  Future<void> removeInstance(AppInstance instance) async {
    final db = await AppDatabase.instance.database;
    await db.delete('app_instances', where: 'id = ?', whereArgs: [instance.id]);
  }

  Future<Environment> create(String name, {String icon = 'purple'}) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('environments', columns: ['id']);
    var maxNumber = 0;
    for (final r in rows) {
      final n = int.tryParse((r['id'] as String).replaceFirst('env_', '')) ?? 0;
      if (n > maxNumber) maxNumber = n;
    }
    final id = 'env_${(maxNumber + 1).toString().padLeft(3, '0')}';
    final root = await _root();
    final envDir = Directory(p.join(root.path, id));
    for (final sub in subFolders) {
      await Directory(p.join(envDir.path, sub)).create(recursive: true);
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final env = Environment(
      id: id,
      name: name.trim().isEmpty ? 'Environment ${maxNumber + 1}' : name.trim(),
      icon: icon,
      status: 'stopped',
      storagePath: envDir.path,
      createdAt: now,
      updatedAt: now,
    );
    await db.insert('environments', env.toMap());
    return env;
  }

  Future<void> rename(Environment env, String name) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'environments',
      {'name': name.trim(), 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [env.id],
    );
  }

  Future<void> setIcon(Environment env, String icon) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'environments',
      {'icon': icon, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [env.id],
    );
  }

  /// Deletes only this environment's rows (cascade) and folder. Other environments are untouched.
  Future<void> delete(Environment env) async {
    final db = await AppDatabase.instance.database;
    await db.delete('environments', where: 'id = ?', whereArgs: [env.id]);
    final dir = Directory(env.storagePath);
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<void> clearCache(Environment env) async {
    final cache = Directory(p.join(env.storagePath, 'cache'));
    if (await cache.exists()) await cache.delete(recursive: true);
    await cache.create(recursive: true);
  }

  Future<int> storageUsage(Environment env) async {
    final dir = Directory(env.storagePath);
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {}
      }
    }
    return total;
  }
}
