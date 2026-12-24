import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';

/// Horizontal selectable category chip bar for filtering menu items.
class FoodCategorySelector extends StatelessWidget {
  const FoodCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Pizza':
        return Icons.local_pizza_outlined;
      case 'Burgers':
        return Icons.lunch_dining_outlined;
      case 'Biryani':
        return Icons.rice_bowl_outlined;
      case 'Chinese':
        return Icons.ramen_dining_outlined;
      case 'Drinks':
        return Icons.local_cafe_outlined;
      case 'Sweets':
        return Icons.auto_awesome_outlined;
      case 'Pasta':
        return Icons.dinner_dining_outlined;
      case 'Rolls':
        return Icons.bakery_dining_outlined;
      case 'Thali':
        return Icons.flatware_rounded;
      case 'Ice Cream':
        return Icons.icecream_outlined;
      case 'Cakes':
        return Icons.cake_outlined;
      case 'Desserts':
        return Icons.cookie_outlined;
      default:
        return Icons.restaurant_menu_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return Material(
            color: isSelected ? AppColors.primary : AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: 1,
              ),
            ),
            child: InkWell(
              onTap: () => onSelected(category),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _iconForCategory(category),
                      size: 16,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.mainText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
