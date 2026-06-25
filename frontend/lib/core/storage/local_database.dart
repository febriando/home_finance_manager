import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase._private();
  static final LocalDatabase instance = LocalDatabase._private();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'home_finance_manager.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        name TEXT,
        type TEXT,
        icon TEXT,
        color TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Expenses Table
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        category_id INTEGER,
        nominal REAL,
        tanggal TEXT,
        metode_pembayaran TEXT,
        catatan TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Incomes Table
    await db.execute('''
      CREATE TABLE incomes (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        category_id INTEGER,
        nominal REAL,
        tanggal TEXT,
        catatan TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        category_id INTEGER,
        nominal REAL,
        bulan INTEGER,
        tahun INTEGER,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Savings Table
    await db.execute('''
      CREATE TABLE savings (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        nama_target TEXT,
        target_nominal REAL,
        terkumpul REAL,
        deadline TEXT,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Sync Queue Table
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        endpoint TEXT NOT NULL,
        method TEXT NOT NULL,
        body TEXT,
        table_name TEXT,
        local_id INTEGER,
        created_at TEXT NOT NULL
      )
    ''');

    // API Cache Table (for dashboard & reports)
    await db.execute('''
      CREATE TABLE api_cache (
        url TEXT PRIMARY KEY,
        response TEXT,
        updated_at TEXT
      )
    ''');
  }

  // Generates a collision-free negative ID for offline creation
  Future<int> generateTempId(String table) async {
    final dbClient = await database;
    final result = await dbClient.rawQuery('SELECT MIN(id) as min_id FROM $table');
    final minId = result.first['min_id'] as int?;
    if (minId == null || minId >= 0) {
      return -1;
    }
    return minId - 1;
  }

  // Helper Methods
  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<Object?>? whereArgs, String? orderBy}) async {
    final dbClient = await database;
    return await dbClient.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy);
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final dbClient = await database;
    return await dbClient.insert(table, values, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> update(String table, Map<String, dynamic> values, {String? where, List<Object?>? whereArgs}) async {
    final dbClient = await database;
    return await dbClient.update(table, values, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) async {
    final dbClient = await database;
    return await dbClient.delete(table, where: where, whereArgs: whereArgs);
  }

  // Queue a synchronization action
  Future<void> queueAction({
    required String endpoint,
    required String method,
    dynamic body,
    String? tableName,
    int? localId,
  }) async {
    final dbClient = await database;
    await dbClient.insert('sync_queue', {
      'endpoint': endpoint,
      'method': method,
      'body': body != null ? jsonEncode(body) : null,
      'table_name': tableName,
      'local_id': localId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Clear all caches on logout
  Future<void> clearAllData() async {
    final dbClient = await database;
    await dbClient.transaction((txn) async {
      await txn.delete('categories');
      await txn.delete('expenses');
      await txn.delete('incomes');
      await txn.delete('budgets');
      await txn.delete('savings');
      await txn.delete('sync_queue');
      await txn.delete('api_cache');
    });
  }
}
