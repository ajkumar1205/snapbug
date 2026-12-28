import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static const String _dbName = 'snapbug.db';
  static const int _dbVersion = 1;

  static Database? _instance;

  static Future<Database> get instance async {
    if (_instance != null) return _instance!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    _instance = await openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE collections (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            package_name TEXT NOT NULL DEFAULT '',
            description TEXT NOT NULL DEFAULT '',
            color_value INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE issues (
            id TEXT PRIMARY KEY,
            collection_id TEXT NOT NULL,
            title TEXT NOT NULL DEFAULT '',
            note TEXT NOT NULL DEFAULT '',
            severity TEXT NOT NULL DEFAULT 'medium',
            app_package TEXT NOT NULL DEFAULT '',
            raw_image_path TEXT NOT NULL,
            annotated_image_path TEXT NOT NULL,
            audio_path TEXT,
            audio_duration_ms INTEGER NOT NULL DEFAULT 0,
            device_info TEXT NOT NULL DEFAULT '',
            created_at INTEGER NOT NULL,
            FOREIGN KEY (collection_id) REFERENCES collections (id) ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_issues_collection_id ON issues (collection_id)',
        );
      },
    );
    return _instance!;
  }
}
