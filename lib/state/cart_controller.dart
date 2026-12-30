import 'package:material_ui/material_ui.dart';
import 'package:cravely/models/cart_item.dart';
import 'package:cravely/models/delivery_details.dart';
import 'package:cravely/models/food_item.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/services/order_service.dart';
import 'package:cravely/services/storage_service.dart';

/// Centralized cart & checkout controller managing cart items, dynamic totals,
/// delivery details, local cart persistence, and order placement via [OrderService].
class CartController extends ChangeNotifier {
  CartController({
    StorageService? storageService,
    OrderService? orderService,
  })  : _storage = storageService ?? StorageService(),
        _orderService =
            orderService ?? OrderService(storageService: storageService) {
    _orderService.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _orderService.removeListener(notifyListeners);
    _orderService.dispose();
    super.dispose();
  }

  static const int standardDeliveryFee = 40;
  static const int freeDeliveryThreshold = 499;

  final StorageService _storage;
  final OrderService _orderService;
  final List<CartItem> _items = [];
  DeliveryDetails? _deliveryDetails;
  bool _isPlacingOrder = false;

  List<CartItem> get items => List.unmodifiable(_items);
  DeliveryDetails? get deliveryDetails => _deliveryDetails;
  OrderService get orderService => _orderService;
  List<Order> get orders => _orderService.orders;
  bool get isPlacingOrder => _isPlacingOrder;

  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  int get subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  int get deliveryFee {
    if (_items.isEmpty) return 0;
    return subtotal >= freeDeliveryThreshold ? 0 : standardDeliveryFee;
  }

  int get grandTotal => subtotal + deliveryFee;

  Future<void> initialize() async {
    final savedCart = await _storage.loadCart();
    if (savedCart.isNotEmpty) {
      _items
        ..clear()
        ..addAll(savedCart);
    }
    await _orderService.loadSavedOrders();
    notifyListeners();
  }

  int quantityFor(String foodId) {
    for (final item in _items) {
      if (item.foodId == foodId) return item.quantity;
    }
    return 0;
  }

  void addItem(FoodItem food) {
    final index = _items.indexWhere((item) => item.foodId == food.id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
    } else {
      _items.add(CartItem(food: food, quantity: 1));
    }
    _storage.saveCart(_items);
    notifyListeners();
  }

  void incrementQuantity(String foodId) {
    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      _storage.saveCart(_items);
      notifyListeners();
    }
  }

  void decrementQuantity(String foodId) {
    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index < 0) return;

    final currentQty = _items[index].quantity;
    if (currentQty <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: currentQty - 1);
    }
    _storage.saveCart(_items);
    notifyListeners();
  }

  void removeItem(String foodId) {
    _items.removeWhere((item) => item.foodId == foodId);
    _storage.saveCart(_items);
    notifyListeners();
  }

  void clearCart() {
    if (_items.isEmpty) return;
    _items.clear();
    _storage.saveCart(_items);
    notifyListeners();
  }

  void updateDeliveryDetails(DeliveryDetails details) {
    _deliveryDetails = details;
    notifyListeners();
  }

  /// Validates the cart, creates & persists a new [Order], clears the cart,
  /// and guards against duplicate submissions from rapid taps.
  Future<Order?> submitLocalOrder() async {
    if (_isPlacingOrder || _items.isEmpty) return null;

    _isPlacingOrder = true;
    notifyListeners();
    try {
      final details = _deliveryDetails ??
          const DeliveryDetails(
            fullName: 'Guest',
            phoneNumber: '',
            address: '',
          );

      final order = await _orderService.createOrder(
        cartItems: _items,
        deliveryDetails: details,
        subtotal: subtotal,
        deliveryCharge: deliveryFee,
        grandTotal: grandTotal,
      );

      if (order != null) {
        _items.clear();
        await _storage.saveCart(_items);
      }
      return order;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }
}

/// Provides [CartController] down the widget tree without extra packages.
class CartScope extends InheritedNotifier<CartController> {
  const CartScope({
    super.key,
    required CartController controller,
    required super.child,
  }) : super(notifier: controller);

  static CartController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'No CartScope found in widget tree.');
    return scope!.notifier!;
  }

  static CartController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'No CartScope found in widget tree.');
    return scope!.notifier!;
  }
}
