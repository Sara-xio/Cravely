import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/data/sample_data.dart';
import 'package:cravely/widgets/app_footer.dart';
import 'package:cravely/widgets/app_header.dart';
import 'package:cravely/widgets/category_item.dart';
import 'package:cravely/widgets/food_card.dart';
import 'package:cravely/widgets/promotional_banner.dart';
import 'package:cravely/widgets/search_bar_widget.dart';

/// Main discovery screen displaying header, welcome copy, search, banner,
/// horizontally scrollable categories, popular food cards, and branded footer.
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
  String _selectedCategoryId = SampleData.categories.first.id;
  final Set<String> _favouriteIds = {'margherita-pizza'};

  void _toggleFavourite(String id) {
    setState(() {
      if (_favouriteIds.contains(id)) {
        _favouriteIds.remove(id);
      } else {
        _favouriteIds.add(id);
      }
    });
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
            const SizedBox(height: 24),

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
            const SizedBox(height: 20),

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
                TextButton(
                  onPressed: () => widget.onNavigateTab(1),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Text(
                    'See all',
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
                itemCount: SampleData.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = SampleData.categories[index];
                  return CategoryItem(
                    category: category,
                    isSelected: category.id == _selectedCategoryId,
                    onTap: () {
                      setState(() {
                        _selectedCategoryId = category.id;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // F. Popular food
            Text(
              'Popular Near You',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Customer favourites, made fresh.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isTwoColumn = constraints.maxWidth >= 560;
                const spacing = 16.0;

                if (!isTwoColumn) {
                  return Column(
                    children: [
                      for (var i = 0; i < SampleData.popularFoods.length; i++) ...[
                        FoodCard(
                          food: SampleData.popularFoods[i],
                          isFavourite: _favouriteIds
                              .contains(SampleData.popularFoods[i].id),
                          onFavouriteToggle: () =>
                              _toggleFavourite(SampleData.popularFoods[i].id),
                          onTap: () => _showSnackBar(
                            '${SampleData.popularFoods[i].name} • ${SampleData.popularFoods[i].price}',
                          ),
                        ),
                        if (i != SampleData.popularFoods.length - 1)
                          const SizedBox(height: spacing),
                      ],
                    ],
                  );
                }

                // Responsive 2-column wrap for tablets / wide windows
                final cardWidth = (constraints.maxWidth - spacing) / 2;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: SampleData.popularFoods.map((food) {
                    return SizedBox(
                      width: cardWidth,
                      child: FoodCard(
                        food: food,
                        isFavourite: _favouriteIds.contains(food.id),
                        onFavouriteToggle: () => _toggleFavourite(food.id),
                        onTap: () =>
                            _showSnackBar('${food.name} • ${food.price}'),
                      ),
                    );
                  }).toList(),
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
