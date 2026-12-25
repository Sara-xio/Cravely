import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/data/food_data.dart';
import 'package:cravely/models/food_item.dart';
import 'package:cravely/screens/food_details_screen.dart';
import 'package:cravely/state/cart_controller.dart';
import 'package:cravely/widgets/food_category_selector.dart';
import 'package:cravely/widgets/food_item_card.dart';
import 'package:cravely/widgets/menu_search_bar.dart';

/// Complete Food Menu screen with live search, selectable categories,
/// responsive GridView.builder, Add-to-Cart, empty state, and FoodDetailsScreen.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    this.onOpenCart,
  });

  final VoidCallback? onOpenCart;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = FoodData.categories.first.name;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FoodItem> get _filteredItems => FoodData.filterItems(
        category: _selectedCategory,
        query: _searchQuery,
      );

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = 'All';
      _searchQuery = '';
    });
  }

  void _openDetails(FoodItem item) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FoodDetailsScreen(
          item: item,
          onOpenCart: widget.onOpenCart,
        ),
      ),
    );
  }

  void _addToCart(FoodItem item) {
    CartScope.read(context).addItem(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} added to cart'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mainText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
          action: widget.onOpenCart == null
              ? null
              : SnackBarAction(
                  label: 'View Cart',
                  textColor: AppColors.primary,
                  onPressed: widget.onOpenCart!,
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;
    final items = _filteredItems;
    final cart = CartScope.of(context);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              16,
              horizontalPadding,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Explore Our Menu',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Discover something delicious for every craving.',
                              style: textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          Icons.restaurant_menu_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Search bar
                  MenuSearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    onClear: _clearSearch,
                  ),
                  const SizedBox(height: 16),

                  // Category selector
                  FoodCategorySelector(
                    categories: FoodData.categoryNames,
                    selectedCategory: _selectedCategory,
                    onSelected: (category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                  const SizedBox(height: 18),

                  // Result count row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedCategory == 'All'
                              ? 'All Dishes'
                              : _selectedCategory,
                          style: textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
                          '${items.length} ${items.length == 1 ? 'item' : 'items'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.mainText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          // Food grid or empty state
          if (items.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8,
                horizontalPadding,
                24,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 36,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search_off_rounded,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No dishes found',
                        style: textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try a different search term or switch categories to explore more meals.',
                        style: textTheme.bodySmall?.copyWith(fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: _resetFilters,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Show all dishes',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                0,
                horizontalPadding,
                24,
              ),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;
                  final crossAxisCount = width >= 720
                      ? 3
                      : width >= 300
                          ? 2
                          : 1;
                  final spacing = 14.0;
                  final tileWidth =
                      (width - spacing * (crossAxisCount - 1)) / crossAxisCount;
                  final imageHeight = tileWidth * 0.75; // 4:3 image
                  final cardHeight = imageHeight + 144;

                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: spacing,
                      crossAxisSpacing: spacing,
                      mainAxisExtent: cardHeight,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        return FoodItemCard(
                          item: item,
                          quantityInCart: cart.quantityFor(item.id),
                          onAddToCart: () => _addToCart(item),
                          onTap: () => _openDetails(item),
                        );
                      },
                      childCount: items.length,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
