import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/data/food_data.dart';
import 'package:cravely/data/sample_data.dart';
import 'package:cravely/models/food_item.dart';
import 'package:cravely/screens/food_details_screen.dart';
import 'package:cravely/widgets/app_footer.dart';
import 'package:cravely/widgets/app_header.dart';
import 'package:cravely/widgets/category_item.dart';
import 'package:cravely/widgets/food_card.dart';
import 'package:cravely/widgets/promotional_banner.dart';
import 'package:cravely/widgets/search_bar_widget.dart';

/// Main discovery screen displaying header, welcome copy, search, banner,
/// horizontally scrollable category filter, responsive 2-column food grid, and footer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = FoodData.categories.first.name; // 'All'
  final Set<String> _favouriteIds = {'pizza-margherita', 'biryani-chicken'};

  /// When 'All' is active, display a balanced 6-item signature showcase (one per
  /// cuisine) to avoid overcrowding the Home screen. When a specific category
  /// is selected, display all dishes belonging strictly to that category.
  List<FoodItem> get _displayedFoods {
    if (_selectedCategory == 'All') {
      const signatureIds = [
        'pizza-margherita',
        'burger-classic-cheese',
        'biryani-chicken',
        'chinese-veg-hakka-noodles',
        'sweet-gulab-jamun',
        'pasta-white-sauce',
        'roll-chicken',
        'thali-punjabi',
        'ice-cream-kulfi',
        'cake-red-velvet',
        'dessert-brownie',
        'drink-cold-coffee',
      ];
      return FoodData.items
          .where((item) => signatureIds.contains(item.id))
          .toList(growable: false);
    }
    return FoodData.filterItems(category: _selectedCategory);
  }

  void _toggleFavourite(String id) {
    setState(() {
      if (_favouriteIds.contains(id)) {
        _favouriteIds.remove(id);
      } else {
        _favouriteIds.add(id);
      }
    });
  }

  void _selectCategory(String categoryName) {
    setState(() {
      if (_selectedCategory == categoryName && categoryName != 'All') {
        _selectedCategory = 'All';
      } else {
        _selectedCategory = categoryName;
      }
    });
  }

  void _resetCategory() {
    setState(() {
      _selectedCategory = 'All';
    });
  }

  void _openDetails(FoodItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FoodDetailsScreen(item: item),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mainText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;
    final displayedFoods = _displayedFoods;
    final isFiltered = _selectedCategory != 'All';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          12,
          horizontalPadding,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A. Header
            AppHeader(
              location: 'Indiranagar, Bengaluru',
              onLocationTap: () =>
                  _showSnackBar('Delivery location: Indiranagar, Bengaluru'),
              onProfileTap: () => widget.onNavigateTab(3),
            ),
            const SizedBox(height: 22),

            // B. Welcome section
            Text(
              'Good food, good mood!',
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Discover delicious meals and satisfy your cravings.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),

            // C. Search bar
            SearchBarWidget(
              onTap: () => widget.onNavigateTab(1),
            ),
            const SizedBox(height: 20),

            // D. Promotional banner
            PromotionalBanner(
              imageAsset: SampleData.promoBannerAsset,
              title: 'Delicious food, delivered to your door!',
              description: 'Your favourite meals are just a tap away.',
              actionLabel: 'Explore Menu',
              onActionTap: () => widget.onNavigateTab(1),
            ),
            const SizedBox(height: 24),

            // E. Food categories
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Explore Categories',
                    style: textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isFiltered)
                  TextButton(
                    onPressed: _resetCategory,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 36),
                    ),
                    child: const Text(
                      'Show all',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  )
                else
                  TextButton(
                    onPressed: () => widget.onNavigateTab(1),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 36),
                    ),
                    child: const Text(
                      'Full menu',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: FoodData.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = FoodData.categories[index];
                  return CategoryItem(
                    category: category,
                    isSelected: category.name == _selectedCategory,
                    onTap: () => _selectCategory(category.name),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // F. Popular / Filtered food section
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isFiltered
                            ? '$_selectedCategory Dishes'
                            : 'Popular Near You',
                        style: textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isFiltered
                            ? 'Showing ${displayedFoods.length} fresh $_selectedCategory options.'
                            : 'Customer favourites, made fresh.',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '${displayedFoods.length} items',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.mainText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width >= 720
                    ? 3
                    : width >= 300
                        ? 2
                        : 1;
                const spacing = 12.0;
                final tileWidth =
                    (width - spacing * (crossAxisCount - 1)) / crossAxisCount;
                final imageHeight = tileWidth * 0.75; // 4:3 image
                final cardHeight = imageHeight + 136;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayedFoods.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    mainAxisExtent: cardHeight,
                  ),
                  itemBuilder: (context, index) {
                    final food = displayedFoods[index];
                    return FoodCard(
                      food: food,
                      isFavourite: _favouriteIds.contains(food.id),
                      onFavouriteToggle: () => _toggleFavourite(food.id),
                      onTap: () => _openDetails(food),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            // G. Footer
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}
