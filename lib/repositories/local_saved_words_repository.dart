import 'package:sqflite/sqflite.dart';

import '../models/saved_word.dart';
import '../services/local_database.dart';
import 'saved_words_repository.dart';

/// CRUD no SQLite local (modo visitante).
class LocalSavedWordsRepository implements SavedWordsRepository {
  final LocalDatabase _local;

  LocalSavedWordsRepository(this._local);

  @override
  Future<List<SavedWord>> getAll() async {
    final db = await _local.database;
    final rows = await db.query(
      LocalDatabase.tableSavedWords,
      orderBy: 'createdAt DESC',
    );
    return rows.map(SavedWord.fromJson).toList();
  }

  @override
  Future<SavedWord> create(SavedWord word) async {
    final db = await _local.database;
    await db.insert(
      LocalDatabase.tableSavedWords,
      word.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return word;
  }

  @override
  Future<SavedWord> update(SavedWord word) async {
    final db = await _local.database;
    await db.update(
      LocalDatabase.tableSavedWords,
      word.toDbMap(),
      where: 'id = ?',
      whereArgs: [word.id],
    );
    return word;
  }

  @override
  Future<void> delete(String id) async {
    final db = await _local.database;
    await db.delete(
      LocalDatabase.tableSavedWords,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
