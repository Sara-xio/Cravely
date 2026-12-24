import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/models/food_category.dart';

/// Compact, tappable category tile used in the horizontal category strip.
class CategoryItem extends StatelessWidget {
  const CategoryItem({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
  });

  final FoodCategory category;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 78,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: 1.2,
                ),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(
                          color: Color(0x29E85D3F),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : const [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
              ),
              child: Icon(
                category.icon,
                color: isSelected ? Colors.white : AppColors.mainText,
                size: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              style: textTheme.labelMedium?.copyWith(
                fontSize: 12.5,
                color: isSelected ? AppColors.primary : AppColors.mainText,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
