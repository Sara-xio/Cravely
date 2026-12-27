import 'package:cravely/models/cart_item.dart';

/// Structured representation of a Cravely order lifecycle.
enum OrderStatus {
  placed('Placed'),
  confirmed('Confirmed'),
  preparing('Preparing'),
  outForDelivery('Out for Delivery'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.label);

  final String label;

  static OrderStatus fromString(String? raw) {
    for (final status in OrderStatus.values) {
      if (status.name == raw || status.label == raw) {
        return status;
      }
    }
    return OrderStatus.placed;
  }
}

/// Immutable snapshot of a placed Cravely order.
class Order {
  const Order({
    required this.orderId,
    required this.items,
    required this.customerName,
    required this.phoneNumber,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryCharge,
    required this.grandTotal,
    required this.orderDate,
    this.orderStatus = OrderStatus.placed,
    this.deliveryInstructions = '',
  });

  final String orderId;
  final List<CartItem> items;
  final String customerName;
  final String phoneNumber;
  final String deliveryAddress;
  final int subtotal;
  final int deliveryCharge;
  final int grandTotal;
  final DateTime orderDate;
  final OrderStatus orderStatus;
  final String deliveryInstructions;

  int get totalItemCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  Order copyWith({OrderStatus? orderStatus}) {
    return Order(
      orderId: orderId,
      items: items,
      customerName: customerName,
      phoneNumber: phoneNumber,
      deliveryAddress: deliveryAddress,
      subtotal: subtotal,
      deliveryCharge: deliveryCharge,
      grandTotal: grandTotal,
      orderDate: orderDate,
      orderStatus: orderStatus ?? this.orderStatus,
      deliveryInstructions: deliveryInstructions,
    );
  }

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'items': items.map((item) => item.toJson()).toList(),
        'customerName': customerName,
        'phoneNumber': phoneNumber,
        'deliveryAddress': deliveryAddress,
        'subtotal': subtotal,
        'deliveryCharge': deliveryCharge,
        'grandTotal': grandTotal,
        'orderDate': orderDate.toIso8601String(),
        'orderStatus': orderStatus.name,
        'deliveryInstructions': deliveryInstructions,
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    final parsedItems = rawItems
        .whereType<Map>()
        .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return Order(
      orderId: json['orderId'] as String? ?? '',
      items: List.unmodifiable(parsedItems),
      customerName: json['customerName'] as String? ?? 'Guest',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      deliveryAddress: json['deliveryAddress'] as String? ?? '',
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      deliveryCharge: (json['deliveryCharge'] as num?)?.toInt() ?? 0,
      grandTotal: (json['grandTotal'] as num?)?.toInt() ?? 0,
      orderDate: DateTime.tryParse(json['orderDate'] as String? ?? '') ??
          DateTime.now(),
      orderStatus: OrderStatus.fromString(json['orderStatus'] as String?),
      deliveryInstructions: json['deliveryInstructions'] as String? ?? '',
    );
  }
}
