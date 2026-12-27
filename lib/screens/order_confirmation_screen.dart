import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/screens/order_history_screen.dart';
import 'package:cravely/widgets/order_card.dart';

/// Displays complete details for a locally placed [Order] after confirmation,
/// with actions to View My Orders or Continue Shopping.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.onContinueShopping,
    required this.onExploreMenu,
  });

  final Order order;
  final VoidCallback onContinueShopping;
  final VoidCallback onExploreMenu;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            24,
            horizontalPadding,
            28,
          ),
          child: Column(
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.accent,
                  size: 50,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Order Placed Successfully!',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Thank you, ${order.customerName}! Your order has been saved locally.',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),

              // Order Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Order ID',
                            style: textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.orderId,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      label: 'Status',
                      value: order.orderStatus.label,
                      valueColor: AppColors.accent,
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      label: 'Date & Time',
                      value: OrderCard.formatDate(order.orderDate),
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      label: 'Customer',
                      value: order.customerName,
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      label: 'Delivery Address',
                      value: order.deliveryAddress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Ordered Items & Totals Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ordered Items', style: textTheme.titleMedium),
                    const SizedBox(height: 12),
                    for (var i = 0; i < order.items.length; i++) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${order.items[i].quantity} × ${order.items[i].foodName}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.mainText,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '₹${order.items[i].totalPrice}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.mainText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (i != order.items.length - 1)
                        const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Subtotal',
                      value: '₹${order.subtotal}',
                    ),
                    const SizedBox(height: 6),
                    _DetailRow(
                      label: 'Delivery Charges',
                      value: order.deliveryCharge == 0
                          ? 'FREE'
                          : '₹${order.deliveryCharge}',
                      valueColor: order.deliveryCharge == 0
                          ? AppColors.accent
                          : AppColors.mainText,
                    ),
                    const SizedBox(height: 10),
                    _DetailRow(
                      label: 'Grand Total',
                      value: '₹${order.grandTotal}',
                      isBold: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Primary + Secondary Actions
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (context) => OrderHistoryScreen(
                          onExploreMenu: onExploreMenu,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: const Text('View My Orders'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    onContinueShopping();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainText,
                    side: const BorderSide(color: AppColors.border),
                    backgroundColor: AppColors.surface,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: isBold ? 15 : 12.5,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  color: isBold ? AppColors.mainText : AppColors.secondaryText,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: isBold ? 17 : 13.5,
                  color: valueColor ?? AppColors.mainText,
                  fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
