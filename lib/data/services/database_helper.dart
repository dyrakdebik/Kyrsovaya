import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/order_item.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'restaurant_db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE order_items('
        'id INTEGER PRIMARY KEY AUTOINCREMENT, '
        'tableId INTEGER, '
        'name TEXT, '
        'price INTEGER, '
        'quantity INTEGER)',
      ),
    );
  }

  Future<void> insert(OrderItem item) async {
    final db = await database;
    await db.insert('order_items', item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<OrderItem>> getItemsByTable(int tableId) async {
    final db = await database;
    final maps = await db.query(
      'order_items',
      where: 'tableId = ?',
      whereArgs: [tableId],
    );
    return maps.map(OrderItem.fromMap).toList();
  }

  Future<void> clearTable(int tableId) async {
    final db = await database;
    await db.delete('order_items', where: 'tableId = ?', whereArgs: [tableId]);
  }

  Future<void> deleteById(int id) async {
    final db = await database;
    await db.delete('order_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getTotalPrice(int tableId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(price * quantity) as total FROM order_items WHERE tableId = ?',
      [tableId],
    );
    return (result.first['total'] as int?) ?? 0;
  }

  Future<List<OrderItem>> getAllOrders() async {
    final db = await database;
    final maps = await db.query('order_items', orderBy: 'tableId');
    return maps.map(OrderItem.fromMap).toList();
  }
}
