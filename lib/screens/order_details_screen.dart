import 'package:material_ui/material_ui.dart';
import 'package:cravely/core/constants/app_colors.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/state/cart_controller.dart';
import 'package:cravely/widgets/order_card.dart';

/// Displays complete details for a previously placed order, including
/// items, pricing, delivery info, and local status simulation controls.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  Future<void> _confirmCancel(BuildContext context, CartController cart) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Cancel order?'),
        content: Text(
          'Mark order $orderId as cancelled in your local order history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Keep Order',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC0392B),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
    if (shouldCancel == true) {
      await cart.orderService.cancelOrder(orderId);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Order $orderId marked as cancelled'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.mainText,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
      }
    }
  }

  Color _statusBg(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
      case OrderStatus.confirmed:
        return AppColors.accentSoft;
      case OrderStatus.cancelled:
        return const Color(0xFFFDECEA);
      default:
        return AppColors.primarySoft;
    }
  }

  Color _statusFg(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
      case OrderStatus.confirmed:
        return AppColors.accent;
      case OrderStatus.cancelled:
        return const Color(0xFFC0392B);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth >= 600 ? 24.0 : 16.0;
    final cart = CartScope.of(context);
    final order = cart.orderService.findById(orderId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border, width: 1),
              ),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.mainText,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          order?.orderId ?? 'Order Details',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: order == null
          ? const Center(child: Text('Order not found.'))
          : SafeArea(
              top: false,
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
                    // Status & Date Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Order Status',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusBg(order.orderStatus),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  order.orderStatus.label,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _statusFg(order.orderStatus),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Order ID',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                order.orderId,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.mainText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            OrderCard.formatDate(order.orderDate),
                            style: textTheme.bodySmall,
                          ),
                          if (order.orderStatus != OrderStatus.delivered &&
                              order.orderStatus != OrderStatus.cancelled) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => cart.orderService
                                        .advanceOrderStatus(order.orderId),
                                    icon: const Icon(
                                      Icons.update_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Simulate Next Status'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      side: const BorderSide(
                                        color: AppColors.primary,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () =>
                                      _confirmCancel(context, cart),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFFC0392B),
                                    side: const BorderSide(
                                      color: Color(0xFFC0392B),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Cancel'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Status updates are simulated locally on this device.',
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Delivery Information
                    Text('Customer Information', style: textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName,
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.phoneNumber,
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            order.deliveryAddress,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.mainText,
                            ),
                          ),
                          if (order.deliveryInstructions.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Instructions: ${order.deliveryInstructions.trim()}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Ordered Items
                    Text('Ordered Items', style: textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: List.generate(order.items.length, (index) {
                          final item = order.items[index];
                          return Column(
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 54,
                                      height: 54,
                                      child: Image.asset(
                                        item.foodImage,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                          color: AppColors.background,
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            Icons.restaurant_menu_rounded,
                                            size: 18,
                                            color: AppColors.secondaryText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.foodName,
                                          style: textTheme.titleSmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.quantity} × ₹${item.unitPrice}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '₹${item.totalPrice}',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              if (index != order.items.length - 1) ...[
                                const SizedBox(height: 12),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                const SizedBox(height: 12),
                              ],
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Bill Summary
                    Text('Bill Summary', style: textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _BillRow(
                            label: 'Subtotal',
                            value: '₹${order.subtotal}',
                          ),
                          const SizedBox(height: 8),
                          _BillRow(
                            label: 'Delivery Charges',
                            value: order.deliveryCharge == 0
                                ? 'FREE'
                                : '₹${order.deliveryCharge}',
                            valueColor: order.deliveryCharge == 0
                                ? AppColors.accent
                                : AppColors.mainText,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 12),
                          _BillRow(
                            label: 'Grand Total',
                            value: '₹${order.grandTotal}',
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
              color: isTotal ? AppColors.mainText : AppColors.secondaryText,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14.5,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppColors.mainText,
          ),
        ),
      ],
    );
  }
}
