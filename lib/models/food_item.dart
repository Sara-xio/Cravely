/// Represents a dish displayed across Cravely's Home, Menu, and Details screens.
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.prepTime,
    required this.category,
    required this.imageAsset,
    this.isVeg = false,
    this.ingredients = const [],
  });

  final String id;
  final String name;
  final String description;
  final String price;
  final double rating;
  final String prepTime;
  final String category;
  final String imageAsset;
  final bool isVeg;
  final List<String> ingredients;

  /// Alias used when referencing the dish image in menu/details views.
  String get image => imageAsset;

  /// Numeric INR price parsed from [price] (e.g. '₹249' -> 249).
  int get priceValue =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}
