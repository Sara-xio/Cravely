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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'rating': rating,
        'prepTime': prepTime,
        'category': category,
        'imageAsset': imageAsset,
        'isVeg': isVeg,
        'ingredients': ingredients,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: json['price'] as String? ?? '₹0',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      prepTime: json['prepTime'] as String? ?? '15–20 min',
      category: json['category'] as String? ?? '',
      imageAsset: json['imageAsset'] as String? ?? '',
      isVeg: json['isVeg'] as bool? ?? false,
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

/// Type alias matching Level 4's structured `Food` model naming.
typedef Food = FoodItem;
