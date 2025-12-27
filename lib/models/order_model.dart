import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'price': price,
        'subtotal': subtotal,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: (map['productId'] ?? '') as String,
        productName: (map['productName'] ?? '') as String,
        quantity: ((map['quantity'] ?? 0) as num).toInt(),
        price: ((map['price'] ?? 0) as num).toDouble(),
        subtotal: ((map['subtotal'] ?? 0) as num).toDouble(),
      );
}

class OrderModel {
  final String orderId; // doc id
  final String customerId;
  final List<OrderItem> items;

  final double shippingFee;
  final double total;

  /// ✅ serverTimestamp có thể null ngay lúc vừa tạo, nên fromDoc phải an toàn
  final Timestamp orderDate;

  final String shippingAddress;

  final String status; // pending/confirmed/processing/shipped/delivered/cancelled
  final String paymentMethod; // cash/card/bank_transfer
  final String paymentStatus; // pending/paid/failed
  final String? notes;

  OrderModel({
    required this.orderId,
    required this.customerId,
    required this.items,
    required this.shippingFee,
    required this.total,
    required this.orderDate,
    required this.shippingAddress,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.notes,
  });

  double get subtotal => items.fold(0.0, (s, e) => s + e.subtotal);

  Map<String, dynamic> toMap() => {
        'orderId': orderId,
        'customerId': customerId,
        'items': items.map((e) => e.toMap()).toList(),
        'shippingFee': shippingFee,
        'total': total,
        'orderDate': orderDate,
        'shippingAddress': shippingAddress,
        'status': status,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'notes': notes,
      };

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawItems = (data['items'] ?? []) as List;

    return OrderModel(
      orderId: doc.id,
      customerId: (data['customerId'] ?? '') as String,
      items: rawItems
          .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      shippingFee: ((data['shippingFee'] ?? 0) as num).toDouble(),
      total: ((data['total'] ?? 0) as num).toDouble(),

      // ✅ an toàn khi serverTimestamp chưa kịp set (null)
      orderDate: (data['orderDate'] as Timestamp?) ?? Timestamp.now(),

      shippingAddress: (data['shippingAddress'] ?? '') as String,
      status: (data['status'] ?? 'pending') as String,
      paymentMethod: (data['paymentMethod'] ?? 'cash') as String,
      paymentStatus: (data['paymentStatus'] ?? 'pending') as String,
      notes: data['notes'] as String?,
    );
  }
}
