import 'package:material_ui/material_ui.dart';
import 'package:cravely/models/cart_item.dart';
import 'package:cravely/models/delivery_details.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/services/storage_service.dart';

/// Manages placed orders, order ID generation, local status simulation,
/// and persistent order history.
class OrderService extends ChangeNotifier {
  OrderService({StorageService? storageService})
      : _storage = storageService ?? StorageService();

  final StorageService _storage;
  final List<Order> _orders = [];
  bool _isLoaded = false;
  int _orderSequence = 0;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoaded => _isLoaded;
  bool get hasOrders => _orders.isNotEmpty;

  Future<void> loadSavedOrders() async {
    final loaded = await _storage.loadOrders();
    final sorted = List<Order>.from(loaded)
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    _orders
      ..clear()
      ..addAll(sorted);
    _isLoaded = true;
    notifyListeners();
  }

  String _generateUniqueOrderId(DateTime now) {
    _orderSequence++;
    final timePart = (now.millisecondsSinceEpoch % 90000 + 10000).toString();
    final seqPart = _orderSequence.toString().padLeft(2, '0');
    var candidate = 'CRV-$timePart$seqPart';
    while (_orders.any((o) => o.orderId == candidate)) {
      _orderSequence++;
      candidate = 'CRV-$timePart${_orderSequence.toString().padLeft(2, '0')}';
    }
    return candidate;
  }

  /// Creates an immutable [Order] snapshot from active cart items and delivery
  /// details, persists it locally, and returns the saved order.
  Future<Order?> createOrder({
    required List<CartItem> cartItems,
    required DeliveryDetails deliveryDetails,
    required int subtotal,
    required int deliveryCharge,
    required int grandTotal,
  }) async {
    if (cartItems.isEmpty) return null;

    final now = DateTime.now();
    // Deep-copy CartItem list so subsequent cart edits/clears never mutate the order
    final snapshotItems = List<CartItem>.unmodifiable(
      cartItems.map((item) => item.copyWith()),
    );

    final order = Order(
      orderId: _generateUniqueOrderId(now),
      items: snapshotItems,
      customerName: deliveryDetails.fullName,
      phoneNumber: deliveryDetails.phoneNumber,
      deliveryAddress: deliveryDetails.formattedAddress,
      subtotal: subtotal,
      deliveryCharge: deliveryCharge,
      grandTotal: grandTotal,
      orderDate: now,
      orderStatus: OrderStatus.placed,
      deliveryInstructions: deliveryDetails.instructions,
    );

    _orders.insert(0, order);
    await _storage.saveOrders(_orders);
    notifyListeners();
    return order;
  }

  /// Simulates local order progression inside the app (no backend).
  Future<void> advanceOrderStatus(String orderId) async {
    final index = _orders.indexWhere((o) => o.orderId == orderId);
    if (index < 0) return;

    final current = _orders[index].orderStatus;
    const progression = [
      OrderStatus.placed,
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    final currentIdx = progression.indexOf(current);
    if (currentIdx < 0 || currentIdx >= progression.length - 1) return;

    _orders[index] = _orders[index].copyWith(
      orderStatus: progression[currentIdx + 1],
    );
    await _storage.saveOrders(_orders);
    notifyListeners();
  }

  Future<void> cancelOrder(String orderId) async {
    final index = _orders.indexWhere((o) => o.orderId == orderId);
    if (index < 0) return;

    _orders[index] = _orders[index].copyWith(
      orderStatus: OrderStatus.cancelled,
    );
    await _storage.saveOrders(_orders);
    notifyListeners();
  }

  Order? findById(String orderId) {
    for (final order in _orders) {
      if (order.orderId == orderId) return order;
    }
    return null;
  }
}
