import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/cycle.dart';
import '../models/transaction_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('spendly.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cycles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        month_year TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cycle_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        FOREIGN KEY (cycle_id) REFERENCES cycles (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- Cycles ---

  Future<List<Cycle>> getAllCycles() async {
    final db = await database;
    final maps = await db.query('cycles', orderBy: 'id DESC');
    return maps.map((map) => Cycle.fromMap(map)).toList();
  }

  Future<Cycle> insertCycle(Cycle cycle) async {
    final db = await database;
    final id = await db.insert('cycles', cycle.toMap());
    return cycle.copyWith(id: id);
  }

  Future<void> deleteCycle(int cycleId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'transactions',
        where: 'cycle_id = ?',
        whereArgs: [cycleId],
      );
      await txn.delete(
        'cycles',
        where: 'id = ?',
        whereArgs: [cycleId],
      );
    });
  }

  // --- Transactions ---

  Future<List<TransactionItem>> getTransactionsByCycle(int cycleId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'cycle_id = ?',
      whereArgs: [cycleId],
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((map) => TransactionItem.fromMap(map)).toList();
  }

  Future<TransactionItem> insertTransaction(TransactionItem item) async {
    final db = await database;
    final id = await db.insert('transactions', item.toMap());
    return item.copyWith(id: id);
  }

  Future<int> updateTransaction(TransactionItem item) async {
    final db = await database;
    return await db.update(
      'transactions',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransactionsByCycle(int cycleId) async {
    final db = await database;
    return await db.delete(
      'transactions',
      where: 'cycle_id = ?',
      whereArgs: [cycleId],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
