import 'package:flutter/foundation.dart';
import '../data/models/menu_item.dart';
import '../data/models/order_item.dart';
import '../data/repositories/menu_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/services/fcm_service.dart';

enum MenuViewState { loading, loaded, error, empty }

class MenuViewModel extends ChangeNotifier {
  final MenuRepository _menuRepository;
  final OrderRepository _orderRepository;
  final FcmService _fcmService;

  MenuViewState _state = MenuViewState.loading;
  List<MenuItem> _menuItems = [];
  List<OrderItem> _orderItems = [];
  int _totalPrice = 0;
  String _errorMessage = '';
  int _tableId = 0;

  MenuViewState get state => _state;
  List<MenuItem> get menuItems => _menuItems;
  List<OrderItem> get orderItems => _orderItems;
  int get totalPrice => _totalPrice;
  String get errorMessage => _errorMessage;

  // ignore: prefer_initializing_formals
  MenuViewModel({
    required this._menuRepository,
    required OrderRepository orderRepository,
    required this._fcmService,
  })  : _orderRepository = orderRepository;

  Future<void> init(int tableId) async {
    _tableId = tableId;
    _state = MenuViewState.loading;
    notifyListeners();

    try {
      _menuItems = await _menuRepository.fetchMenuItems();
      _state =
          _menuItems.isEmpty ? MenuViewState.empty : MenuViewState.loaded;
    } catch (e) {
      _state = MenuViewState.error;
      _errorMessage = 'Не удалось загрузить меню. Проверьте подключение.';
    }

    await _refreshOrders();
    notifyListeners();
  }

  Future<void> retry() => init(_tableId);

  Future<void> addItem(MenuItem item) async {
    await _orderRepository.insert(OrderItem(
      tableId: _tableId,
      name: item.name,
      price: item.price,
    ));
    await _refreshOrders();
    notifyListeners();
  }

  Future<void> deleteItem(int id) async {
    await _orderRepository.deleteById(id);
    await _refreshOrders();
    notifyListeners();
  }

  Future<void> sendToKitchen() async {
    if (_orderItems.isEmpty) return;
    final label = _tableId == 0 ? 'Гость' : 'Стол $_tableId';
    final dishes = _orderItems.map((e) => e.name).join(', ');
    await _fcmService.sendOrderToKitchen(label, dishes, _totalPrice);
    await _refreshOrders();
    notifyListeners();
  }

  Future<void> _refreshOrders() async {
    _orderItems = await _orderRepository.getByTable(_tableId);
    _totalPrice = await _orderRepository.getTotalPrice(_tableId);
  }
}
