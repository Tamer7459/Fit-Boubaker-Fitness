import 'dart:convert';

import 'db_engine.dart';

/// Offline cache + outgoing write queue.
///
/// `cache` holds the last known server rows for each table.
/// `pending_ops` holds local writes waiting to be pushed to Supabase.
class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  static const tableMembers = 'members';
  static const tablePayments = 'payments';
  static const tableAttendance = 'attendance';
  static const tableWeight = 'weight_entries';
  static const tableTokens = 'device_tokens';

  static const allTables = [
    tableMembers,
    tablePayments,
    tableAttendance,
    tableWeight,
  ];

  Future<void> get ready => dbEngine.open();

  Future<List<Map<String, dynamic>>> rows(String table) async {
    await ready;
    final result = await dbEngine.query(
      'cache',
      where: 'table_name = ?',
      whereArgs: [table],
    );
    return result
        .map((r) =>
            Map<String, dynamic>.from(jsonDecode(r['data'] as String) as Map))
        .toList();
  }

  Future<void> replaceAll(String table, List<Map<String, dynamic>> rows) async {
    await ready;
    await dbEngine.replaceTable('cache', rows);
  }

  Future<void> upsert(String table, Map<String, dynamic> row) async {
    await ready;
    final id = (row['id'] ?? '').toString();
    await dbEngine.insert(
      'cache',
      {'table_name': table, 'id': id, 'data': jsonEncode(row)},
      replace: true,
    );
  }

  Future<void> remove(String table, String id) async {
    await ready;
    await dbEngine.delete(
      'cache',
      where: 'table_name = ? AND id = ?',
      whereArgs: [table, id],
    );
  }

  Future<void> enqueue(
    String table,
    String operation,
    String id,
    Map<String, dynamic>? payload,
  ) async {
    await ready;
    await dbEngine.insert('pending_ops', {
      'table_name': table,
      'operation': operation,
      'row_id': id,
      'payload': payload == null ? null : jsonEncode(payload),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>> pending() async {
    await ready;
    return dbEngine.query('pending_ops', orderBy: 'id ASC');
  }

  Future<void> dequeue(int id) async {
    await ready;
    await dbEngine.delete('pending_ops', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> pendingCount() async {
    await ready;
    return dbEngine.count('pending_ops');
  }

  Future<void> clearAll() async {
    await ready;
    await dbEngine.clearAll();
  }
}
