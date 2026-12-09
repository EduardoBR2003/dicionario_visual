import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Banco SQLite local usado no modo visitante.
class LocalDatabase {
  static const _dbName = 'dicionario_visual.db';
  static const _dbVersion = 1;
  static const tableSavedWords = 'saved_words';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableSavedWords (
            id TEXT PRIMARY KEY,
            word TEXT NOT NULL,
            phonetic TEXT,
            definition TEXT NOT NULL,
            imageUrl TEXT,
            note TEXT NOT NULL DEFAULT '',
            category TEXT NOT NULL,
            learned INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
