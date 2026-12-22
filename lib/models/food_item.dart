/// Represents a dish displayed in Cravely's popular and menu lists.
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
}
