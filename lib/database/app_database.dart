import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database. Schema follows section 11 of the product spec.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null) return existing;
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, 'kdual.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    _db = db;
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE environments (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT NOT NULL DEFAULT 'layers',
        status TEXT NOT NULL DEFAULT 'stopped',
        storage_path TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE virtual_apps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        app_name TEXT NOT NULL,
        package_name TEXT NOT NULL,
        original_version TEXT,
        icon_path TEXT,
        source_type TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE app_instances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        environment_id TEXT NOT NULL,
        virtual_app_id INTEGER NOT NULL,
        instance_name TEXT NOT NULL,
        package_name TEXT NOT NULL,
        version TEXT,
        installation_source TEXT,
        status TEXT NOT NULL DEFAULT 'installed',
        storage_path TEXT,
        installed_at INTEGER NOT NULL,
        FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE,
        FOREIGN KEY (virtual_app_id) REFERENCES virtual_apps(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE virtual_accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        environment_id TEXT NOT NULL,
        account_type TEXT NOT NULL,
        account_identifier TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at INTEGER NOT NULL,
        FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE instance_permissions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        instance_id INTEGER NOT NULL,
        permission_name TEXT NOT NULL,
        permission_status TEXT NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (instance_id) REFERENCES app_instances(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE installation_jobs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        environment_id TEXT NOT NULL,
        package_name TEXT,
        source_type TEXT NOT NULL,
        status TEXT NOT NULL,
        progress INTEGER NOT NULL DEFAULT 0,
        error_message TEXT,
        created_at INTEGER NOT NULL,
        completed_at INTEGER,
        FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE backups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        environment_id TEXT NOT NULL,
        backup_name TEXT NOT NULL,
        backup_path TEXT NOT NULL,
        backup_size INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (environment_id) REFERENCES environments(id) ON DELETE CASCADE
      )
    ''');
  }
}
