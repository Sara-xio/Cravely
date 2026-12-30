import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/screens/order_history_screen.dart';
import 'package:cravely/state/cart_controller.dart';

/// Profile screen showcasing account overview, Order History link, and quick links.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onExploreMenu,
  });

  final VoidCallback onExploreMenu;

  static const List<_ProfileTileData> _items = [
    _ProfileTileData(
      icon: Icons.location_on_outlined,
      title: 'Saved Addresses',
      subtitle: 'Indiranagar, Bengaluru',
    ),
    _ProfileTileData(
      icon: Icons.favorite_border_rounded,
      title: 'Favourite Dishes',
      subtitle: 'Quick access to meals you love',
    ),
    _ProfileTileData(
      icon: Icons.receipt_long_outlined,
      title: 'My Orders',
      subtitle: 'View placed orders & details',
    ),
    _ProfileTileData(
      icon: Icons.notifications_none_rounded,
      title: 'Notifications',
      subtitle: 'Manage offers & meal updates',
    ),
    _ProfileTileData(
      icon: Icons.help_outline_rounded,
      title: 'Help & Support',
      subtitle: 'FAQs and customer care',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;
    final ordersCount = CartScope.of(context).orders.length;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          16,
          horizontalPadding,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile', style: textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              'Personalize your Cravely dining experience.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            // User card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cravely Guest', style: textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Good Food. Great Mood.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Settings list card
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: List.generate(_items.length, (index) {
                  final item = _items[index];
                  return Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Icon(
                            item.icon,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(item.title, style: textTheme.titleSmall),
                        subtitle: Text(
                          item.title == 'My Orders'
                              ? (ordersCount == 0
                                  ? 'No orders placed yet'
                                  : '$ordersCount ${ordersCount == 1 ? 'order' : 'orders'} saved')
                              : item.subtitle,
                          style: textTheme.bodySmall,
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.secondaryText,
                        ),
                        onTap: () {
                          if (item.title == 'My Orders') {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => OrderHistoryScreen(
                                  onExploreMenu: onExploreMenu,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      if (index != _items.length - 1)
                        const Divider(
                          height: 1,
                          indent: 72,
                          endIndent: 16,
                          color: AppColors.border,
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Cravely v1.0.0 • Good Food. Great Mood.',
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTileData {
  const _ProfileTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;
}
