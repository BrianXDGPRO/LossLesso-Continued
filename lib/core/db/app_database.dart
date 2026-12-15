import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'db_schema.dart';

class AppDatabase {
  static Database? _instance;

  Future<Database> get database async {
    if (_instance != null) return _instance!;

    final appDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(appDir.path, DbSchema.dbName);

    _instance = await openDatabase(
      dbPath,
      version: DbSchema.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute(DbSchema.createSongs);
        await db.execute(DbSchema.createAnalyses);
        await db.execute(DbSchema.createSpectrogramCache);
        await db.execute(DbSchema.createSettings);
        for (final idx in DbSchema.indexes) {
          await db.execute(idx);
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          for (final stmt in DbSchema.upgradeV1ToV2) {
            try {
              await db.execute(stmt);
            } catch (_) {
              // Column may already exist on partial migrations.
            }
          }
        }
      },
    );

    return _instance!;
  }
}
