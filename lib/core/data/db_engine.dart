import 'db_engine_io.dart' if (dart.library.html) 'db_engine_web.dart';

/// Platform-neutral database engine used by [LocalDb].
abstract class DbEngine {
  Future<void> open();
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  });
  Future<void> insert(
    String table,
    Map<String, dynamic> values, {
    bool replace = false,
  });
  Future<void> delete(String table, {String? where, List<Object?>? whereArgs});
  Future<int> count(String table);
  Future<void> replaceTable(String table, List<Map<String, dynamic>> rows);
  Future<void> clearAll();
}

final DbEngine dbEngine = createDbEngine();
