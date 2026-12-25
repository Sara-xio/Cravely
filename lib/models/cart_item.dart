import 'package:cravely/models/food_item.dart';

/// Represents a food item placed in the shopping cart with its quantity.
class CartItem {
  const CartItem({
    required this.food,
    this.quantity = 1,
  });

  final FoodItem food;
  final int quantity;

  String get foodId => food.id;
  String get foodName => food.name;
  String get foodImage => food.imageAsset;
  int get unitPrice => food.priceValue;
  int get totalPrice => unitPrice * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      food: food,
      quantity: quantity ?? this.quantity,
    );
  }
}
