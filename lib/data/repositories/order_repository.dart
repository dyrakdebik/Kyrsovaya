import '../models/order_item.dart';
import '../services/database_helper.dart';

class OrderRepository {
  final DatabaseHelper _db;

  OrderRepository({DatabaseHelper? db}) : _db = db ?? DatabaseHelper();

  Future<void> insert(OrderItem item) => _db.insert(item);
  Future<List<OrderItem>> getByTable(int tableId) =>
      _db.getItemsByTable(tableId);
  Future<void> deleteById(int id) => _db.deleteById(id);
  Future<int> getTotalPrice(int tableId) => _db.getTotalPrice(tableId);
  Future<void> clearTable(int tableId) => _db.clearTable(tableId);
  Future<List<OrderItem>> getAll() => _db.getAllOrders();
}
