import 'package:material_ui/material_ui.dart';
import 'package:cravely/models/food_category.dart';
import 'package:cravely/models/food_item.dart';

/// Static sample content for Task 1 (Level 1 – Basic Mobile App Layout).
abstract final class SampleData {
  static const String promoBannerAsset = 'assets/images/promo_banner.jpg';

  static const List<FoodCategory> categories = [
    FoodCategory(
      id: 'pizza',
      name: 'Pizza',
      icon: Icons.local_pizza_outlined,
      itemCount: 18,
    ),
    FoodCategory(
      id: 'burger',
      name: 'Burger',
      icon: Icons.lunch_dining_outlined,
      itemCount: 14,
    ),
    FoodCategory(
      id: 'biryani',
      name: 'Biryani',
      icon: Icons.rice_bowl_outlined,
      itemCount: 12,
    ),
    FoodCategory(
      id: 'chinese',
      name: 'Chinese',
      icon: Icons.ramen_dining_outlined,
      itemCount: 20,
    ),
    FoodCategory(
      id: 'desserts',
      name: 'Desserts',
      icon: Icons.cake_outlined,
      itemCount: 16,
    ),
    FoodCategory(
      id: 'drinks',
      name: 'Drinks',
      icon: Icons.local_cafe_outlined,
      itemCount: 15,
    ),
  ];

  static const List<FoodItem> popularFoods = [
    FoodItem(
      id: 'margherita-pizza',
      name: 'Margherita Pizza',
      description: 'Wood-fired crust, San Marzano sauce, fresh mozzarella & basil.',
      price: '₹299',
      rating: 4.8,
      prepTime: '20–25 min',
      category: 'Pizza',
      imageAsset: 'assets/images/margherita_pizza.jpg',
      isVeg: true,
    ),
    FoodItem(
      id: 'classic-cheese-burger',
      name: 'Classic Cheese Burger',
      description: 'Toasted brioche, melted cheddar, crisp lettuce & house sauce.',
      price: '₹229',
      rating: 4.6,
      prepTime: '15–20 min',
      category: 'Burger',
      imageAsset: 'assets/images/classic_cheese_burger.jpg',
      isVeg: false,
    ),
    FoodItem(
      id: 'chicken-biryani',
      name: 'Chicken Biryani',
      description: 'Fragrant saffron basmati rice layered with spiced tender chicken.',
      price: '₹349',
      rating: 4.9,
      prepTime: '25–30 min',
      category: 'Biryani',
      imageAsset: 'assets/images/chicken_biryani.jpg',
      isVeg: false,
    ),
    FoodItem(
      id: 'chocolate-brownie',
      name: 'Chocolate Brownie',
      description: 'Warm fudgy dark chocolate square topped with glossy ganache.',
      price: '₹179',
      rating: 4.7,
      prepTime: '10–15 min',
      category: 'Desserts',
      imageAsset: 'assets/images/chocolate_brownie.jpg',
      isVeg: true,
    ),
  ];
}
