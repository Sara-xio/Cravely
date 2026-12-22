import 'package:material_ui/material_ui.dart';

/// Represents a food category shown in the horizontal explorer.
class FoodCategory {
  const FoodCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.itemCount = 0,
  });

  final String id;
  final String name;
  final IconData icon;
  final int itemCount;
}
