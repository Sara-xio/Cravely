import 'package:material_ui/material_ui.dart';
import 'package:cravely/models/cart_item.dart';
import 'package:cravely/models/delivery_details.dart';
import 'package:cravely/models/food_item.dart';

/// Snapshot of a locally confirmed order for display on the confirmation screen.
class PlacedOrderSummary {
  const PlacedOrderSummary({
    required this.orderReference,
    required this.customerName,
    required this.phoneNumber,
    required this.deliveryAddress,
    required this.itemCount,
    required this.grandTotal,
  });

  final String orderReference;
  final String customerName;
  final String phoneNumber;
  final String deliveryAddress;
  final int itemCount;
  final int grandTotal;
}

/// Lightweight ChangeNotifier managing Cravely's cart, checkout details,
/// and dynamic subtotal / delivery fee / grand total calculations.
class CartController extends ChangeNotifier {
  static const int standardDeliveryFee = 40;
  static const int freeDeliveryThreshold = 499;

  final List<CartItem> _items = [];
  DeliveryDetails? _deliveryDetails;

  List<CartItem> get items => List.unmodifiable(_items);
  DeliveryDetails? get deliveryDetails => _deliveryDetails;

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
    notifyListeners();
  }

  void incrementQuantity(String foodId) {
    final index = _items.indexWhere((item) => item.foodId == foodId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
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
    notifyListeners();
  }

  void removeItem(String foodId) {
    _items.removeWhere((item) => item.foodId == foodId);
    notifyListeners();
  }

  void updateDeliveryDetails(DeliveryDetails details) {
    _deliveryDetails = details;
    notifyListeners();
  }

  /// Creates a local order confirmation summary and clears the cart.
  PlacedOrderSummary submitLocalOrder() {
    final details = _deliveryDetails;
    final refSuffix =
        (DateTime.now().millisecondsSinceEpoch % 90000 + 10000).toString();
    final summary = PlacedOrderSummary(
      orderReference: 'CRV-$refSuffix',
      customerName: details?.fullName ?? 'Guest',
      phoneNumber: details?.phoneNumber ?? '',
      deliveryAddress: details?.formattedAddress ?? '',
      itemCount: totalItemCount,
      grandTotal: grandTotal,
    );
    _items.clear();
    notifyListeners();
    return summary;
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
