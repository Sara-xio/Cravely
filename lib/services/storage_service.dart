import 'dart:convert';
import 'package:cravely/models/cart_item.dart';
import 'package:cravely/models/order.dart';
import 'package:cravely/services/storage_backend_stub.dart'
    if (dart.library.io) 'package:cravely/services/storage_backend_io.dart';

/// Serializes and persists Cravely orders and active cart items locally.
class StorageService {
  StorageService({String? customFilePath})
      : _backend = PlatformStorageBackend(customFilePath: customFilePath);

  StorageService.inMemory() : _backend = PlatformStorageBackend.inMemory();

  static const String _ordersKey = 'cravely_orders';
  static const String _cartKey = 'cravely_cart';

  final PlatformStorageBackend _backend;

  Future<List<Order>> loadOrders() async {
    try {
      final raw = await _backend.readRaw(_ordersKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final seenIds = <String>{};
      final orders = <Order>[];
      for (final entry in decoded) {
        if (entry is Map) {
          final order = Order.fromJson(Map<String, dynamic>.from(entry));
          if (order.orderId.isNotEmpty && seenIds.add(order.orderId)) {
            orders.add(order);
          }
        }
      }
      return orders;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveOrders(List<Order> orders) async {
    try {
      final payload = jsonEncode(orders.map((o) => o.toJson()).toList());
      await _backend.writeRaw(_ordersKey, payload);
    } catch (_) {
      // Safely ignore serialization failures.
    }
  }

  Future<List<CartItem>> loadCart() async {
    try {
      final raw = await _backend.readRaw(_cartKey);
      if (raw == null || raw.trim().isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final seenIds = <String>{};
      final items = <CartItem>[];
      for (final entry in decoded) {
        if (entry is Map) {
          final item = CartItem.fromJson(Map<String, dynamic>.from(entry));
          if (item.foodId.isNotEmpty && seenIds.add(item.foodId)) {
            items.add(item);
          }
        }
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveCart(List<CartItem> items) async {
    try {
      final payload = jsonEncode(items.map((i) => i.toJson()).toList());
      await _backend.writeRaw(_cartKey, payload);
    } catch (_) {
      // Safely ignore serialization failures.
    }
  }
}
