import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order_model.dart';
import '../services/firestore_service.dart';

class OrderRepository {
  final _db = FirestoreService.instance;

  /// Create Order:
  /// - check stock đủ
  /// - tính subtotal, shippingFee, total
  /// - tạo order status=pending
  /// - giảm stock từng product
  /// ✅ Không gây lỗi converter trên Web (dùng serverTimestamp + map thuần)
  Future<String> createOrder({
    required String customerId,
    required List<OrderItem> items,
    required String shippingAddress,
    required String paymentMethod,
    String? notes,
    double shippingFee = 30000,
  }) async {
    if (items.isEmpty) throw Exception('Giỏ hàng trống.');
    if (!shippingFee.isFinite) throw Exception('shippingFee không hợp lệ.');

    final orderDoc = _db.orders().doc(); // orderId
    final orderId = orderDoc.id;

    await _db.db.runTransaction((tx) async {
      // 1) check + update stock
      for (final item in items) {
        // chặn số lỗi (NaN/Infinity)
        if (!item.price.isFinite || !item.subtotal.isFinite) {
          throw Exception('Giá/Subtotal không hợp lệ cho ${item.productName}');
        }

        final productRef = _db.products().doc(item.productId);
        final productSnap = await tx.get(productRef);

        if (!productSnap.exists) {
          throw Exception('Sản phẩm không tồn tại: ${item.productName}');
        }

        final data = productSnap.data() as Map<String, dynamic>?;
        final stock = ((data?['stock'] ?? 0) as num).toInt();

        if (stock < item.quantity) {
          throw Exception('Không đủ tồn kho: ${item.productName}');
        }

        tx.update(productRef, {'stock': stock - item.quantity});
      }

      // 2) totals
      final subtotal = items.fold<double>(0, (s, e) => s + e.subtotal);
      final total = subtotal + shippingFee;

      if (!subtotal.isFinite || !total.isFinite) {
        throw Exception('Tổng tiền không hợp lệ.');
      }

      // ✅ items phải là List<Map<String,dynamic>> thuần (không chứa object lạ)
      final itemsMap = items
          .map((e) => <String, dynamic>{
                'productId': e.productId,
                'productName': e.productName,
                'quantity': e.quantity,
                'price': e.price,
                'subtotal': e.subtotal,
              })
          .toList();

      final orderData = <String, dynamic>{
        'orderId': orderId,
        'customerId': customerId,
        'items': itemsMap,
        'shippingFee': shippingFee,
        'total': total,

        // ✅ Dùng serverTimestamp để tránh lỗi convert Timestamp trên web
        'orderDate': FieldValue.serverTimestamp(),

        'shippingAddress': shippingAddress,
        'status': 'pending', // pending/confirmed/processing/shipped/delivered/cancelled
        'paymentMethod': paymentMethod, // cash/card/bank_transfer
        'paymentStatus': 'pending', // pending/paid/failed
        'notes': (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
      };

      tx.set(orderDoc, orderData);
    });

    return orderId;
  }

  /// Update status
  /// - Nếu chuyển sang cancelled (và trước đó chưa cancelled) => hoàn stock
  Future<void> updateOrderStatus(String orderId, String status) async {
    final orderRef = _db.orders().doc(orderId);

    await _db.db.runTransaction((tx) async {
      final orderSnap = await tx.get(orderRef);
      if (!orderSnap.exists) throw Exception('Đơn hàng không tồn tại.');

      final data = orderSnap.data() as Map<String, dynamic>;
      final oldStatus = (data['status'] ?? 'pending') as String;

      if (status == 'cancelled' && oldStatus != 'cancelled') {
        final rawItems = (data['items'] ?? []) as List;

        for (final it in rawItems) {
          final item = Map<String, dynamic>.from(it);
          final productId = (item['productId'] ?? '') as String;
          final qty = ((item['quantity'] ?? 0) as num).toInt();

          final productRef = _db.products().doc(productId);
          final prodSnap = await tx.get(productRef);

          if (prodSnap.exists) {
            final prodData = prodSnap.data() as Map<String, dynamic>;
            final stock = ((prodData['stock'] ?? 0) as num).toInt();
            tx.update(productRef, {'stock': stock + qty});
          }
        }
      }

      tx.update(orderRef, {'status': status});
    });
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _db.orders().doc(orderId).get();
    if (!doc.exists) return null;
    return OrderModel.fromDoc(doc);
  }

  // ==========================
  //  ✅ KHÔNG CẦN INDEX
  //  BỎ orderBy(), sort client-side
  // ==========================

  Future<List<OrderModel>> getOrdersByCustomer(String customerId) async {
    final snap = await _db.orders()
        .where('customerId', isEqualTo: customerId)
        .get();

    final list = snap.docs.map(OrderModel.fromDoc).toList();
    list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return list;
  }

  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    final snap = await _db.orders()
        .where('status', isEqualTo: status)
        .get();

    final list = snap.docs.map(OrderModel.fromDoc).toList();
    list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return list;
  }

  Stream<List<OrderModel>> streamOrdersByCustomer(String customerId) {
    return _db.orders()
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(OrderModel.fromDoc).toList();
      list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return list;
    });
  }

  Stream<List<OrderModel>> streamOrdersByStatus(String status) {
    return _db.orders()
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(OrderModel.fromDoc).toList();
      list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      return list;
    });
  }
}
