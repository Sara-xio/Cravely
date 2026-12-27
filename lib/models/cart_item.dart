import 'package:cravely/models/food_item.dart';

/// Represents a food item placed in the shopping cart with its quantity.
/// Item total is always computed dynamically from [unitPrice] × [quantity].
class CartItem {
  const CartItem({
    required this.food,
    this.quantity = 1,
  }) : assert(quantity > 0, 'CartItem quantity must be greater than zero.');

  final FoodItem food;
  final int quantity;

  String get foodId => food.id;
  String get foodName => food.name;
  String get foodImage => food.imageAsset;
  int get unitPrice => food.priceValue;
  int get totalPrice => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    final nextQty = quantity ?? this.quantity;
    return CartItem(
      food: food,
      quantity: nextQty < 1 ? 1 : nextQty,
    );
  }

  Map<String, dynamic> toJson() => {
        'food': food.toJson(),
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final rawQty = (json['quantity'] as num?)?.toInt() ?? 1;
    return CartItem(
      food: FoodItem.fromJson(
        Map<String, dynamic>.from(json['food'] as Map? ?? const {}),
      ),
      quantity: rawQty < 1 ? 1 : rawQty,
    );
  }
}
