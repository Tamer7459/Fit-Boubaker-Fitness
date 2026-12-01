import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'db_engine.dart';

/// In-memory database backed by SharedPreferences so the app can be tested in
/// Chrome/VS Code without native SQLite. Offline queue still works in memory.
class MemoryDbEngine implements DbEngine {
  final Map<String, List<Map<String, dynamic>>> _tables = {};
  bool _opened = false;
  static const _key = 'fit_boubaker_web_db';

  @override
  Future<void> open() async {
    if (_opened) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _tables[key] = (value as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        });
      } catch (_) {
        _tables.clear();
      }
    }
    _opened = true;
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_tables));
    } catch (_) {
      // Best effort in the browser.
    }
  }

  List<Map<String, dynamic>> _table(String name) =>
      _tables.putIfAbsent(name, () => <Map<String, dynamic>>[]);

  List<Map<String, dynamic>> _filter(
    String table,
    String? where,
    List<Object?>? whereArgs,
  ) {
    var rows = List<Map<String, dynamic>>.from(_table(table));
    if (where == null || whereArgs == null || whereArgs.isEmpty) return rows;
    final columns = RegExp(r'(\w+)\s*=\s*\?')
        .allMatches(where)
        .map((m) => m.group(1)!)
        .toList();
    rows = rows.where((row) {
      for (var i = 0; i < columns.length && i < whereArgs.length; i++) {
        if (row[columns[i]]?.toString() != whereArgs[i]?.toString()) {
          return false;
        }
      }
      return true;
    }).toList();
    return rows;
  }

  @override
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    await open();
    final rows = _filter(table, where, whereArgs);
    if (orderBy != null && orderBy.contains('id')) {
      rows.sort((a, b) => (a['id'] is int ? a['id'] as int : 0)
          .compareTo(b['id'] is int ? b['id'] as int : 0));
    }
    return rows;
  }

  @override
  Future<void> insert(
    String table,
    Map<String, dynamic> values, {
    bool replace = false,
  }) async {
    await open();
    final rows = _table(table);
    final key = table == 'cache'
        ? '${values['table_name']}|${values['id']}'
        : (values['id']?.toString() ?? '');
    final index = rows.indexWhere((r) => table == 'cache'
        ? '${r['table_name']}|${r['id']}' == key
        : (r['id']?.toString() ?? '') == key);
    final row = Map<String, dynamic>.from(values);
    if (table == 'pending_ops' && row['id'] == null) {
      var max = 0;
      for (final r in rows) {
        final v = r['id'];
        if (v is int && v > max) max = v;
      }
      row['id'] = max + 1;
    }
    if (index >= 0) {
      if (replace) {
        rows[index] = row;
      }
    } else {
      rows.add(row);
    }
    await _persist();
  }

  @override
  Future<void> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    await open();
    final doomed = _filter(table, where, whereArgs);
    _table(table).removeWhere((r) => doomed.any((d) => identical(d, r)));
    await _persist();
  }

  @override
  Future<int> count(String table) async {
    await open();
    return _table(table).length;
  }

  @override
  Future<void> replaceTable(
    String table,
    List<Map<String, dynamic>> rows,
  ) async {
    await open();
    _table(table).removeWhere((r) => r['table_name'] == table);
    for (final row in rows) {
      final id = (row['id'] ?? '').toString();
      if (id.isEmpty) continue;
      _table(table).add({
        'table_name': table,
        'id': id,
        'data': jsonEncode(row),
      });
    }
    await _persist();
  }

  @override
  Future<void> clearAll() async {
    await open();
    _tables.clear();
    await _persist();
  }
}

DbEngine createDbEngine() => MemoryDbEngine();
