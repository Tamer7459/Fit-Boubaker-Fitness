import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'db_engine.dart';

/// Real SQLite on Android / iOS / desktop.
class SqfliteDbEngine implements DbEngine {
  Database? _db;
  Future<Database>? _opening;

  @override
  Future<void> open() async {
    if (_db != null) return;
    _opening ??= _open();
    _db = await _opening;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'fit_boubaker.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (d, _) async {
        await d.execute('''
          CREATE TABLE cache (
            table_name TEXT NOT NULL,
            id TEXT NOT NULL,
            data TEXT NOT NULL,
            PRIMARY KEY (table_name, id)
          )
        ''');
        await d.execute('''
          CREATE TABLE pending_ops (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            table_name TEXT NOT NULL,
            operation TEXT NOT NULL,
            row_id TEXT NOT NULL,
            payload TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
        await d.execute('CREATE INDEX idx_cache_table ON cache(table_name)');
      },
    );
  }

  Database get _database {
    final db = _db;
    if (db == null) throw StateError('Database not opened');
    return db;
  }

  @override
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) =>
      _database.query(table,
          where: where, whereArgs: whereArgs, orderBy: orderBy);

  @override
  Future<void> insert(
    String table,
    Map<String, dynamic> values, {
    bool replace = false,
  }) =>
      _database.insert(
        table,
        values,
        conflictAlgorithm:
            replace ? ConflictAlgorithm.replace : ConflictAlgorithm.abort,
      );

  @override
  Future<void> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) =>
      _database.delete(table, where: where, whereArgs: whereArgs);

  @override
  Future<int> count(String table) async {
    final r = await _database.rawQuery('SELECT COUNT(*) AS n FROM $table');
    return (r.first['n'] as int?) ?? 0;
  }

  @override
  Future<void> replaceTable(
      String table, List<Map<String, dynamic>> rows) async {
    final batch = _database.batch();
    batch.delete(table, where: 'table_name = ?', whereArgs: [table]);
    for (final row in rows) {
      final id = (row['id'] ?? '').toString();
      if (id.isEmpty) continue;
      batch.insert(table, {
        'table_name': table,
        'id': id,
        'data': jsonEncode(row),
      });
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> clearAll() async {
    await _database.delete('cache');
    await _database.delete('pending_ops');
  }
}

DbEngine createDbEngine() => SqfliteDbEngine();
