// order_storage_service.dart
// Local order storage.
//
// Orders are kept per user in [SharedPreferences] as a JSON list, so placing
// and reading orders works with no backend. The method signatures match the
// previous remote service (`fetchOrders`, `createOrder`) so [OrdersModel] and
// the checkout flow stay unchanged.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/cart_item.dart';
import '../../models/order.dart';

/// Reads and writes the signed-in user's orders on the device.
class OrderStorageService {
  static const _keyPrefix = 'tz.orders.';

  String _key(String uid) => '$_keyPrefix$uid';

  /// All orders of [uid], most recent first.
  Future<List<AppOrder>> fetchOrders(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(uid));
    if (raw == null || raw.isEmpty) return [];

    final List<AppOrder> orders = [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            orders.add(
              AppOrder.fromMap(item['id'] as String? ?? '', item),
            );
          }
        }
      }
    } catch (_) {
      return [];
    }

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  /// Persists a new order for [uid] and returns its id.
  Future<String> createOrder({
    required String uid,
    String customerName = '',
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double total,
    required String address,
    required String phone,
    required String paymentMethod,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final lineItems = items
        .map(
          (ci) => OrderLineItem(
            productId: ci.product.id,
            productName: ci.product.name,
            unitPrice: ci.product.price,
            quantity: ci.quantity,
          ),
        )
        .toList();

    final orderId =
        'TZ${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
            .toUpperCase();

    final order = AppOrder(
      id: orderId,
      userId: uid,
      customerName: customerName,
      items: lineItems,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: total,
      address: address,
      phone: phone,
      paymentMethod: paymentMethod,
      status: 'active',
      createdAt: DateTime.now(),
    );

    final existing = await fetchOrders(uid);
    final payload = [
      {...order.toMap(), 'id': order.id},
      ...existing.map((o) => {...o.toMap(), 'id': o.id}),
    ];
    await prefs.setString(_key(uid), jsonEncode(payload));
    return orderId;
  }
}
